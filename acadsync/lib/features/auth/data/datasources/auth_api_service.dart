import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/auth_models.dart';
import '../../../../core/models/user_model.dart';

part 'auth_api_service.g.dart';

@RestApi()
abstract class AuthApiService {
  factory AuthApiService(Dio dio, {String baseUrl}) = _AuthApiService;

  @POST(ApiConstants.login)
  Future<AuthResponse> login(@Body() LoginRequest request);

  @POST(ApiConstants.register)
  Future<AuthResponse> register(@Body() RegisterRequest request);

  @POST(ApiConstants.refresh)
  Future<TokenResponse> refreshToken(@Body() RefreshTokenRequest request);

  @GET(ApiConstants.me)
  Future<User> getCurrentUser();

  @POST(ApiConstants.logout)
  Future<void> logout(@Body() LogoutRequest request);

  @PUT('${ApiConstants.users}/change-password')
  Future<void> changePassword(@Body() ChangePasswordRequest request);

  @POST('${ApiConstants.users}/forgot-password')
  Future<void> forgotPassword(@Body() ForgotPasswordRequest request);

  @POST('${ApiConstants.users}/reset-password')
  Future<void> resetPassword(@Body() ResetPasswordRequest request);

  @PUT(ApiConstants.profile)
  Future<User> updateProfile(@Body() Map<String, dynamic> profileData);

  @GET('${ApiConstants.users}/{id}')
  Future<User> getUserById(@Path('id') String userId);

  @DELETE('${ApiConstants.users}/{id}')
  Future<void> deleteUser(@Path('id') String userId);
}
