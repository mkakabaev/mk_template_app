extension type const UserIdDto(int value) {
  UserIdDto.fromJson(int json) : this(json);

  static int toJson(UserIdDto id) => id.value;
}
