import sys

from views import Font, Text, VStack


def greet(name: str) -> str:
    return f"Hello, {name}, from Python {sys.version_info.major}.{sys.version_info.minor}!"


def card(name: str) -> VStack:
    return VStack(
        Text(greet(name)).font(Font.HEADLINE),
        Text(f"{name} has {len(name)} letters."),
    )
