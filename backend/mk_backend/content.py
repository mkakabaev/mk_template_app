from __future__ import annotations

import random
import re
import secrets
import string

from faker import Faker
from sqlalchemy import select
from sqlalchemy.orm import Session

from mk_backend.models import Comment, Post, User
from mk_backend.security import hash_password

_FAKER = Faker("en_US")
_USERNAME_CLEAN = re.compile(r"[^A-Za-z0-9_.]")
_PASSWORD_ALPHABET = string.ascii_letters + string.digits + "_."
_TAGS = [
    "life",
    "work",
    "travel",
    "food",
    "tech",
    "music",
    "books",
    "sports",
    "design",
    "science",
    "history",
    "nature",
    "city",
    "ideas",
    "notes",
]
_MIN_POST_CHARS = 24
_MAX_POST_CHARS = 3_072


def random_password(length: int = 10) -> str:
    return "".join(secrets.choice(_PASSWORD_ALPHABET) for _ in range(length))


def unique_username(db: Session) -> str:
    taken = {u for u in db.scalars(select(User.username)).all()}
    for _ in range(50):
        raw = _USERNAME_CLEAN.sub("", _FAKER.user_name())
        if len(raw) < 3:
            raw = f"user{secrets.randbelow(10_000)}"
        candidate = raw[:24]
        if candidate not in taken:
            return candidate
    return f"user{secrets.randbelow(1_000_000)}"


def make_seed_user(db: Session) -> User:
    username = unique_username(db)
    password = random_password()
    first = _FAKER.first_name()
    last = _FAKER.last_name()
    user = User(
        username=username,
        password_hash=hash_password(password),
        first_name=first,
        last_name=last,
        image=f"https://i.pravatar.cc/256?u={username}",
        is_seeded=True,
        seed_password=password,
    )
    db.add(user)
    return user


def _random_post_body() -> str:
    target = random.randint(_MIN_POST_CHARS, _MAX_POST_CHARS)
    chunks: list[str] = []
    while sum(len(part) + 1 for part in chunks) < target:
        chunks.append(_FAKER.sentence())
    text = " ".join(chunks)
    if len(text) > target:
        text = text[:target].rsplit(" ", 1)[0] or text[:target]
    return text


def provision_user_content(db: Session, user: User, *, posts_min: int = 3, posts_max: int = 6) -> None:
    others = db.scalars(select(User).where(User.id != user.id)).all()
    n_posts = random.randint(posts_min, posts_max)
    for _ in range(n_posts):
        n_tags = random.randint(1, 3)
        post = Post(
            title=_FAKER.sentence(nb_words=random.randint(4, 10)).rstrip("."),
            body=_random_post_body(),
            user_id=user.id,
            tags=random.sample(_TAGS, k=n_tags),
        )
        db.add(post)
        db.flush()
        if not others:
            continue
        for _comment in range(random.randint(1, 3)):
            author = random.choice(others)
            db.add(
                Comment(
                    body=_FAKER.paragraph(nb_sentences=random.randint(1, 3)),
                    post_id=post.id,
                    user_id=author.id,
                )
            )
