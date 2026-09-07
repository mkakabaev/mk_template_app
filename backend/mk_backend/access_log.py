from contextvars import ContextVar
from datetime import datetime
from logging import LogRecord
from time import time

from uvicorn.logging import AccessFormatter as UvicornAccessFormatter
from uvicorn.logging import DefaultFormatter as UvicornDefaultFormatter

# Bearer token `exp` for the in-flight request, so the access log can print remaining TTL
# after the ASGI app returns (uvicorn logs then). Overwritten at the start of each HTTP request.
_access_token_exp: ContextVar[int | None] = ContextVar("access_token_exp", default=None)


def set_access_token_exp(exp: int | None) -> None:
    _access_token_exp.set(exp)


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
        message = super().formatMessage(record)
        suffix = access_ttl_log_suffix()
        if suffix is not None:
            return f"{message}  {suffix}"
        return message
