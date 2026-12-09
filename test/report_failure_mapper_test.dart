import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/core/errors/failures.dart';
import 'package:thiqa/features/reports/data/mappers/report_failure_mapper.dart';

void main() {
  test('keeps Firestore permission denial distinct from missing session', () {
    final failure = mapReportFirebaseError(
      FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      ),
    );

    expect(failure, isA<PermissionDeniedFailure>());
    expect(failure.message, contains('قد لا تكون مالكه'));
    expect(failure.message, contains('قواعد Firestore'));
  });

  test('maps offline Firestore errors to a network failure', () {
    final failure = mapReportFirebaseError(
      FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      ),
    );

    expect(failure, isA<NetworkFailure>());
  });

  test('keeps an expired Firebase Auth session distinct from permission denial',
      () {
    final failure = mapReportFirebaseError(
      FirebaseAuthException(code: 'unauthenticated'),
    );

    expect(failure, isA<AuthFailure>());
    expect(failure, isNot(isA<PermissionDeniedFailure>()));
  });

  test('maps server failures separately from permission and conflict errors',
      () {
    final failure = mapReportFirebaseError(
      FirebaseException(
        plugin: 'cloud_firestore',
        code: 'internal',
      ),
    );

    expect(failure, isA<ServerFailure>());
  });

  test('preserves application conflicts raised for stale report status', () {
    const failure = ConflictFailure('stale status');

    expect(mapReportFirebaseError(failure), same(failure));
  });
}
