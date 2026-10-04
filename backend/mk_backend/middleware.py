import asyncio
import json

from starlette.middleware.base import BaseHTTPMiddleware, RequestResponseEndpoint
from starlette.requests import Request
from starlette.responses import Response

from mk_backend.access_log import console_timestamp, sanitize_device_tag, set_access_device_tag, set_access_token_exp
from mk_backend.security import peek_token_exp

# DummyJSON-compatible artificial latency via ?delay=<milliseconds>
_MAX_DELAY_MS = 30_000


def _format_body(body: bytes, charset: str | None) -> str:
    try:
        text = body.decode(charset or "utf-8")
    except UnicodeDecodeError:
        return repr(body)
    try:
        return json.dumps(json.loads(text), indent=2, ensure_ascii=False)
    except (json.JSONDecodeError, TypeError):
        return text


class DelayQueryMiddleware(BaseHTTPMiddleware):
    """Honor ?delay=<ms> on any route (capped) before handling the request."""

    async def dispatch(self, request: Request, call_next: RequestResponseEndpoint) -> Response:
        delay_raw = request.query_params.get("delay")
        if delay_raw is not None:
            try:
                delay_ms = int(delay_raw)
            except ValueError:
                delay_ms = 0
            if delay_ms > 0:
                await asyncio.sleep(min(delay_ms, _MAX_DELAY_MS) / 1000)

        return await call_next(request)


def _response_body_bytes(response: Response) -> bytes:
    body = getattr(response, "body", b"")
    if isinstance(body, memoryview):
        return body.tobytes()
    return body if isinstance(body, bytes) else bytes(body)


async def _consume_body(response: Response) -> bytes:
    # BaseHTTPMiddleware.call_next returns Starlette's private _StreamingResponse
    # (subclass of Response, not StreamingResponse), which exposes body_iterator.
    iterator = getattr(response, "body_iterator", None)
    if iterator is None:
        return _response_body_bytes(response)

    body = b""
    async for chunk in iterator:
        if isinstance(chunk, bytes):
            body += chunk
        elif isinstance(chunk, memoryview):
            body += chunk.tobytes()
        elif isinstance(chunk, str):
            body += chunk.encode("utf-8")
        # Skip ASGI control messages (e.g. pathsend dicts).
    return body


class LogResponseBodyMiddleware(BaseHTTPMiddleware):
    """Print each response body to the console (dev aid)."""

    async def dispatch(self, request: Request, call_next: RequestResponseEndpoint) -> Response:
        response = await call_next(request)
        body = await _consume_body(response)

        print(
            f"{console_timestamp()} [response] {request.method} {request.url.path} {response.status_code}\n"
            f"{_format_body(body, response.charset)}"
        )

        headers = {
            key: value
            for key, value in response.headers.items()
            if key.lower() not in {"content-length", "content-encoding"}
        }
        return Response(
            content=body,
            status_code=response.status_code,
            headers=headers,
            media_type=response.media_type,
            background=response.background,
        )


def _device_tag_from_scope(scope: dict) -> str:
    for key, value in scope.get("headers", []):
        if key == b"x-device-tag":
            return sanitize_device_tag(value.decode("latin-1"))
    return ""


def _bearer_exp_from_scope(scope: dict) -> int | None:
    for key, value in scope.get("headers", []):
        if key == b"authorization":
            raw = value.decode("latin-1")
            scheme, _, token = raw.partition(" ")
            if scheme.lower() == "bearer" and token:
                return peek_token_exp(token)
            return None
    return None


class AccessTokenTtlMiddleware:
    """Stash Bearer `exp` and `X-Device-Tag` so uvicorn's access log can print them after the response."""

    def __init__(self, app):
        self.app = app

    async def __call__(self, scope, receive, send):
        if scope["type"] in {"http", "websocket"}:
            set_access_device_tag(_device_tag_from_scope(scope))
        if scope["type"] == "http":
            set_access_token_exp(_bearer_exp_from_scope(scope))
        await self.app(scope, receive, send)
