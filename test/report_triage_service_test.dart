import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart' show FirebaseAIException;
import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/features/admin/data/services/report_triage_sanitizer.dart';
import 'package:thiqa/features/admin/data/services/report_triage_service.dart';
import 'package:thiqa/features/admin/domain/entities/report_triage.dart';
import 'package:thiqa/features/admin/domain/services/report_triage_model.dart';

const _validResponse = {
  'category': 'تصيد',
  'strength': 'medium',
  'strengthReasons': ['وردت وسيلة تواصل محددة'],
  'summary': 'يصف البلاغ محاولة تصيد.',
  'missingInfo': ['تاريخ الواقعة'],
  'redFlags': [],
  'urgent': false,
  'quality': 'actionable',
  'qualityReason': 'يتضمن واقعة يمكن مراجعتها.',
};

ReportTriageInput _input({
  String id = 'report-test',
  String description = 'تفاصيل واقعة تجريبية',
  String additionalInformation = '',
}) =>
    ReportTriageInput(
      reportId: id,
      ownerUid: 'owner-private',
      identifier: 'identifier-private',
      identifierType: 'رقم جوال',
      dealType: 'شراء',
      fraudType: 'تصيد',
      description: description,
      additionalInformation: additionalInformation,
      status: 'review',
    );

class _FakeModel implements ReportTriageModel {
  _FakeModel(List<Object> responses) : responses = List.of(responses);

  final List<Object> responses;
  final List<ReportTriageInput> received = [];

  @override
  Future<String> generate(ReportTriageInput report) async {
    received.add(report);
    final response = responses.removeAt(0);
    if (response is Exception) throw response;
    return response as String;
  }
}

void main() {
  group('ReportTriageSanitizer', () {
    const sanitizer = ReportTriageSanitizer();

    test('redacts email, link, account values, and Arabic numerals', () {
      final output = sanitizer.redact(
        'راسل test@example.invalid وافتح https://example.invalid/x '
        'أو example.invalid/path ثم الحساب @sample_user ورقم الحساب ١٢٣٤٥٦٧٨ '
        'ومعرف ABC123456',
      );

      expect(output, contains('[EMAIL_1]'));
      expect(output, contains('[URL_1]'));
      expect(output, contains('[URL_2]'));
      expect(output, contains('[ACCOUNT_1]'));
      expect(output, contains('[ACCOUNT_2]'));
      expect(output, contains('[ACCOUNT_3]'));
      expect(output, isNot(contains('١٢٣٤٥٦٧٨')));
      expect(output, isNot(contains('test@example.invalid')));
    });

    test('only exposes approved fields and hashes changed inputs', () {
      final report = _input();
      final fields = sanitizer.safeFields(report);

      expect(fields.keys.toSet(), {
        'description',
        'additionalInformation',
        'fraudType',
        'dealType',
        'identifierType',
      });
      expect(fields.values.join(' '), isNot(contains('identifier-private')));
      expect(fields.values.join(' '), isNot(contains('owner-private')));
      expect(
        sanitizer.inputHash(report),
        isNot(
          sanitizer.inputHash(
            _input(additionalInformation: 'معلومة جديدة'),
          ),
        ),
      );
      expect(
        sanitizer.inputHash(report),
        isNot(
          sanitizer.inputHash(
            ReportTriageInput(
              reportId: report.reportId,
              ownerUid: report.ownerUid,
              identifier: report.identifier,
              identifierType: report.identifierType,
              dealType: report.dealType,
              fraudType: report.fraudType,
              description: report.description,
              additionalInformation: report.additionalInformation,
              status: report.status,
              entityId: 'entity-linked',
              identifierId: 'identifier-linked',
            ),
          ),
        ),
      );
      expect(
        sanitizer.inputHash(report),
        isNot(
          sanitizer.inputHash(
            ReportTriageInput(
              reportId: report.reportId,
              ownerUid: report.ownerUid,
              identifier: report.identifier,
              identifierType: report.identifierType,
              dealType: report.dealType,
              fraudType: report.fraudType,
              description: report.description,
              additionalInformation: report.additionalInformation,
              status: report.status,
              updatedAt: DateTime(2026, 1, 1),
            ),
          ),
        ),
      );
    });
  });

  test('analyzes one hundred reports with a mocked model', () async {
    final responses = List<Object>.filled(
      100,
      jsonEncode(_validResponse),
    );
    final model = _FakeModel(responses);
    final service = ReportTriageService(model: model);

    for (var index = 0; index < 100; index++) {
      final result = await service.analyze(
        _input(id: 'report-$index', description: 'واقعة تجريبية رقم $index'),
      );
      expect(result.category, 'تصيد');
      expect(result.inputHash, isNotEmpty);
    }

    expect(model.received, hasLength(100));
    expect(model.received.every((report) => report.ownerUid.isEmpty), isTrue);
    expect(model.received.every((report) => report.identifier.isEmpty), isTrue);
  });

  test('retries one transient model failure', () async {
    final model = _FakeModel([
      TimeoutException('test timeout'),
      jsonEncode(_validResponse),
    ]);
    final service = ReportTriageService(model: model);

    final result = await service.analyze(_input());

    expect(result.quality, 'actionable');
    expect(model.received, hasLength(2));
  });

  test('rejects a response outside the schema after the retry', () async {
    final model = _FakeModel(['{}', '{}']);
    final service = ReportTriageService(model: model);

    await expectLater(service.analyze(_input()), throwsFormatException);
    expect(model.received, hasLength(2));
  });

  test('stops immediately when the model reports quota exhaustion', () async {
    final model = _FakeModel([
      FirebaseAIException('quota exceeded'),
      jsonEncode(_validResponse),
    ]);
    final service = ReportTriageService(model: model);

    await expectLater(
      service.analyze(_input()),
      throwsA(isA<TriageQuotaExceeded>()),
    );
    expect(model.received, hasLength(1));
  });
}
