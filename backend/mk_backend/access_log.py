from contextvars import ContextVar
from datetime import datetime
from logging import LogRecord
from time import time

from uvicorn.logging import AccessFormatter as UvicornAccessFormatter
from uvicorn.logging import DefaultFormatter as UvicornDefaultFormatter

# Bearer token `exp` for the in-flight request, so the access log can print remaining TTL
# after the ASGI app returns (uvicorn logs then). Overwritten at the start of each HTTP request.
_access_token_exp: ContextVar[int | None] = ContextVar("access_token_exp", default=None)

# Device tag from `X-Device-Tag`, same lifetime as the token TTL above.
_access_device_tag: ContextVar[str] = ContextVar("access_device_tag", default="")

_DEVICE_TAG_MAX_LEN = 64


def set_access_token_exp(exp: int | None) -> None:
    _access_token_exp.set(exp)


def set_access_device_tag(tag: str) -> None:
    _access_device_tag.set(tag)


def sanitize_device_tag(raw: str | None) -> str:
    """Trim, drop control characters, and cap length. Empty stays empty."""
    if not raw:
        return ""
    cleaned = "".join(ch for ch in raw if ord(ch) >= 32 and ord(ch) != 127).strip()
    return cleaned[:_DEVICE_TAG_MAX_LEN]


def labeled_client_addr(addr: str, tag: str) -> str:
    if not tag:
        return addr
    return f"{addr} [{tag}]"


def remaining_access_ttl_seconds() -> int | None:
    exp = _access_token_exp.get()
    if exp is None:
        return None
    return int(exp - time())


def access_ttl_log_suffix() -> str | None:
    remaining = remaining_access_ttl_seconds()
    if remaining is None:
        return None
    if remaining >= 0:
        return f"ttl={remaining}s"
    return f"ttl=expired {-remaining}s ago"


# Local ANSI (avoid uvicorn._ansi — private and often unresolved by the IDE analyzer).
_RESET = "\033[0m"
_FG = {
    "green": "\033[32m",
    "yellow": "\033[33m",
    "bright_red": "\033[91m",
    "bright_white": "\033[97m",
}
_BRIGHT_WHITE_ON_RED = "\033[97;41m"


def _fg(text: str, color: str) -> str:
    return f"{_FG[color]}{text}{_RESET}"


def _bright_white_on_red(text: str) -> str:
    return f"{_BRIGHT_WHITE_ON_RED}{text}{_RESET}"


def console_timestamp(when: datetime | None = None) -> str:
    """Local wall clock as hh:mm:ss.zzz."""
    dt = when or datetime.now()
    return dt.strftime("%H:%M:%S.") + f"{dt.microsecond // 1000:03d}"


class _TimestampMixin:
    def formatTime(self, record: LogRecord, datefmt: str | None = None) -> str:
        return console_timestamp(datetime.fromtimestamp(record.created))


class DefaultFormatter(_TimestampMixin, UvicornDefaultFormatter):
    pass


class AccessFormatter(_TimestampMixin, UvicornAccessFormatter):
    """Access log colors: bright-red 4xx; bright-white on red 5xx. Appends Bearer TTL when present."""

    status_code_colours = {
        1: lambda code: _fg(str(code), "bright_white"),
        2: lambda code: _fg(str(code), "green"),
        3: lambda code: _fg(str(code), "yellow"),
        4: lambda code: _fg(str(code), "bright_red"),
        5: lambda code: _bright_white_on_red(str(code)),
    }

    def formatMessage(self, record: LogRecord) -> str:
        tag = _access_device_tag.get()
        args = record.args
        previous = None
        if tag and isinstance(args, tuple) and args:
            previous = args
            record.args = (labeled_client_addr(str(args[0]), tag), *args[1:])
        try:
            message = super().formatMessage(record)
        finally:
            if previous is not None:
                record.args = previous
        suffix = access_ttl_log_suffix()
        if suffix is not None:
            return f"{message}  {suffix}"
        return message
