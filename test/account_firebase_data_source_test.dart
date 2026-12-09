// Firebase references are sealed; implement only the calls used by this test.
// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/core/errors/failures.dart';
import 'package:thiqa/features/account/data/datasources/account_firebase_data_source.dart';
import 'package:thiqa/features/account/domain/entities/account_name_update_result.dart';

class _FakeAuth implements FirebaseAuth {
  _FakeAuth(this.currentUser);

  @override
  final User? currentUser;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements User {
  _FakeUser({
    required this.uid,
    required this.displayName,
    this.failDisplayNameUpdate = false,
  });

  @override
  final String uid;

  @override
  String? displayName;

  @override
  String? get email => 'reporter@example.test';

  final bool failDisplayNameUpdate;
  var displayNameUpdateCount = 0;

  @override
  Future<void> updateDisplayName(String? displayName) async {
    displayNameUpdateCount++;
    if (failDisplayNameUpdate) {
      throw FirebaseAuthException(code: 'network-request-failed');
    }
    this.displayName = displayName;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirebaseFirestore {
  _FakeFirestore(this.userData);

  final Map<String, dynamic> userData;
  var updateFailed = false;
  var written = false;
  var failReadsAfterWrite = false;
  var readCount = 0;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _FakeCollection(this, path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCollection implements CollectionReference<Map<String, dynamic>> {
  _FakeCollection(this.firestore, this.collectionName);

  @override
  final _FakeFirestore firestore;
  final String collectionName;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _FakeDocumentReference(firestore, collectionName, path ?? 'generated');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDocumentReference
    implements DocumentReference<Map<String, dynamic>> {
  _FakeDocumentReference(this.firestore, this.collectionName, this.id);

  @override
  final _FakeFirestore firestore;
  final String collectionName;

  @override
  final String id;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get(
      [GetOptions? options]) async {
    firestore.readCount++;
    if (firestore.failReadsAfterWrite && firestore.written) {
      throw StateError('read after update failed');
    }
    return _FakeDocumentSnapshot(firestore.userData);
  }

  @override
  Future<void> update(Map<Object, Object?> data) async {
    if (firestore.updateFailed) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      );
    }
    for (final entry in data.entries) {
      final key = entry.key;
      if (key is String) firestore.userData[key] = entry.value;
    }
    firestore.written = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDocumentSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  _FakeDocumentSnapshot(this._data);

  final Map<String, dynamic> _data;

  @override
  bool get exists => true;

  @override
  Map<String, dynamic> data() => Map.of(_data);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const initialProfile = {
    'name': 'Old Name',
    'role': 'user',
    'ratingsCount': 3,
    'contributionRate': 12,
  };

  test('reads the Firestore profile name instead of a stale Auth name',
      () async {
    final user = _FakeUser(uid: 'user-1', displayName: 'Stale Auth Name');
    final source = AccountFirebaseDataSource(
      auth: _FakeAuth(user),
      firestore: _FakeFirestore(Map.of(initialProfile)),
    );

    final profile = await source.getProfile(isAdmin: false);

    expect(profile.displayName, 'Old Name');
  });

  test('reads an Arabic profile name unchanged from Firestore', () async {
    final user = _FakeUser(uid: 'user-1', displayName: 'Stale Auth Name');
    final source = AccountFirebaseDataSource(
      auth: _FakeAuth(user),
      firestore: _FakeFirestore({
        ...initialProfile,
        'name': 'فاطمة المهدي',
      }),
    );

    final profile = await source.getProfile(isAdmin: false);

    expect(profile.displayName, 'فاطمة المهدي');
  });

  test('saves the profile name and returns it without a post-write read',
      () async {
    final user = _FakeUser(uid: 'user-1', displayName: 'Old Name');
    final firestore = _FakeFirestore(Map.of(initialProfile))
      ..failReadsAfterWrite = true;
    final source = AccountFirebaseDataSource(
      auth: _FakeAuth(user),
      firestore: firestore,
    );

    final AccountNameUpdateResult result = await source.updateDisplayName(
      name: 'فاطمة المهدي',
      isAdmin: false,
    );

    expect(firestore.userData['name'], 'فاطمة المهدي');
    expect(firestore.readCount, 1);
    expect(result.profile.displayName, 'فاطمة المهدي');
    expect(result.profile.ratingsCount, '3');
    expect(result.authDisplayNameSynced, isTrue);
    expect(user.displayName, 'فاطمة المهدي');
  });

  test('rejects invalid names before reading or writing Firestore', () async {
    final user = _FakeUser(uid: 'user-1', displayName: 'Old Name');
    final firestore = _FakeFirestore(Map.of(initialProfile));
    final source = AccountFirebaseDataSource(
      auth: _FakeAuth(user),
      firestore: firestore,
    );

    await expectLater(
      source.updateDisplayName(name: ' ', isAdmin: false),
      throwsA(isA<ValidationFailure>()),
    );

    expect(firestore.readCount, 0);
    expect(firestore.written, isFalse);
    expect(user.displayNameUpdateCount, 0);
  });

  test('reports partial success when Firebase Auth name sync fails', () async {
    final user = _FakeUser(
      uid: 'user-1',
      displayName: 'Old Name',
      failDisplayNameUpdate: true,
    );
    final firestore = _FakeFirestore(Map.of(initialProfile));
    final source = AccountFirebaseDataSource(
      auth: _FakeAuth(user),
      firestore: firestore,
    );

    final result = await source.updateDisplayName(
      name: '  New Name  ',
      isAdmin: false,
    );

    expect(firestore.userData['name'], 'New Name');
    expect(result.profile.displayName, 'New Name');
    expect(result.authDisplayNameSynced, isFalse);
    expect(user.displayNameUpdateCount, 1);
  });

  test('does not report success or sync Auth when the Firestore write fails',
      () async {
    final user = _FakeUser(uid: 'user-1', displayName: 'Old Name');
    final firestore = _FakeFirestore(Map.of(initialProfile))
      ..updateFailed = true;
    final source = AccountFirebaseDataSource(
      auth: _FakeAuth(user),
      firestore: firestore,
    );

    await expectLater(
      source.updateDisplayName(name: 'New Name', isAdmin: false),
      throwsA(isA<FirebaseException>()),
    );
    expect(user.displayNameUpdateCount, 0);
    expect(firestore.userData['name'], 'Old Name');
  });
}
