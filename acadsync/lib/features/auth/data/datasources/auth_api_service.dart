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

  @POST(ApiConstants.forgotPassword)
  Future<void> forgotPassword(@Body() ForgotPasswordRequest request);

  @POST(ApiConstants.resetPassword)
  Future<void> resetPassword(@Body() ResetPasswordRequest request);

  @POST(ApiConstants.changePassword)
  Future<void> changePassword(@Body() ChangePasswordRequest request);

  @GET('${ApiConstants.users}/{id}')
  Future<User> getUserById(@Path('id') String userId);

  @DELETE('${ApiConstants.users}/{id}')
  Future<void> deleteUser(@Path('id') String userId);
}
