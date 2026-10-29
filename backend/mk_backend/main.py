import asyncio
from contextlib import asynccontextmanager
from collections.abc import AsyncIterator

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from mk_backend.config import Settings
from mk_backend.database import create_engine_from_url, ensure_post_created_at, session_factory
from mk_backend.graphql.schema import graphql_router
from mk_backend.like_notify import LikeNotifier
from mk_backend.middleware import AccessTokenTtlMiddleware, DelayQueryMiddleware, LogResponseBodyMiddleware
from mk_backend.models import Base
from mk_backend.routers import auth, comments, posts, realtime, users
from mk_backend.seed import seed_if_empty
from mk_backend.security import ApiError

_WS_EXPIRY_SWEEP_SECONDS = 60.0


def create_app(settings: Settings | None = None) -> FastAPI:
    settings = settings or Settings()
    engine = create_engine_from_url(settings.database_url)
    factory = session_factory(engine)

    @asynccontextmanager
    async def lifespan(app: FastAPI) -> AsyncIterator[None]:
        Base.metadata.create_all(bind=engine)
        ensure_post_created_at(engine)
        db = factory()
        try:
            seed_if_empty(db, settings)
            db.commit()
        except Exception:
            db.rollback()
            raise
        finally:
            db.close()

        async def sweep_expired_sockets() -> None:
            notifier: LikeNotifier = app.state.like_notifier
            while True:
                await asyncio.sleep(_WS_EXPIRY_SWEEP_SECONDS)
                await notifier.close_expired()

        sweep_task = asyncio.create_task(sweep_expired_sockets())
        try:
            yield
        finally:
            sweep_task.cancel()
            try:
                await sweep_task
            except asyncio.CancelledError:
                pass
            engine.dispose()

    app = FastAPI(title="MK Template App API", lifespan=lifespan)
    app.state.settings = settings
    app.state.session_factory = factory
    app.state.like_notifier = LikeNotifier(
        factory,
        settings.likes_notify_debounce_seconds,
        log_registrations=settings.log_ws_registrations,
    )

    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origin_list,
        allow_credentials=False,
        allow_methods=["*"],
        allow_headers=["*"],
    )
    app.add_middleware(DelayQueryMiddleware)
    if settings.log_response_body:
        app.add_middleware(LogResponseBodyMiddleware)
    # Outermost so `exp` is still on the contextvar when uvicorn writes the access line.
    app.add_middleware(AccessTokenTtlMiddleware)

    @app.exception_handler(ApiError)
    async def api_error_handler(_request: Request, exc: ApiError) -> JSONResponse:
        return JSONResponse(
            status_code=exc.status_code,
            content={"code": exc.code, "message": exc.message},
        )

    @app.exception_handler(RequestValidationError)
    async def validation_handler(_request: Request, exc: RequestValidationError) -> JSONResponse:
        first = exc.errors()[0] if exc.errors() else {"msg": "Invalid request"}
        loc = ".".join(str(part) for part in first.get("loc", ()) if part != "body")
        message = first.get("msg", "Invalid request")
        if loc:
            message = f"{loc}: {message}"
        return JSONResponse(status_code=422, content={"code": "VALIDATION_ERROR", "message": message})

    app.include_router(graphql_router, prefix="/graphql")
    app.include_router(auth.router)
    app.include_router(users.router)
    app.include_router(posts.router)
    app.include_router(comments.router)
    app.include_router(realtime.router)
    return app


app = create_app()
