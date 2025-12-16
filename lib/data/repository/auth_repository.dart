import 'package:either_dart/either.dart';
import 'package:flutter_shopping_app_with_api/data/datasource/datasource_auth.dart';
import 'package:flutter_shopping_app_with_api/gitit/gitit.dart';
import 'package:flutter_shopping_app_with_api/util/exception.dart';

abstract class IAuthRepository {
  Future<Either<String, String>> register(
      String Email, String Password, String ConfirmPassword, String name);
  Future<Either<String, String>> login(String Email, String Password);
}

class AuthenticationRepository extends IAuthRepository {
  final IAuthenticationDatasource _datasource = locator.get();

  @override
  Future<Either<String, String>> login(String Email, String Password) async {
    try {
      print('🔐 Repository: Attempting login for $Email');
      String token = await _datasource.login(Email, Password);
      if (token.isNotEmpty) {
        print('✅ Repository: Login successful');
        return const Right('Login successful');
      } else {
        print('❌ Repository: Login failed - empty token');
        return const Left('Login failed');
      }
    } on ApiException catch (ex) {
      print('❌ Repository: API Exception - ${ex.message}');
      return Left('${ex.message}');
    } catch (ex) {
      print('❌ Repository: Unknown error - $ex');
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, String>> register(String Email, String Password,
      String ConfirmPassword, String name) async {
    try {
      print('📝 Repository: Attempting registration for $Email, $name');
      await _datasource.register(Email, Password, ConfirmPassword, name);
      print('✅ Repository: Registration successful');
      return const Right('Registration successful');
    } on ApiException catch (ex) {
      print('❌ Repository: API Exception - ${ex.message}');
      return Left('${ex.message}');
    } catch (ex) {
      print('❌ Repository: Unknown error - $ex');
      return Left('An unexpected error occurred: ${ex.toString()}');
    }
  }
}