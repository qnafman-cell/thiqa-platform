
import 'package:flutter/material.dart';
import 'admin_report_review_screen.dart';
import '../data/reports_data.dart';

const reportsNavy = Color(0xFF173B57);
const reportsTeal = Color(0xFF238B78);
const reportsBg = Color(0xFFF5F7F8);
const reportsBorder = Color(0xFFDFE3EA);
const reportsSecondary = Color(0xFF718096);

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String selectedFilter = 'الكل';

  final List<String> filters = [
    'الكل',
    'قيد المراجعة',
    'معتمد',
    'مرفوض',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredReports {
    return ReportsData.reports.where((report) {
      final matchesFilter = selectedFilter == 'الكل' ||
          report['status'] == selectedFilter;

      final query = _searchController.text.trim().toLowerCase();

      final matchesSearch = query.isEmpty ||
          report['id'].toString().toLowerCase().contains(query) ||
          report['name'].toString().toLowerCase().contains(query) ||
          report['identifier'].toString().toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  Color statusColor(String status) {
    switch (status) {
      case 'معتمد':
        return reportsTeal;
      case 'مرفوض':
        return Colors.redAccent;
      default:
        return const Color(0xFFE6A23C);
    }
  }

  // فتح صفحة المراجعة واستقبال قرار المشرف
  Future<void> _openReportReview(
      Map<String, dynamic> report,
      ) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminReportReviewScreen(
          report: report,
        ),
      ),
    );

    if (result == null || !mounted) {
      return;
    }

    // تحديث البلاغ في مصدر البيانات المشترك
    setState(() {
      final index = ReportsData.reports.indexWhere(
            (item) => item['id'] == report['id'],
      );

      if (index != -1) {
        ReportsData.reports[index]['status'] = result;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم تحديث حالة البلاغ ${report['id']} إلى: $result',
        ),
        backgroundColor: statusColor(result),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: reportsBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: reportsNavy),
          title: const Text(
            'إدارة البلاغات',
            style: TextStyle(
              color: reportsNavy,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'جميع البلاغات',
                    style: TextStyle(
                      color: reportsNavy,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'ابحث عن البلاغات وتابع حالة مراجعتها',
                    style: TextStyle(
                      color: reportsSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // البحث
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'ابحث برقم البلاغ أو اسم الجهة أو المعرّف',
                      hintStyle: const TextStyle(fontSize: 12),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: reportsSecondary,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: reportsBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: reportsBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: reportsTeal,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // الفلاتر
                  SizedBox(
                    height: 39,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filters.length,
                      separatorBuilder: (_, _) =>
                      const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final filter = filters[index];
                        final selected = selectedFilter == filter;

                        return ChoiceChip(
                          label: Text(filter),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              selectedFilter = filter;
                            });
                          },
                          selectedColor: reportsNavy,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: selected
                                ? reportsNavy
                                : reportsBorder,
                          ),
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : reportsNavy,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          showCheckmark: false,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // عدد النتائج
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              child: Row(
                children: [
                  const Text(
                    'النتائج',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: reportsNavy,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${filteredReports.length} بلاغ',
                    style: const TextStyle(
                      fontSize: 12,
                      color: reportsSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // قائمة البلاغات
            Expanded(
              child: filteredReports.isEmpty
                  ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 55,
                      color: reportsSecondary,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'لا توجد بلاغات مطابقة',
                      style: TextStyle(
                        color: reportsSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  5,
                  18,
                  20,
                ),
                itemCount: filteredReports.length,
                itemBuilder: (context, index) {
                  final report = filteredReports[index];

                  return _ReportCard(
                    report: report,
                    statusColor: statusColor(
                      report['status'].toString(),
                    ),
                    onTap: () {
                      _openReportReview(report);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final Color statusColor;
  final VoidCallback onTap;

  const _ReportCard({
    required this.report,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: reportsBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  report['id'].toString(),
                  style: const TextStyle(
                    color: reportsTeal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    report['status'].toString(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 13),

            Text(
              report['name'].toString(),
              style: const TextStyle(
                color: reportsNavy,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 9),

            Row(
              children: [
                const Icon(
                  Icons.tag_rounded,
                  size: 15,
                  color: reportsSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    report['identifier'].toString(),
                    style: const TextStyle(
                      color: reportsSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 7),

            Row(
              children: [
                const Icon(
                  Icons.category_outlined,
                  size: 15,
                  color: reportsSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  report['type'].toString(),
                  style: const TextStyle(
                    color: reportsSecondary,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: reportsSecondary,
                ),
                const SizedBox(width: 5),
                Text(
                  report['date'].toString(),
                  style: const TextStyle(
                    color: reportsSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            const Divider(
              height: 1,
              color: reportsBorder,
            ),

            const SizedBox(height: 12),

            const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'عرض تفاصيل البلاغ',
                  style: TextStyle(
                    color: reportsTeal,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 6),
                Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: reportsTeal,
                  size: 13,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
