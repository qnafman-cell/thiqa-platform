import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:thiqa/core/errors/failures.dart';
import 'package:thiqa/features/authentication/data/mappers/firebase_failure_mapper.dart';

void main() {
  test('maps Firestore permission denial separately from Auth failures', () {
    final failure = mapFirebaseError(
      FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      ),
    );

    expect(
      failure.message,
      'رفضت قواعد Firestore العملية المطلوبة. '
      'تحقق من صلاحية الحساب والبيانات.',
    );
  });

  test('reports a disabled Auth provider as an Auth configuration error', () {
    final failure = mapFirebaseError(
      FirebaseAuthException(code: 'operation-not-allowed'),
    );

    expect(failure.message, 'طريقة الدخول هذه غير مفعّلة في Firebase');
  });

  test('reports a Firebase Auth network failure clearly', () {
    final failure = mapFirebaseError(
      FirebaseAuthException(code: 'network-request-failed'),
    );

    expect(failure.message, 'تحقق من اتصالك بالإنترنت');
  });

  test('does not present unrelated exceptions as permission denials', () {
    final failure = mapFirebaseError(StateError('unexpected'));

    expect(failure, isA<UnexpectedFailure>());
    expect(failure.message, 'حدث خطأ غير متوقع');
  });

  test('reports Google sign-in cancellation distinctly', () {
    final failure = mapFirebaseError(
      const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
    );

    expect(
      failure.message,
      'أُلغيت أو تعذّر إكمال عملية Google Sign-In. إذا ظهرت بعد اختيار الحساب، '
      'تحقق من بصمة SHA وإعداد OAuth',
    );
  });

  test('surfaces Google client configuration errors', () {
    final failure = mapFirebaseError(
      const GoogleSignInException(
        code: GoogleSignInExceptionCode.clientConfigurationError,
      ),
    );

    expect(
      failure.message,
      'إعداد تطبيق Google Sign-In غير صحيح؛ تحقق من OAuth Client واسم الحزمة',
    );
  });
}
