import 'dart:async';

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../dtos/dtos.dart';

import 'retrofit_auth_extras.dart';
// this imports overrides Flutter's compute() function. see retrofit_worker.dart for details
import 'retrofit_workers.dart' show compute;

part 'retrofit_entries.g.dart';

@RestApi(parser: Parser.FlutterCompute) // See explanations in retrofit_worker.dart
abstract class RestRetrofitClient {
  factory RestRetrofitClient(Dio dio, {String baseUrl}) = _RestRetrofitClient;

  @POST('/auth/login')
  Future<SignInResponseDto> signIn(@Body() SignInRequestDto request);

  @POST('/auth/register')
  Future<SignInResponseDto> register(@Body() SignUpRequestDto request);

  @POST('/auth/refresh')
  Future<SignInResponseDto> refresh(@Body() RefreshTokenRequestDto request);

  @GET('/auth/credentials-hint')
  Future<CredentialsHintDto> getCredentialsHint();

  @GET('/users')
  @Auth()
  Future<UsersDto> getUsers();

  @GET('/user/me')
  @Auth()
  Future<UserDto> getMyUser();

  @GET('/user/{id}/posts')
  @Auth()
  Future<PostsDto> getPostsForUser({@Path('id') required String userId, @Query('limit') int? limit});

  @GET('/posts/{postId}/comments')
  @Auth()
  Future<CommentsDto> getPostComments({@Path('postId') required String postId});

  @POST('/posts/{postId}/like')
  @Auth()
  Future<LikeStateDto> togglePostLike({@Path('postId') required String postId});

  @POST('/comments/{commentId}/like')
  @Auth()
  Future<LikeStateDto> toggleCommentLike({@Path('commentId') required String commentId});
}
