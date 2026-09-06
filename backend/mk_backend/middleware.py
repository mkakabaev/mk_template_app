import asyncio
import json

from starlette.middleware.base import BaseHTTPMiddleware, RequestResponseEndpoint
from starlette.requests import Request
from starlette.responses import Response, StreamingResponse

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


class LogResponseBodyMiddleware(BaseHTTPMiddleware):
    """Print each response body to the console (dev aid)."""

    async def dispatch(self, request: Request, call_next: RequestResponseEndpoint) -> Response:
        response = await call_next(request)
        if not isinstance(response, StreamingResponse):
            return response

        body = b""
        async for chunk in response.body_iterator:
            if isinstance(chunk, bytes):
                body += chunk
            elif isinstance(chunk, memoryview):
                body += chunk.tobytes()
            else:
                body += chunk.encode("utf-8")

        print(
            f"[response] {request.method} {request.url.path} {response.status_code}\n"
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
