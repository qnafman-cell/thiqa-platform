
import 'package:flutter/material.dart';
import '../data/reports_data.dart';

const statsNavy = Color(0xFF173B57);
const statsTeal = Color(0xFF238B78);
const statsBg = Color(0xFFF5F7F8);
const statsBorder = Color(0xFFDFE3EA);
const statsSecondary = Color(0xFF718096);

class AdminStatisticsScreen extends StatefulWidget {
  const AdminStatisticsScreen({super.key});

  @override
  State<AdminStatisticsScreen> createState() =>
      _AdminStatisticsScreenState();
}

class _AdminStatisticsScreenState extends State<AdminStatisticsScreen> {
  String selectedPeriod = 'هذا الشهر';

  final List<String> periods = [
    'هذا الأسبوع',
    'هذا الشهر',
    'هذا العام',
  ];

  double _percentage(int count, int total) {
    if (total == 0) return 0;
    return count / total;
  }

  String _percentageLabel(int count, int total) {
    if (total == 0) return '0%';
    return '${(count / total * 100).round()}%';
  }

  @override
  Widget build(BuildContext context) {
    // قراءة الإحصائيات من مصدر البيانات المشترك
    final total = ReportsData.total;
    final pending = ReportsData.pending;
    final approved = ReportsData.approved;
    final rejected = ReportsData.rejected;

    // البلاغات التي انتهت مراجعتها
    final reviewed = approved + rejected;

    final reviewPercentage = _percentage(reviewed, total);
    final reviewPercentageLabel =
    _percentageLabel(reviewed, total);

    // حساب أنواع الجهات من البلاغات الموجودة
    final categories = [
      {
        'title': 'متاجر إلكترونية',
        'type': 'متجر إلكتروني',
        'icon': Icons.store_outlined,
      },
      {
        'title': 'أرقام هواتف',
        'type': 'رقم هاتف',
        'icon': Icons.phone_outlined,
      },
      {
        'title': 'محافظ إلكترونية',
        'type': 'محفظة إلكترونية',
        'icon': Icons.account_balance_wallet_outlined,
      },
      {
        'title': 'شركات وجهات أخرى',
        'type': 'أخرى',
        'icon': Icons.business_outlined,
      },
    ];

    final categoryCounts = <String, int>{};

    for (final category in categories) {
      categoryCounts[category['type'] as String] = 0;
    }

    for (final report in ReportsData.reports) {
      final type = report['type']?.toString() ?? '';

      if (categoryCounts.containsKey(type)) {
        categoryCounts[type] = categoryCounts[type]! + 1;
      } else {
        categoryCounts['أخرى'] =
            (categoryCounts['أخرى'] ?? 0) + 1;
      }
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: statsBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: statsNavy),
          title: const Text(
            'التقارير والإحصائيات',
            style: TextStyle(
              color: statsNavy,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'نظرة عامة على أداء المنصة',
                style: TextStyle(
                  color: statsNavy,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'تابع حركة البلاغات ونتائج المراجعة',
                style: TextStyle(
                  color: statsSecondary,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 20),

              // اختيار الفترة
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: statsBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedPeriod,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: statsNavy,
                    ),
                    items: periods.map((period) {
                      return DropdownMenuItem(
                        value: period,
                        child: Text(
                          period,
                          style: const TextStyle(
                            color: statsNavy,
                            fontSize: 13,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedPeriod = value;
                        });
                      }
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // بطاقات الإحصائيات
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _StatsCard(
                    title: 'إجمالي البلاغات',
                    value: total.toString(),
                    icon: Icons.assignment_outlined,
                    color: statsNavy,
                  ),
                  _StatsCard(
                    title: 'قيد المراجعة',
                    value: pending.toString(),
                    icon: Icons.pending_actions_outlined,
                    color: const Color(0xFFE6A23C),
                  ),
                  _StatsCard(
                    title: 'البلاغات المعتمدة',
                    value: approved.toString(),
                    icon: Icons.verified_outlined,
                    color: statsTeal,
                  ),
                  _StatsCard(
                    title: 'البلاغات المرفوضة',
                    value: rejected.toString(),
                    icon: Icons.cancel_outlined,
                    color: Colors.redAccent,
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // توزيع البلاغات حسب الحالة
              const _SectionTitle(
                title: 'توزيع البلاغات حسب الحالة',
                icon: Icons.pie_chart_outline_rounded,
              ),

              const SizedBox(height: 14),

              _ChartCard(
                child: Column(
                  children: [
                    _DistributionBar(
                      title: 'معتمد',
                      count: approved,
                      percentage: _percentage(approved, total),
                      color: statsTeal,
                    ),
                    const SizedBox(height: 17),
                    _DistributionBar(
                      title: 'قيد المراجعة',
                      count: pending,
                      percentage: _percentage(pending, total),
                      color: const Color(0xFFE6A23C),
                    ),
                    const SizedBox(height: 17),
                    _DistributionBar(
                      title: 'مرفوض',
                      count: rejected,
                      percentage: _percentage(rejected, total),
                      color: Colors.redAccent,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // البلاغات حسب نوع الجهة
              const _SectionTitle(
                title: 'البلاغات حسب نوع الجهة',
                icon: Icons.category_outlined,
              ),

              const SizedBox(height: 14),

              _ChartCard(
                child: Column(
                  children: [
                    for (int i = 0; i < categories.length; i++) ...[
                      _CategoryRow(
                        title: categories[i]['title'] as String,
                        count: categoryCounts[
                        categories[i]['type'] as String] ??
                            0,
                        percentage: _percentageLabel(
                          categoryCounts[
                          categories[i]['type'] as String] ??
                              0,
                          total,
                        ),
                      ),
                      if (i != categories.length - 1)
                        const Divider(color: statsBorder),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // أداء المراجعة
              const _SectionTitle(
                title: 'أداء المراجعة',
                icon: Icons.speed_outlined,
              ),

              const SizedBox(height: 14),

              _ChartCard(
                child: Column(
                  children: [
                    _PerformanceRow(
                      title: 'البلاغات التي تمت مراجعتها',
                      value: reviewed.toString(),
                      icon: Icons.task_alt,
                    ),
                    const SizedBox(height: 18),
                    _PerformanceRow(
                      title: 'البلاغات التي تنتظر المراجعة',
                      value: pending.toString(),
                      icon: Icons.hourglass_empty,
                    ),
                    const SizedBox(height: 18),
                    _PerformanceRow(
                      title: 'نسبة إنجاز المراجعة',
                      value: reviewPercentageLabel,
                      icon: Icons.trending_up,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // توضيح دور الذكاء الاصطناعي
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4F2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFD1E8E2),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      color: statsTeal,
                      size: 25,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'دور الذكاء الاصطناعي',
                            style: TextStyle(
                              color: statsNavy,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            'تساعد نتائج الفرز الآلي في تنظيم البلاغات وتوجيهها للمراجعة البشرية، بينما تبقى القرارات النهائية من اختصاص المشرفين.',
                            style: TextStyle(
                              color: statsSecondary,
                              fontSize: 12,
                              height: 1.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // زر التصدير
              SizedBox(
                width: double.infinity,
                height: 51,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'سيتم تفعيل تصدير التقارير بعد ربط قاعدة البيانات',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.download_outlined),
                  label: const Text(
                    'تصدير التقرير',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: statsNavy,
                    side: const BorderSide(color: statsNavy),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatsCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statsBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 25),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: statsSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: statsTeal, size: 22),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: statsNavy,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  final Widget child;

  const _ChartCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statsBorder),
      ),
      child: child,
    );
  }
}

class _DistributionBar extends StatelessWidget {
  final String title;
  final int count;
  final double percentage;
  final Color color;

  const _DistributionBar({
    required this.title,
    required this.count,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                color: statsNavy,
                fontSize: 12,
              ),
            ),
            const Spacer(),
            Text(
              '$count بلاغ',
              style: const TextStyle(
                color: statsSecondary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: percentage,
            minHeight: 9,
            backgroundColor: statsBg,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final String title;
  final int count;
  final String percentage;

  const _CategoryRow({
    required this.title,
    required this.count,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: statsNavy,
                fontSize: 12,
              ),
            ),
          ),
          Text(
            count.toString(),
            style: const TextStyle(
              color: statsNavy,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 17),
          SizedBox(
            width: 42,
            child: Text(
              percentage,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: statsTeal,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PerformanceRow extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _PerformanceRow({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: statsTeal, size: 22),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: statsSecondary,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: statsNavy,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
