import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart' show FirebaseAIException;
import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/features/admin/data/services/report_triage_sanitizer.dart';
import 'package:thiqa/features/admin/data/services/report_triage_service.dart';
import 'package:thiqa/features/admin/domain/entities/admin_report.dart';
import 'package:thiqa/features/admin/domain/entities/admin_stats.dart';
import 'package:thiqa/features/admin/domain/entities/report_triage.dart';
import 'package:thiqa/features/admin/domain/repositories/admin_repository.dart';
import 'package:thiqa/features/admin/domain/services/report_triage_model.dart';
import 'package:thiqa/features/admin/domain/usecases/decide_report.dart';
import 'package:thiqa/features/admin/domain/usecases/get_admin_stats.dart';
import 'package:thiqa/features/admin/domain/usecases/get_pending_reports.dart';
import 'package:thiqa/features/admin/presentation/bloc/admin_bloc.dart';
import 'package:thiqa/features/admin/presentation/bloc/admin_event.dart';
import 'package:thiqa/features/admin/presentation/bloc/admin_state.dart';
import 'package:thiqa/features/reports/domain/entities/new_report.dart';
import 'package:thiqa/features/reports/domain/entities/user_report.dart';
import 'package:thiqa/features/reports/domain/repositories/reports_repository.dart';
import 'package:thiqa/features/verification/domain/entities/entity.dart';
import 'package:thiqa/features/verification/domain/entities/evidence.dart';
import 'package:thiqa/features/verification/domain/entities/vote_type.dart';
import 'package:thiqa/features/verification/domain/repositories/verification_repository.dart';
import 'package:thiqa/features/verification/domain/usecases/get_evidence.dart';
import 'package:thiqa/features/verification/domain/usecases/search_entity.dart';

const _response = {
  'category': 'تصيد',
  'strength': 'medium',
  'strengthReasons': ['تفاصيل تجريبية'],
  'summary': 'بلاغ تجريبي للمراجعة.',
  'missingInfo': [],
  'redFlags': [],
  'urgent': false,
  'quality': 'actionable',
  'qualityReason': 'يتضمن تفاصيل قابلة للمراجعة.',
};

class _AdminRepository implements AdminRepository {
  _AdminRepository(this.reports);

  final List<AdminReport> reports;
  final List<ReportTriageAnalysis> saved = [];
  final List<String> loggedReports = [];
  final List<String> loggedStatuses = [];

  @override
  Future<List<AdminReport>> getPendingReports() async => reports;

  @override
  Future<AdminStats> getStats() async => const AdminStats(
        todayReports: '1',
        approvedReports: '0',
        totalUsers: '1',
      );

  @override
  Future<void> syncReportIdentifiers() async {}

  @override
  Future<void> saveReportIdentifiers({
    required ReportTriageInput report,
    required Set<String> identifierValues,
  }) async {}

  @override
  Future<ReportTriageAnalysis?> getTriageAnalysis(String reportId) async =>
      null;

  @override
  Future<ReportTriageAnalysis> saveTriageAnalysis({
    required ReportTriageInput report,
    required ReportTriageAnalysis analysis,
    required Set<String> identifierValues,
  }) async {
    saved.add(analysis);
    return analysis;
  }

  @override
  Future<ReportTriageAnalysis> saveTriageOverride({
    required String reportId,
    required String category,
    required String priority,
    required String section,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> writeTriageLog({
    required String reportId,
    required String status,
    required String? errorCode,
    required int latencyMs,
  }) async {
    loggedReports.add(reportId);
    loggedStatuses.add(status);
  }
}

class _ReportsRepository implements ReportsRepository {
  ReportStatus? decidedStatus;

  @override
  Stream<List<UserReport>> watchReports() => const Stream.empty();

  @override
  Future<void> submitReport(NewReport report) async {}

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
  }) async {
    decidedStatus = status;
  }
}

class _VerificationRepository implements VerificationRepository {
  @override
  Future<List<Entity>> getEntities() async => const [];

  @override
  Future<Entity> searchEntity(String query) async => const Entity(
        'معرّف تجريبي',
        'معرّف',
        EntityStatus.unknown,
        null,
        0,
        '—',
      );

  @override
  Future<List<Evidence>> getEvidence(Entity entity) async => const [];

  @override
  Future<Set<String>> getWatchedEntities() async => const {};

  @override
  Future<void> setWatchedEntity(String name, bool watched) async {}

  @override
  Future<VoteType?> getVote(String entityId) async => null;

  @override
  Future<void> setVote(String entityId, VoteType vote) async {}
}

class _Model implements ReportTriageModel {
  _Model({this.responseDelay, this.responseFor});

  final Future<String> Function()? responseDelay;
  final String Function(ReportTriageInput report)? responseFor;
  final Completer<void> firstCall = Completer<void>();
  int calls = 0;

  @override
  Future<String> generate(ReportTriageInput report) async {
    calls++;
    if (!firstCall.isCompleted) firstCall.complete();
    final delay = responseDelay;
    if (delay != null) return await delay();
    return responseFor?.call(report) ?? jsonEncode(_response);
  }
}

AdminReport _report(int index) => AdminReport(
      id: 'report-$index',
      subject: 'identifier-$index',
      type: 'تصيد',
      submitted: '01/01/2026',
      reporter: 'مستخدم',
      description: 'تفاصيل تجريبية $index',
      ownerUid: 'owner-$index',
      identifierType: 'رابط',
      dealType: 'شراء',
      identifier: 'identifier-$index',
      createdAt: DateTime(2026, 1, 1).add(Duration(minutes: index)),
    );

AdminBloc _createBloc({
  required _AdminRepository adminRepository,
  required _Model model,
  required ReportsRepository reportsRepository,
}) {
  final verification = _VerificationRepository();
  return AdminBloc(
    getPendingReports: GetPendingReports(adminRepository),
    getAdminStats: GetAdminStats(adminRepository),
    decideReport: DecideReport(reportsRepository),
    adminRepository: adminRepository,
    triageService: ReportTriageService(model: model),
    triageSanitizer: const ReportTriageSanitizer(),
    searchEntity: SearchEntity(verification),
    getEvidence: GetEvidence(verification),
  );
}

void main() {
  test('analyzes the queue sequentially and persists logs', () async {
    final repository = _AdminRepository(
      List.generate(21, _report),
    );
    final model = _Model();
    final reportsRepository = _ReportsRepository();
    final bloc = _createBloc(
      adminRepository: repository,
      model: model,
      reportsRepository: reportsRepository,
    );
    addTearDown(bloc.close);

    final completed = bloc.stream.firstWhere(
      (state) => state.analysisStatus == AdminAnalysisStatus.completed,
    );
    bloc.add(const AdminStarted());
    final state = await completed.timeout(const Duration(seconds: 2));

    expect(model.calls, 21);
    expect(repository.saved, hasLength(21));
    expect(repository.loggedReports, hasLength(21));
    expect(state.analysisProgress, 21);
    expect(state.analysisTotal, 21);
  });

  test('prevents a second run and stops after the in-flight report', () async {
    final response = Completer<String>();
    final repository = _AdminRepository(List.generate(40, _report));
    final model = _Model(responseDelay: () => response.future);
    final bloc = _createBloc(
      adminRepository: repository,
      model: model,
      reportsRepository: _ReportsRepository(),
    );
    addTearDown(bloc.close);

    final stopped = bloc.stream.firstWhere(
      (state) => state.analysisStatus == AdminAnalysisStatus.stopped,
    );
    bloc.add(const AdminStarted());
    await model.firstCall.future.timeout(const Duration(seconds: 1));
    bloc
      ..add(const AdminAnalysisStarted())
      ..add(const AdminAnalysisStarted())
      ..add(const AdminAnalysisStopped());
    response.complete(jsonEncode(_response));

    final state = await stopped.timeout(const Duration(seconds: 2));
    expect(model.calls, 1);
    expect(state.analysisProgress, 1);
    expect(repository.saved, hasLength(1));
  });

  test('keeps approval on the existing report decision use case', () async {
    final repository = _AdminRepository([_report(1)]);
    final reportsRepository = _ReportsRepository();
    final bloc = _createBloc(
      adminRepository: repository,
      model: _Model(),
      reportsRepository: reportsRepository,
    );
    addTearDown(bloc.close);

    final loaded = bloc.stream.firstWhere(
      (state) => state.analysisStatus == AdminAnalysisStatus.completed,
    );
    bloc.add(const AdminStarted());
    await loaded.timeout(const Duration(seconds: 2));
    final selected = bloc.stream.firstWhere(
      (state) => state.selected?.id == 'report-1',
    );
    bloc.add(AdminReportSelected(_report(1)));
    await selected.timeout(const Duration(seconds: 1));
    final removed = bloc.stream.firstWhere(
      (state) => state.queue.isEmpty,
    );
    bloc.add(
      const AdminDecisionSubmitted(
        status: ReportStatus.approved,
        note: '',
      ),
    );

    final state = await removed.timeout(const Duration(seconds: 2));
    expect(reportsRepository.decidedStatus, ReportStatus.approved);
    expect(state.queue, isEmpty);
  });

  test('continues the batch after one invalid model response', () async {
    final repository = _AdminRepository(List.generate(2, _report));
    final model = _Model(
      responseFor: (report) =>
          report.reportId == 'report-0' ? '{}' : jsonEncode(_response),
    );
    final bloc = _createBloc(
      adminRepository: repository,
      model: model,
      reportsRepository: _ReportsRepository(),
    );
    addTearDown(bloc.close);

    final completed = bloc.stream.firstWhere(
      (state) => state.analysisStatus == AdminAnalysisStatus.completed,
    );
    bloc.add(const AdminStarted());
    final state = await completed.timeout(const Duration(seconds: 2));

    expect(model.calls, 3);
    expect(repository.saved, hasLength(1));
    expect(repository.loggedStatuses, ['error', 'success']);
    expect(state.analysisErrors, contains('report-0'));
  });

  test('stops the batch when the model quota is exhausted', () async {
    final repository = _AdminRepository(List.generate(3, _report));
    final model = _Model(
      responseFor: (_) => throw FirebaseAIException('quota exceeded'),
    );
    final bloc = _createBloc(
      adminRepository: repository,
      model: model,
      reportsRepository: _ReportsRepository(),
    );
    addTearDown(bloc.close);

    final quota = bloc.stream.firstWhere(
      (state) => state.analysisStatus == AdminAnalysisStatus.quota,
    );
    bloc.add(const AdminStarted());
    final state = await quota.timeout(const Duration(seconds: 2));

    expect(model.calls, 1);
    expect(repository.loggedStatuses, ['quota']);
    expect(state.analysisProgress, 1);
    expect(state.analysisErrors, contains('report-0'));
  });
}
