
import 'package:flutter/material.dart';

import 'admin_reports_screen.dart';
import 'admin_users_screen.dart';
import 'admin_statistics_screen.dart';
import '../data/reports_data.dart';

const dashboardNavy = Color(0xFF173B57);
const dashboardTeal = Color(0xFF238B78);
const dashboardBg = Color(0xFFF5F7F8);
const dashboardBorder = Color(0xFFDFE3EA);
const dashboardSecondary = Color(0xFF718096);

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {

  // فتح الصفحات وتحديث لوحة التحكم عند العودة
  Future<void> _openScreen(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

    if (!mounted) return;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: dashboardBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'لوحة تحكم المشرف',
            style: TextStyle(
              color: dashboardNavy,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('لا توجد إشعارات جديدة'),
                  ),
                );
              },
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: dashboardNavy,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: dashboardNavy,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'مرحباً بك في منصة ثقة',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'تابع البلاغات وراجع الحالات الجديدة',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'ملخص البلاغات',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: dashboardNavy,
                ),
              ),

              const SizedBox(height: 14),

              // الإحصائيات من مصدر البيانات المشترك
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  _StatCard(
                    title: 'إجمالي البلاغات',
                    value: ReportsData.total.toString(),
                    icon: Icons.assignment_outlined,
                    color: dashboardNavy,
                  ),
                  _StatCard(
                    title: 'قيد المراجعة',
                    value: ReportsData.pending.toString(),
                    icon: Icons.pending_actions_rounded,
                    color: const Color(0xFFE6A23C),
                  ),
                  _StatCard(
                    title: 'بلاغات معتمدة',
                    value: ReportsData.approved.toString(),
                    icon: Icons.verified_outlined,
                    color: dashboardTeal,
                  ),
                  _StatCard(
                    title: 'بلاغات مرفوضة',
                    value: ReportsData.rejected.toString(),
                    icon: Icons.cancel_outlined,
                    color: const Color(0xFFD9534F),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                'إدارة النظام',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: dashboardNavy,
                ),
              ),

              const SizedBox(height: 14),

              _MenuCard(
                icon: Icons.assignment_rounded,
                title: 'إدارة البلاغات',
                subtitle: 'عرض البلاغات والبحث والتصفية',
                onTap: () {
                  _openScreen(const AdminReportsScreen());
                },
              ),

              const SizedBox(height: 12),

              _MenuCard(
                icon: Icons.rate_review_outlined,
                title: 'مراجعة البلاغات',
                subtitle: 'فحص التفاصيل والأدلة ومخرجات الذكاء الاصطناعي',
                onTap: () {
                  _openScreen(const AdminReportsScreen());
                },
              ),

              const SizedBox(height: 12),

              _MenuCard(
                icon: Icons.people_outline_rounded,
                title: 'إدارة المشرفين',
                subtitle: 'إدارة حسابات وصلاحيات فريق الإشراف',
                onTap: () {
                  _openScreen(const AdminUsersScreen());
                },
              ),

              const SizedBox(height: 12),

              _MenuCard(
                icon: Icons.bar_chart_rounded,
                title: 'التقارير والإحصائيات',
                subtitle: 'متابعة أداء البلاغات ونتائج المراجعة',
                onTap: () {
                  _openScreen(const AdminStatisticsScreen());
                },
              ),

              const SizedBox(height: 28),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4F2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFD1E8E2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: dashboardTeal,
                      size: 25,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'مساعد فرز البلاغات',
                            style: TextStyle(
                              color: dashboardNavy,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'تظهر للمشرف مخرجات الذكاء الاصطناعي كأداة مساعدة في ترتيب البلاغات وتحليلها، ويبقى قرار الاعتماد أو الرفض بيد المشرف.',
                            style: TextStyle(
                              color: dashboardSecondary,
                              fontSize: 12,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('تسجيل الخروج'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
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
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: dashboardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 27),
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
              color: dashboardSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: dashboardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4F2),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: dashboardTeal,
                size: 24,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: dashboardNavy,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: dashboardSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 16,
              color: dashboardSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
