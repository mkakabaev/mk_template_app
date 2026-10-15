// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_adapters.dart';

// **************************************************************************
// AdaptersGenerator
// **************************************************************************

class LocalUserDtoAdapter extends TypeAdapter<LocalUserDto> {
  @override
  final typeId = 0;

  @override
  LocalUserDto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalUserDto(
      id: fields[0] as String,
      username: fields[1] as String,
      firstName: fields[2] as String,
      lastName: fields[3] as String,
      imageUrl: fields[4] as String?,
      updatedAt: fields[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, LocalUserDto obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.username)
      ..writeByte(2)
      ..write(obj.firstName)
      ..writeByte(3)
      ..write(obj.lastName)
      ..writeByte(4)
      ..write(obj.imageUrl)
      ..writeByte(5)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalUserDtoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalPostDtoAdapter extends TypeAdapter<LocalPostDto> {
  @override
  final typeId = 1;

  @override
  LocalPostDto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalPostDto(
      id: fields[0] as String,
      userId: fields[1] as String,
      title: fields[2] as String,
      body: fields[3] as String,
      tags: (fields[4] as List).cast<String>(),
      commentsCount: (fields[5] as num).toInt(),
      likesCount: fields[6] == null ? 0 : (fields[6] as num).toInt(),
      likedByMe: fields[7] == null ? false : fields[7] as bool,
      updatedAt: fields[8] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, LocalPostDto obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.body)
      ..writeByte(4)
      ..write(obj.tags)
      ..writeByte(5)
      ..write(obj.commentsCount)
      ..writeByte(6)
      ..write(obj.likesCount)
      ..writeByte(7)
      ..write(obj.likedByMe)
      ..writeByte(8)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalPostDtoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalCommentDtoAdapter extends TypeAdapter<LocalCommentDto> {
  @override
  final typeId = 2;

  @override
  LocalCommentDto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalCommentDto(
      id: fields[0] as String,
      postId: fields[1] as String,
      userId: fields[2] as String,
      body: fields[3] as String,
      username: fields[4] as String,
      likesCount: fields[5] == null ? 0 : (fields[5] as num).toInt(),
      likedByMe: fields[6] == null ? false : fields[6] as bool,
      updatedAt: fields[7] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, LocalCommentDto obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.postId)
      ..writeByte(2)
      ..write(obj.userId)
      ..writeByte(3)
      ..write(obj.body)
      ..writeByte(4)
      ..write(obj.username)
      ..writeByte(5)
      ..write(obj.likesCount)
      ..writeByte(6)
      ..write(obj.likedByMe)
      ..writeByte(7)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalCommentDtoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalPostsByUserAdapter extends TypeAdapter<LocalPostsByUser> {
  @override
  final typeId = 3;

  @override
  LocalPostsByUser read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalPostsByUser((fields[0] as List).cast<LocalPostDto>());
  }

  @override
  void write(BinaryWriter writer, LocalPostsByUser obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.posts);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalPostsByUserAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalCommentsByPostAdapter extends TypeAdapter<LocalCommentsByPost> {
  @override
  final typeId = 4;

  @override
  LocalCommentsByPost read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalCommentsByPost((fields[0] as List).cast<LocalCommentDto>());
  }

  @override
  void write(BinaryWriter writer, LocalCommentsByPost obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.comments);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalCommentsByPostAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
