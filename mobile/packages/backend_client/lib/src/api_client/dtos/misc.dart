// `implements String` lets json_serializable treat these as wire Strings.
extension type const UserIdDto(String value) implements String {}

extension type const PostIdDto(String value) implements String {}

extension type const CommentIdDto(String value) implements String {}
