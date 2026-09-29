from collections.abc import AsyncIterator, Callable
from datetime import datetime
from typing import TypeVar

import strawberry
from graphql import GraphQLError
from strawberry.exceptions import ConnectionRejectionError, StrawberryGraphQLError
from strawberry.fastapi import GraphQLRouter
from mk_backend.like_notify import SCOPE_POST_COMMENTS, SCOPE_USER_POSTS
from strawberry.types import ExecutionContext
from strawberry.utils.logging import StrawberryLogger

from mk_backend.deps import user_from_access_token
from mk_backend.graphql.context import GraphQLContext, get_graphql_context
from mk_backend.schemas.auth import CredentialsHintOut, TokenResponse
from mk_backend.schemas.comment import CommentOut, CommentsOut
from mk_backend.schemas.like import LikeStateOut
from mk_backend.schemas.post import PostOut, PostsOut
from mk_backend.schemas.user import UserMeResponse, UsersResponse
from mk_backend.security import ApiError
from mk_backend.services import auth as auth_service
from mk_backend.services.comments import comments_for_post, toggle_comment_like
from mk_backend.services.posts import posts_for_user, toggle_post_like
from mk_backend.services.users import list_users, to_user

T = TypeVar("T")


def call(fn: Callable[[], T]) -> T:
    try:
        return fn()
    except ApiError as exc:
        # `from None` keeps strawberry.execution from dumping the JWT/ApiError chain.
        raise StrawberryGraphQLError(
            exc.message,
            extensions={"code": exc.code, "message": exc.message},
        ) from None


class Schema(strawberry.Schema):
    """Skip ERROR+traceback logs for expected ApiError responses (already in `errors[].extensions`)."""

    def process_errors(
        self,
        errors: list[GraphQLError],
        execution_context: ExecutionContext | None = None,
    ) -> None:
        for error in errors:
            if (error.extensions or {}).get("code"):
                continue
            StrawberryLogger.error(error, execution_context)


@strawberry.type
class CredentialsHint:
    username: str
    password: str


@strawberry.type
class Token:
    id: str
    username: str
    access_token: str
    refresh_token: str


@strawberry.type
class User:
    id: str
    username: str
    first_name: str
    last_name: str
    image: str | None


@strawberry.type
class Users:
    users: list[User]


@strawberry.type
class Post:
    id: str
    title: str
    body: str
    user_id: str
    tags: list[str]
    comments_count: int
    likes_count: int
    liked_by_me: bool
    created_at: datetime


@strawberry.type
class Posts:
    posts: list[Post]


@strawberry.type
class Comment:
    id: str
    body: str
    post_id: str
    user_id: str
    username: str
    likes_count: int
    liked_by_me: bool


@strawberry.type
class Comments:
    comments: list[Comment]


@strawberry.type
class LikeState:
    likes_count: int
    liked_by_me: bool


@strawberry.type
class LikeEvent:
    target_type: str
    target_id: str
    likes_count: int
    liked_by_me: bool


def _like_event(item: dict[str, object]) -> LikeEvent:
    return LikeEvent(
        target_type=str(item["targetType"]),
        target_id=str(item["targetId"]),
        likes_count=int(item["likesCount"]),
        liked_by_me=bool(item["likedByMe"]),
    )


def _hint(value: CredentialsHintOut) -> CredentialsHint:
    return CredentialsHint(username=value.username, password=value.password)


def _token(value: TokenResponse) -> Token:
    return Token(
        id=value.id,
        username=value.username,
        access_token=value.access_token,
        refresh_token=value.refresh_token,
    )


def _user(value: UserMeResponse) -> User:
    return User(
        id=value.id,
        username=value.username,
        first_name=value.first_name,
        last_name=value.last_name,
        image=value.image,
    )


def _users(value: UsersResponse) -> Users:
    return Users(users=[_user(user) for user in value.users])


def _post(value: PostOut) -> Post:
    return Post(
        id=value.id,
        title=value.title,
        body=value.body,
        user_id=value.user_id,
        tags=list(value.tags),
        comments_count=value.comments_count,
        likes_count=value.likes_count,
        liked_by_me=value.liked_by_me,
        created_at=value.created_at,
    )


def _posts(value: PostsOut) -> Posts:
    return Posts(posts=[_post(post) for post in value.posts])


def _comment(value: CommentOut) -> Comment:
    return Comment(
        id=value.id,
        body=value.body,
        post_id=value.post_id,
        user_id=value.user_id,
        username=value.username,
        likes_count=value.likes_count,
        liked_by_me=value.liked_by_me,
    )


def _comments(value: CommentsOut) -> Comments:
    return Comments(comments=[_comment(comment) for comment in value.comments])


def _like_state(value: LikeStateOut) -> LikeState:
    return LikeState(likes_count=value.likes_count, liked_by_me=value.liked_by_me)


@strawberry.type
class Query:
    @strawberry.field
    def credentials_hint(self, info: strawberry.Info[GraphQLContext, None]) -> CredentialsHint:
        ctx = info.context
        return call(lambda: _hint(auth_service.credentials_hint(ctx.db, ctx.settings)))

    @strawberry.field
    def users(self, info: strawberry.Info[GraphQLContext, None]) -> Users:
        ctx = info.context

        def load() -> Users:
            ctx.require_user()
            return _users(list_users(ctx.db))

        return call(load)

    @strawberry.field
    def me(self, info: strawberry.Info[GraphQLContext, None]) -> User:
        ctx = info.context
        return call(lambda: _user(to_user(ctx.require_user())))

    @strawberry.field
    def user_posts(
        self,
        info: strawberry.Info[GraphQLContext, None],
        user_id: str,
        limit: int | None = None,
    ) -> Posts:
        ctx = info.context

        def load() -> Posts:
            viewer = ctx.require_user()
            return _posts(posts_for_user(ctx.db, viewer.id, user_id, limit))

        return call(load)

    @strawberry.field
    def post_comments(self, info: strawberry.Info[GraphQLContext, None], post_id: str) -> Comments:
        ctx = info.context

        def load() -> Comments:
            viewer = ctx.require_user()
            return _comments(comments_for_post(ctx.db, viewer.id, post_id))

        return call(load)


@strawberry.type
class Mutation:
    @strawberry.mutation
    def login(
        self,
        info: strawberry.Info[GraphQLContext, None],
        username: str,
        password: str,
        expires_in_seconds: int | None = None,
    ) -> Token:
        ctx = info.context
        return call(lambda: _token(auth_service.login(ctx.db, ctx.settings, username, password, expires_in_seconds)))

    @strawberry.mutation
    def register(
        self,
        info: strawberry.Info[GraphQLContext, None],
        username: str,
        password: str,
        first_name: str | None = None,
        last_name: str | None = None,
    ) -> Token:
        ctx = info.context
        return call(
            lambda: _token(auth_service.register(ctx.db, ctx.settings, username, password, first_name, last_name))
        )

    @strawberry.mutation
    def refresh(
        self,
        info: strawberry.Info[GraphQLContext, None],
        refresh_token: str,
        expires_in_seconds: int | None = None,
    ) -> Token:
        ctx = info.context
        return call(lambda: _token(auth_service.refresh(ctx.db, ctx.settings, refresh_token, expires_in_seconds)))

    @strawberry.mutation
    def toggle_post_like(self, info: strawberry.Info[GraphQLContext, None], post_id: str) -> LikeState:
        ctx = info.context

        def toggle() -> LikeState:
            user = ctx.require_user()
            return _like_state(toggle_post_like(ctx.db, ctx.notifier(), user, post_id))

        return call(toggle)

    @strawberry.mutation
    def toggle_comment_like(self, info: strawberry.Info[GraphQLContext, None], comment_id: str) -> LikeState:
        ctx = info.context

        def toggle() -> LikeState:
            user = ctx.require_user()
            return _like_state(toggle_comment_like(ctx.db, ctx.notifier(), user, comment_id))

        return call(toggle)


@strawberry.type
class Subscription:
    @strawberry.subscription
    async def user_post_likes(
        self,
        info: strawberry.Info[GraphQLContext, None],
        user_id: str,
    ) -> AsyncIterator[LikeEvent]:
        ctx = info.context
        viewer = ctx.require_user()
        notifier = ctx.notifier()
        async for item in notifier.stream_likes(viewer.id, SCOPE_USER_POSTS, user_id):
            yield _like_event(item)

    @strawberry.subscription
    async def post_comment_likes(
        self,
        info: strawberry.Info[GraphQLContext, None],
        post_id: str,
    ) -> AsyncIterator[LikeEvent]:
        ctx = info.context
        viewer = ctx.require_user()
        notifier = ctx.notifier()
        async for item in notifier.stream_likes(viewer.id, SCOPE_POST_COMMENTS, post_id):
            yield _like_event(item)


class MkGraphQLRouter(GraphQLRouter[GraphQLContext]):
    async def on_ws_connect(self, context: GraphQLContext) -> object:
        params = context.connection_params
        if not isinstance(params, dict):
            raise ConnectionRejectionError()
        token = None
        for key in ("Authorization", "authorization"):
            value = params.get(key)
            if isinstance(value, str):
                scheme, _, bearer = value.partition(" ")
                if scheme.lower() == "bearer" and bearer:
                    token = bearer
                    break
        if token is None:
            raise ConnectionRejectionError()
        try:
            user_from_access_token(context.db, context.settings, token)
        except ApiError:
            raise ConnectionRejectionError()
        return await super().on_ws_connect(context)


schema = Schema(query=Query, mutation=Mutation, subscription=Subscription)
graphql_router = MkGraphQLRouter(schema, context_getter=get_graphql_context)
