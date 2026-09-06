from uvicorn.logging import AccessFormatter as UvicornAccessFormatter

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


class AccessFormatter(UvicornAccessFormatter):
    """Access log colors: bright-red 4xx; bright-white on red 5xx."""

    status_code_colours = {
        1: lambda code: _fg(str(code), "bright_white"),
        2: lambda code: _fg(str(code), "green"),
        3: lambda code: _fg(str(code), "yellow"),
        4: lambda code: _fg(str(code), "bright_red"),
        5: lambda code: _bright_white_on_red(str(code)),
    }
