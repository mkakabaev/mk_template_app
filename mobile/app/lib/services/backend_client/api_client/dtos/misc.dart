extension type const UserIdDto(String value) {
  UserIdDto.fromJson(String json) : this(json);

  static String toJson(UserIdDto id) => id.value;
}

extension type const PostIdDto(String value) {
  PostIdDto.fromJson(String json) : this(json);

  static String toJson(PostIdDto id) => id.value;
}

extension type const CommentIdDto(String value) {
  CommentIdDto.fromJson(String json) : this(json);

  static String toJson(CommentIdDto id) => id.value;
}
