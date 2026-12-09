import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:thiqa/features/verification/data/entity_identifier.dart';
import 'package:thiqa/features/verification/data/models/entity_model.dart';
import 'package:thiqa/features/verification/domain/entities/entity.dart';

void main() {
  test('normalizes identifiers consistently for lookup and aggregation', () {
    expect(normalizeEntityIdentifier('  SHOP.Example  '), 'shop.example');
    expect(
        entityDocumentId(' SHOP.Example '), entityDocumentId('shop.example'));
  });

  test('maps an entity document without inventing a trust score', () {
    final entity = EntityModel.fromMap('entity-1', {
      'name': 'متجر',
      'type': 'متجر إلكتروني',
      'status': 'danger',
      'reports': 2,
      'updatedAt': Timestamp.fromDate(DateTime(2026, 12, 3)),
    });

    expect(entity.id, 'entity-1');
    expect(entity.status, EntityStatus.danger);
    expect(entity.reports, 2);
    expect(entity.score, isNull);
    expect(entity.totalReports, isNull);
  });

  test('normalizes typed identifiers without folding URL paths', () {
    expect(
      normalizeIdentifierValue('رقم جوال', '٠٧٧٧-١٢٣'),
      '0777123',
    );
    expect(
      normalizeIdentifierValue('محفظة', '  WALLET ١٢٣ '),
      'wallet123',
    );
    expect(
      normalizeIdentifierValue('رابط', 'HTTPS://example.test/Case'),
      'HTTPS://example.test/Case',
    );
    expect(
      entityIdentifierDocumentIdFor('محفظة', 'WALLET ١٢٣'),
      entityIdentifierDocumentIdFor('محفظة', 'wallet123'),
    );
    expect(
      entityIdentifierDocumentIdFor('محفظة', '123'),
      isNot(entityIdentifierDocumentIdFor('رقم جوال', '123')),
    );
  });

  test('normalizes Unicode separators consistently for identifier keys', () {
    const spacedWallet = 'WALLET\u00a0\u2009١٢٣';
    const normalizedWallet = 'wallet123';

    expect(
      normalizeIdentifierValue('محفظة', spacedWallet),
      normalizedWallet,
    );
    expect(
      entityIdentifierDocumentIdFor('محفظة', spacedWallet),
      entityIdentifierDocumentIdFor('محفظة', normalizedWallet),
    );
    expect(normalizeEntityIdentifier('SHOP\u0085Example'), 'shopexample');
  });

  test('rejects malformed Firestore entity records', () {
    expect(
      () => EntityModel.fromMap('entity-1', const {
        'name': 'متجر',
        'type': 'متجر إلكتروني',
        'status': 'not-a-status',
        'reports': 'two',
      }),
      throwsFormatException,
    );
  });
}
