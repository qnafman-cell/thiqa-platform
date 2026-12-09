import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thiqa/app/localization/app_localizations.dart';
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
import 'package:thiqa/features/admin/presentation/screens/admin_screen.dart';
import 'package:thiqa/features/reports/domain/repositories/reports_repository.dart';
import 'package:thiqa/features/verification/domain/repositories/verification_repository.dart';
import 'package:thiqa/features/verification/domain/usecases/get_evidence.dart';
import 'package:thiqa/features/verification/domain/usecases/search_entity.dart';

const _modelResponse = {
  'category': 'تصيد',
  'strength': 'medium',
  'strengthReasons': ['تفاصيل تجريبية'],
  'summary': 'تفاصيل قابلة للمراجعة.',
  'missingInfo': [],
  'redFlags': [],
  'urgent': false,
  'quality': 'actionable',
  'qualityReason': 'قابل للمراجعة.',
};

class _AdminRepository extends Fake implements AdminRepository {
  _AdminRepository(this.reports);

  final List<AdminReport> reports;

  @override
  Future<List<AdminReport>> getPendingReports() async => reports;

  @override
  Future<AdminStats> getStats() async => const AdminStats(
        todayReports: '2',
        approvedReports: '1',
        totalUsers: '3',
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
  }) async =>
      analysis;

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
  }) async {}
}

class _ReportsRepository extends Fake implements ReportsRepository {}

class _VerificationRepository extends Fake implements VerificationRepository {}

class _Model implements ReportTriageModel {
  @override
  Future<String> generate(ReportTriageInput report) async =>
      jsonEncode(_modelResponse);
}

AdminReport _report(String id, String quality, String summary) {
  final report = AdminReport(
    id: id,
    subject: id,
    type: 'تصيد',
    submitted: '01/01/2026',
    reporter: 'مستخدم',
    ownerUid: 'owner-$id',
    identifierType: 'رابط',
    dealType: 'شراء',
    identifier: id,
    description: 'وصف تجريبي',
    createdAt: DateTime(2026, 1, 1),
  );
  final input = ReportTriageInput(
    reportId: report.id,
    ownerUid: report.ownerUid,
    identifier: report.identifier,
    identifierType: report.identifierType,
    dealType: report.dealType,
    fraudType: report.type,
    description: report.description,
    additionalInformation: report.additionalInformation,
    status: report.status,
  );
  final service = ReportTriageService(model: _Model());
  return report.copyWith(
    triageAnalysis: ReportTriageAnalysis(
      category: 'تصيد',
      strength: 'medium',
      strengthReasons: const ['تفاصيل تجريبية'],
      summary: summary,
      missingInfo: const [],
      redFlags: const [],
      urgent: false,
      quality: quality,
      qualityReason: 'تجريبي.',
      inputHash: service.inputHash(input),
      model: 'test',
      promptVersion: '1',
    ),
  );
}

void main() {
  testWidgets('renders the Arabic review tabs and filters their queues',
      (tester) async {
    final repository = _AdminRepository([
      _report('report-review', 'actionable', 'مراجعة'),
      _report('report-needs-info', 'needs_info', 'معلومات ناقصة'),
    ]);
    final verification = _VerificationRepository();
    final bloc = AdminBloc(
      getPendingReports: GetPendingReports(repository),
      getAdminStats: GetAdminStats(repository),
      decideReport: DecideReport(_ReportsRepository()),
      adminRepository: repository,
      triageService: ReportTriageService(model: _Model()),
      triageSanitizer: const ReportTriageSanitizer(),
      searchEntity: SearchEntity(verification),
      getEvidence: GetEvidence(verification),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: BlocProvider.value(
          value: bloc,
          child: const Scaffold(
            body: SingleChildScrollView(child: AdminScreen()),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('لوحة مراجعة البلاغات'), findsOneWidget);
    expect(find.text('للمراجعة (1)'), findsOneWidget);
    expect(find.text('تنقصها معلومات (1)'), findsOneWidget);
    expect(find.text('report-review'), findsWidgets);

    final needsInfoTab = find.text('تنقصها معلومات (1)');
    await tester.ensureVisible(needsInfoTab);
    await tester.pumpAndSettle();
    await tester.tap(needsInfoTab);
    await tester.pumpAndSettle();
    expect(find.text('report-needs-info'), findsWidgets);
    expect(find.text('report-review'), findsNothing);
  });
}
