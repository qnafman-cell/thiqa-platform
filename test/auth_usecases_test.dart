import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/core/errors/failures.dart';
import 'package:thiqa/features/authentication/domain/entities/app_user.dart';
import 'package:thiqa/features/authentication/domain/entities/email_credentials.dart';
import 'package:thiqa/features/authentication/domain/repositories/auth_repository.dart';
import 'package:thiqa/features/authentication/domain/usecases/register_with_email.dart';
import 'package:thiqa/features/authentication/domain/usecases/send_password_reset.dart';
import 'package:thiqa/features/authentication/domain/usecases/sign_in_with_email.dart';

class _FakeAuthRepository implements AuthRepository {
  static const user = AppUser(id: '1', name: 'سعيد', email: 'a@b.co');

  EmailCredentials? lastCredentials;
  String? lastResetEmail;

  @override
  Future<AppUser?> restoreSession() async => null;

  @override
  Future<AppUser> signInWithEmail(EmailCredentials credentials) async {
    lastCredentials = credentials;
    return user;
  }

  @override
  Future<AppUser> signInWithGoogle({required bool rememberMe}) async => user;

  @override
  Future<AppUser> signInAsAdmin(EmailCredentials credentials) async => user;

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async =>
      user;

  @override
  Future<void> sendPasswordReset(String email) async => lastResetEmail = email;

  @override
  Future<void> signOut() async {}
}

void main() {
  late _FakeAuthRepository repository;

  setUp(() => repository = _FakeAuthRepository());

  group('SignInWithEmail', () {
    test('rejects empty email or password', () {
      final signIn = SignInWithEmail(repository);
      expect(
        signIn(const EmailCredentials(email: ' ', password: '')),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rejects a malformed email', () {
      final signIn = SignInWithEmail(repository);
      expect(
        signIn(const EmailCredentials(email: 'not-an-email', password: '123456')),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('trims the email before calling the repository', () async {
      final signIn = SignInWithEmail(repository);
      await signIn(const EmailCredentials(
        email: '  a@b.co ',
        password: '123456',
        rememberMe: true,
      ));
      expect(repository.lastCredentials?.email, 'a@b.co');
      expect(repository.lastCredentials?.rememberMe, isTrue);
    });
  });

  group('RegisterWithEmail', () {
    test('rejects a short password', () {
      final register = RegisterWithEmail(repository);
      expect(
        register(const RegisterParams(name: 'سعيد', email: 'a@b.co', password: '123')),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rejects an empty name', () {
      final register = RegisterWithEmail(repository);
      expect(
        register(const RegisterParams(name: ' ', email: 'a@b.co', password: '123456')),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('SendPasswordReset', () {
    test('rejects an empty email', () {
      expect(SendPasswordReset(repository)(' '), throwsA(isA<ValidationFailure>()));
    });

    test('rejects a malformed email', () {
      expect(
        SendPasswordReset(repository)('not-an-email'),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('sends the trimmed email', () async {
      await SendPasswordReset(repository)(' a@b.co ');
      expect(repository.lastResetEmail, 'a@b.co');
    });
  });
}
