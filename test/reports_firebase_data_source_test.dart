import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/core/errors/failures.dart';
import 'package:thiqa/features/reports/data/datasources/reports_firebase_data_source.dart';

class _UnauthenticatedAuth implements FirebaseAuth {
  @override
  User? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedFirestore implements FirebaseFirestore {
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      throw StateError('Firestore must not be accessed without a session');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('rejects a response before touching Firestore when no user is signed in',
      () async {
    final dataSource = ReportsFirebaseDataSource(
      auth: _UnauthenticatedAuth(),
      firestore: _UnusedFirestore(),
    );

    await expectLater(
      dataSource.addAdditionalInformation(
        id: 'report-1',
        information: 'additional details',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });
}
