import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/features/reports/domain/entities/new_report.dart';
import 'package:thiqa/features/reports/domain/entities/user_report.dart';
import 'package:thiqa/features/reports/domain/repositories/reports_repository.dart';
import 'package:thiqa/features/reports/domain/usecases/add_report_information.dart';
import 'package:thiqa/features/reports/domain/usecases/watch_user_reports.dart';
import 'package:thiqa/features/reports/presentation/bloc/reports_bloc.dart';
import 'package:thiqa/features/reports/presentation/bloc/reports_event.dart';
import 'package:thiqa/features/reports/presentation/bloc/reports_state.dart';

class _ReportsRepository implements ReportsRepository {
  _ReportsRepository(this.reportStream);

  final Stream<List<UserReport>> reportStream;
  String? addedReportId;
  String? addedInformation;

  @override
  Stream<List<UserReport>> watchReports() => reportStream;

  @override
  Future<void> submitReport(NewReport report) async {}

  @override
  Future<void> addAdditionalInformation({
    required String id,
    required String information,
  }) async {
    addedReportId = id;
    addedInformation = information;
  }

  @override
  Future<void> updateReportStatus({
    required String id,
    required ReportStatus status,
    required String detail,
  }) async {}
}

void main() {
  test('loads reports while signed in and cancels the stream on sign out',
      () async {
    var cancelled = false;
    final controller = StreamController<List<UserReport>>(
      onCancel: () => cancelled = true,
    );
    final bloc = ReportsBloc(
      watchUserReports: WatchUserReports(_ReportsRepository(controller.stream)),
      addReportInformation: AddReportInformation(
        _ReportsRepository(const Stream<List<UserReport>>.empty()),
      ),
    );
    addTearDown(bloc.close);
    addTearDown(controller.close);

    final loading = bloc.stream.firstWhere(
      (state) => state.status == ReportsStatus.loading,
    );
    bloc.add(const ReportsStarted());
    await loading.timeout(const Duration(seconds: 1));

    const additionalInformation = 'مراجعة refund رقم THQ-١٢٣-456';
    const report = UserReport(
      id: 'report-1',
      subject: 'محفظة',
      type: 'تصيد',
      date: '03/12/2026',
      status: ReportStatus.review,
      detail: 'ينتظر المراجعة',
      additionalInformation: additionalInformation,
    );
    final loaded = bloc.stream.firstWhere(
      (state) => state.status == ReportsStatus.success,
    );
    controller.add(const [report]);
    final loadedState = await loaded.timeout(const Duration(seconds: 1));
    expect(loadedState.reports, [report]);
    expect(
      loadedState.reports.single.additionalInformation,
      additionalInformation,
    );

    final stopped = bloc.stream.firstWhere(
      (state) => state.status == ReportsStatus.initial,
    );
    bloc.add(const ReportsStopped());
    await stopped.timeout(const Duration(seconds: 1));
    expect(cancelled, isTrue);
  });

  test('submits additional information and reports success to the user',
      () async {
    final repository =
        _ReportsRepository(const Stream<List<UserReport>>.empty());
    final bloc = ReportsBloc(
      watchUserReports: WatchUserReports(repository),
      addReportInformation: AddReportInformation(repository),
    );
    addTearDown(bloc.close);

    final submitted = bloc.stream.firstWhere(
      (state) => state.notice != null,
    );
    const information = 'يرجى مراجعة payment ID: THQ-١٢٣-456!';
    bloc.add(const ReportAdditionalInformationSubmitted(
      reportId: 'report-1',
      information: '  يرجى مراجعة payment ID: THQ-١٢٣-456!  ',
    ));

    final state = await submitted.timeout(const Duration(seconds: 1));
    expect(repository.addedReportId, 'report-1');
    expect(repository.addedInformation, information);
    expect(state.notice?.text, 'تم إرسال المعلومات للمراجعة');
  });
}
