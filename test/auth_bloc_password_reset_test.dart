import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/features/authentication/domain/entities/app_user.dart';
import 'package:thiqa/features/authentication/domain/entities/email_credentials.dart';
import 'package:thiqa/features/authentication/domain/repositories/auth_repository.dart';
import 'package:thiqa/features/authentication/domain/usecases/register_with_email.dart';
import 'package:thiqa/features/authentication/domain/usecases/restore_session.dart';
import 'package:thiqa/features/authentication/domain/usecases/send_password_reset.dart';
import 'package:thiqa/features/authentication/domain/usecases/sign_in_as_admin.dart';
import 'package:thiqa/features/authentication/domain/usecases/sign_in_with_email.dart';
import 'package:thiqa/features/authentication/domain/usecases/sign_in_with_google.dart';
import 'package:thiqa/features/authentication/domain/usecases/sign_out.dart';
import 'package:thiqa/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:thiqa/features/authentication/presentation/bloc/auth_event.dart';
import 'package:thiqa/features/authentication/presentation/bloc/auth_state.dart';

class _FakeAuthRepository implements AuthRepository {
  final resetGate = Completer<void>();
  int resetCalls = 0;
  String? resetEmail;

  @override
  Future<AppUser?> restoreSession() async => null;

  @override
  Future<AppUser> signInWithEmail(EmailCredentials credentials) async =>
      const AppUser(id: 'u1', name: 'User', email: 'user@example.com');

  @override
  Future<AppUser> signInWithGoogle({required bool rememberMe}) async =>
      const AppUser(id: 'u1', name: 'User', email: 'user@example.com');

  @override
  Future<AppUser> signInAsAdmin(EmailCredentials credentials) async =>
      const AppUser(id: 'u1', name: 'User', email: 'user@example.com');

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async =>
      AppUser(id: 'u1', name: name, email: email);

  @override
  Future<void> sendPasswordReset(String email) {
    resetCalls++;
    resetEmail = email;
    return resetGate.future;
  }

  @override
  Future<void> signOut() async {}
}

AuthBloc _createBloc(_FakeAuthRepository repository) => AuthBloc(
      restoreSession: RestoreSession(repository),
      signInWithEmail: SignInWithEmail(repository),
      signInWithGoogle: SignInWithGoogle(repository),
      signInAsAdmin: SignInAsAdmin(repository),
      registerWithEmail: RegisterWithEmail(repository),
      sendPasswordReset: SendPasswordReset(repository),
      signOut: SignOut(repository),
    );

void main() {
  late _FakeAuthRepository repository;
  late AuthBloc bloc;

  setUp(() {
    repository = _FakeAuthRepository();
    bloc = _createBloc(repository);
  });

  tearDown(() async {
    if (!repository.resetGate.isCompleted) repository.resetGate.complete();
    await bloc.close();
  });

  test('validates email and reports malformed input without a request',
      () async {
    final failureState = bloc.stream.firstWhere(
      (state) => state.passwordResetStatus == PasswordResetStatus.failure,
    );
    bloc.add(const AuthPasswordResetRequested('invalid'));

    final state = await failureState;
    expect(state.passwordResetMessage, 'صيغة البريد الإلكتروني غير صحيحة');
    expect(repository.resetCalls, 0);
  });

  test('does not send duplicate reset requests while one is in progress',
      () async {
    final loadingState = bloc.stream.firstWhere(
      (state) => state.passwordResetStatus == PasswordResetStatus.loading,
    );
    bloc.add(const AuthPasswordResetRequested(' user@example.com '));
    await loadingState;
    bloc.add(const AuthPasswordResetRequested('user@example.com'));
    await Future<void>.delayed(Duration.zero);

    expect(repository.resetCalls, 1);
    expect(repository.resetEmail, 'user@example.com');

    final successState = bloc.stream.firstWhere(
      (state) => state.passwordResetStatus == PasswordResetStatus.success,
    );
    repository.resetGate.complete();
    final state = await successState;
    expect(state.passwordResetMessage, contains('راجع بريدك'));
  });
}
