import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/core/errors/failures.dart';
import 'package:thiqa/features/reports/domain/entities/new_report.dart';
import 'package:thiqa/features/reports/domain/entities/user_report.dart';
import 'package:thiqa/features/reports/domain/repositories/reports_repository.dart';
import 'package:thiqa/features/reports/domain/usecases/add_report_information.dart';

class _ReportsRepository implements ReportsRepository {
  String? reportId;
  String? information;

  @override
  Stream<List<UserReport>> watchReports() => const Stream.empty();

  @override
  Future<void> submitReport(NewReport report) async {}

  @override
  Future<void> addAdditionalInformation({
    required String id,
    required String information,
  }) async {
    reportId = id;
    this.information = information;
  }

  @override
  Future<void> updateReportStatus({
    required String id,
    required ReportStatus status,
    required String detail,
  }) async {}
}

void main() {
  test('trims and forwards valid additional information', () async {
    final repository = _ReportsRepository();
    final useCase = AddReportInformation(repository);

    await useCase(const AddReportInformationParams(
      reportId: 'report-1',
      information: '  تفاصيل إضافية  ',
    ));

    expect(repository.reportId, 'report-1');
    expect(repository.information, 'تفاصيل إضافية');
  });

  test('rejects empty report ids and empty trimmed responses', () {
    final useCase = AddReportInformation(_ReportsRepository());

    expect(
      () => useCase(const AddReportInformationParams(
        reportId: '',
        information: 'valid response',
      )),
      throwsA(isA<ValidationFailure>()),
    );
    expect(
      () => useCase(const AddReportInformationParams(
        reportId: 'report-1',
        information: '   ',
      )),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('rejects information longer than 1000 characters', () {
    final useCase = AddReportInformation(_ReportsRepository());

    expect(
      () => useCase(AddReportInformationParams(
        reportId: 'report-1',
        information: List.filled(1001, 'x').join(),
      )),
      throwsA(isA<ValidationFailure>()),
    );
  });
}
