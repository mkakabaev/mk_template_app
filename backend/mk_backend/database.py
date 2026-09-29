from collections.abc import Generator

from starlette.requests import HTTPConnection
from sqlalchemy import create_engine, inspect, text
from sqlalchemy.engine import Engine
from sqlalchemy.orm import Session, sessionmaker


def create_engine_from_url(url: str) -> Engine:
    kwargs: dict = {"pool_pre_ping": True}
    if url.startswith("sqlite"):
        kwargs["connect_args"] = {"check_same_thread": False}
    return create_engine(url, **kwargs)


def session_factory(engine: Engine) -> sessionmaker[Session]:
    return sessionmaker(bind=engine, autoflush=False, autocommit=False, expire_on_commit=False)


def ensure_post_created_at(engine: Engine) -> None:
    """Add post.created_at on databases created before that column existed."""
    inspector = inspect(engine)
    if not inspector.has_table("post"):
        return
    columns = {column["name"] for column in inspector.get_columns("post")}
    if "created_at" in columns:
        return
    dialect = engine.dialect.name
    if dialect == "sqlite":
        statement = "ALTER TABLE post ADD COLUMN created_at DATETIME"
        backfill = "UPDATE post SET created_at = CURRENT_TIMESTAMP WHERE created_at IS NULL"
    else:
        statement = "ALTER TABLE post ADD COLUMN created_at TIMESTAMPTZ DEFAULT NOW()"
        backfill = "UPDATE post SET created_at = NOW() WHERE created_at IS NULL"
    with engine.begin() as connection:
        connection.execute(text(statement))
        connection.execute(text(backfill))


def get_db(connection: HTTPConnection) -> Generator[Session, None, None]:
    factory: sessionmaker[Session] = connection.app.state.session_factory
    db = factory()
    try:
        yield db
        db.commit()
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()
