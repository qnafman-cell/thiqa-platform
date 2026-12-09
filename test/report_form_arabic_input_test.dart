import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/features/reports/domain/entities/new_report.dart';
import 'package:thiqa/features/reports/domain/entities/user_report.dart';
import 'package:thiqa/features/reports/domain/repositories/reports_repository.dart';
import 'package:thiqa/features/reports/domain/usecases/submit_report.dart';
import 'package:thiqa/features/reports/presentation/bloc/report_form_bloc.dart';
import 'package:thiqa/features/reports/presentation/bloc/report_form_event.dart';
import 'package:thiqa/features/reports/presentation/bloc/report_form_state.dart';

class _ReportsRepository implements ReportsRepository {
  NewReport? submittedReport;

  @override
  Future<void> submitReport(NewReport report) async {
    submittedReport = report;
  }

  @override
  Future<void> addAdditionalInformation({
    required String id,
    required String information,
  }) async {}

  @override
  Future<void> updateReportStatus({
    required String id,
    required ReportStatus status,
    required String detail,
  }) async {}

  @override
  Stream<List<UserReport>> watchReports() =>
      const Stream<List<UserReport>>.empty();
}

void main() {
  test('preserves mixed Arabic report text through submission', () async {
    final repository = _ReportsRepository();
    final bloc = ReportFormBloc(
      submitReport: SubmitReport(repository),
    );
    addTearDown(bloc.close);

    const description = 'تم تحويل ١٢٣ ر.ي. إلى payment ID THQ-456!';

    final identifierChanged = bloc.stream.firstWhere(
      (state) => state.identifier == 'محفظة اختبار ١٢٣',
    );
    bloc.add(const ReportFormChanged(
      identifierType: 'محفظة',
      dealType: 'شراء',
      identifier: 'محفظة اختبار ١٢٣',
    ));
    await identifierChanged.timeout(const Duration(seconds: 1));

    final detailsStep = bloc.stream.firstWhere((state) => state.step == 2);
    bloc.add(const ReportFormNextPressed());
    await detailsStep.timeout(const Duration(seconds: 1));

    final detailsChanged = bloc.stream.firstWhere(
      (state) => state.description == description,
    );
    bloc.add(const ReportFormChanged(
      fraudType: 'بيع وهمي',
      description: description,
    ));
    await detailsChanged.timeout(const Duration(seconds: 1));

    final evidenceStep = bloc.stream.firstWhere((state) => state.step == 3);
    bloc.add(const ReportFormNextPressed());
    await evidenceStep.timeout(const Duration(seconds: 1));

    final reviewStep = bloc.stream.firstWhere((state) => state.step == 4);
    bloc.add(const ReportFormNextPressed());
    await reviewStep.timeout(const Duration(seconds: 1));

    final consentChanged = bloc.stream.firstWhere((state) => state.consent);
    bloc.add(const ReportFormChanged(consent: true));
    await consentChanged.timeout(const Duration(seconds: 1));

    final submitted = bloc.stream.firstWhere(
      (state) => state.status == ReportFormStatus.success,
    );
    bloc.add(const ReportFormNextPressed());
    await submitted.timeout(const Duration(seconds: 1));

    expect(repository.submittedReport?.description, description);
  });
}
