
import 'package:flutter/material.dart';

const reviewNavy = Color(0xFF173B57);
const reviewTeal = Color(0xFF238B78);
const reviewBg = Color(0xFFF5F7F8);
const reviewBorder = Color(0xFFDFE3EA);
const reviewSecondary = Color(0xFF718096);

class AdminReportReviewScreen extends StatefulWidget {
  final Map<String, dynamic> report;

  const AdminReportReviewScreen({
    super.key,
    required this.report,
  });

  @override
  State<AdminReportReviewScreen> createState() =>
      _AdminReportReviewScreenState();
}

class _AdminReportReviewScreenState
    extends State<AdminReportReviewScreen> {
  final TextEditingController _notesController =
  TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  // نافذة تأكيد قرار المشرف
  void _showDecisionDialog(String decision) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'تأكيد $decision البلاغ',
            style: const TextStyle(
              color: reviewNavy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'هل أنت متأكد من $decision هذا البلاغ؟ هذا الإجراء تجريبي حالياً ولن يتم حفظه في قاعدة البيانات.',
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: reviewSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'إلغاء',
                style: TextStyle(color: reviewSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                Navigator.pop(
                  context,
                  decision == 'اعتماد' ? 'معتمد' : 'مرفوض',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: decision == 'رفض'
                    ? Colors.redAccent
                    : reviewTeal,
                foregroundColor: Colors.white,
              ),
              child: const Text('تأكيد'),
            ),
          ],
        );
      },
    );
  }

  // معاينة الأدلة المرفقة
  void _showEvidencePreview(String title) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 650,
              maxHeight: 550,
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: reviewNavy,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            Navigator.pop(dialogContext),
                        icon: const Icon(
                          Icons.close,
                          color: reviewSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: InteractiveViewer(
                      minScale: 0.8,
                      maxScale: 4,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: reviewBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: reviewBorder,
                          ),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: 85,
                              color: reviewTeal,
                            ),
                            SizedBox(height: 15),
                            Text(
                              'معاينة الدليل',
                              style: TextStyle(
                                color: reviewNavy,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Text(
                                'سيظهر ملف الدليل الحقيقي هنا بعد ربطه',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: reviewSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'يمكن التكبير والتصغير داخل مساحة المعاينة',
                    style: TextStyle(
                      color: reviewSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // بيانات البلاغ المختار
    final report = widget.report;

    final reportId = report['id']?.toString() ?? 'غير محدد';
    final reportName =
        report['name']?.toString() ?? 'جهة غير محددة';
    final reportIdentifier =
        report['identifier']?.toString() ?? 'غير محدد';
    final reportType =
        report['type']?.toString() ?? 'غير محدد';
    final reportStatus =
        report['status']?.toString() ?? 'قيد المراجعة';

    final statusColor = reportStatus == 'معتمد'
        ? reviewTeal
        : reportStatus == 'مرفوض'
        ? Colors.redAccent
        : const Color(0xFFE6A23C);

    final statusIcon = reportStatus == 'معتمد'
        ? Icons.check_circle_outline
        : reportStatus == 'مرفوض'
        ? Icons.cancel_outlined
        : Icons.pending_outlined;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: reviewBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(
            color: reviewNavy,
          ),
          title: const Text(
            'مراجعة البلاغ',
            style: TextStyle(
              color: reviewNavy,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رأس البلاغ
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: reviewBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'رقم البلاغ',
                          style: TextStyle(
                            color: reviewSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          reportId,
                          style: const TextStyle(
                            color: reviewTeal,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      reportName,
                      style: const TextStyle(
                        color: reviewNavy,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          color: reviewSecondary,
                          size: 16,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            reportType,
                            style: const TextStyle(
                              color: reviewSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Icon(
                          statusIcon,
                          color: statusColor,
                          size: 16,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          reportStatus,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // بيانات الجهة
              _SectionCard(
                title: 'بيانات الجهة المبلّغ عنها',
                icon: Icons.business_outlined,
                children: [
                  _InfoRow(
                    label: 'اسم الجهة',
                    value: reportName,
                  ),
                  _InfoRow(
                    label: 'رقم الهاتف / المعرّف',
                    value: reportIdentifier,
                  ),
                  _InfoRow(
                    label: 'نوع الجهة',
                    value: reportType,
                  ),
                  const _InfoRow(
                    label: 'نوع التعامل',
                    value: 'شراء منتج إلكتروني',
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // تفاصيل الواقعة
              _SectionCard(
                title: 'تفاصيل الواقعة',
                icon: Icons.description_outlined,
                children: const [
                  Text(
                    'أفاد المبلّغ بأنه قام بتحويل مبلغ مالي إلى الجهة مقابل الحصول على منتج أو خدمة، وبعد التحويل لم يتم تنفيذ الاتفاق ولم يتم الرد على محاولات التواصل.',
                    style: TextStyle(
                      color: reviewSecondary,
                      fontSize: 13,
                      height: 1.8,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // الأدلة المرفقة
              _SectionCard(
                title: 'الأدلة المرفقة',
                icon: Icons.attach_file_rounded,
                children: [
                  _EvidenceItem(
                    title: 'صورة إيصال التحويل',
                    subtitle: 'صورة مرفقة بالبلاغ',
                    icon: Icons.image_outlined,
                    onTap: () {
                      _showEvidencePreview(
                        'صورة إيصال التحويل',
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  _EvidenceItem(
                    title: 'محادثة مع الجهة',
                    subtitle: 'صورة مرفقة بالبلاغ',
                    icon: Icons.chat_outlined,
                    onTap: () {
                      _showEvidencePreview(
                        'محادثة مع الجهة',
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // تحليل الذكاء الاصطناعي
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4F2),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: const Color(0xFFD1E8E2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          color: reviewTeal,
                          size: 23,
                        ),
                        SizedBox(width: 9),
                        Text(
                          'تحليل الذكاء الاصطناعي',
                          style: TextStyle(
                            color: reviewNavy,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 15),
                    Text(
                      'نتيجة الفرز الأولي',
                      style: TextStyle(
                        color: reviewSecondary,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'يحتاج إلى مراجعة بشرية',
                      style: TextStyle(
                        color: Color(0xFFE6A23C),
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 13),
                    Text(
                      'ملخص التحليل',
                      style: TextStyle(
                        color: reviewNavy,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'يتضمن البلاغ ادعاءً بعدم تنفيذ الاتفاق بعد تحويل المبلغ، مع وجود أدلة مصورة. يُنصح بمراجعة الإيصالات والمحادثات والتحقق من تفاصيل الواقعة.',
                      style: TextStyle(
                        color: reviewSecondary,
                        fontSize: 12,
                        height: 1.8,
                      ),
                    ),
                    SizedBox(height: 12),
                    Divider(color: Color(0xFFD1E8E2)),
                    SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: reviewTeal,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'هذه المخرجات مساعدة للمشرف فقط، ولا تمثل حكماً نهائياً على الجهة.',
                            style: TextStyle(
                              color: reviewNavy,
                              fontSize: 11,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 17),

              // ملاحظات المشرف
              _SectionCard(
                title: 'ملاحظات المشرف',
                icon: Icons.edit_note_rounded,
                children: [
                  TextField(
                    controller: _notesController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'اكتب ملاحظاتك حول البلاغ...',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: reviewSecondary,
                      ),
                      filled: true,
                      fillColor: reviewBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: reviewBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: reviewBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: reviewTeal,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              const Text(
                'قرار المراجعة',
                style: TextStyle(
                  color: reviewNavy,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _showDecisionDialog('اعتماد'),
                  icon: const Icon(
                    Icons.check_circle_outline,
                  ),
                  label: const Text(
                    'اعتماد البلاغ',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: reviewTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _showDecisionDialog('رفض'),
                  icon: const Icon(
                    Icons.cancel_outlined,
                  ),
                  label: const Text(
                    'رفض البلاغ',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(
                      color: Colors.redAccent,
                    ),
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

// بطاقة الأقسام
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: reviewBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: reviewTeal, size: 21),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  color: reviewNavy,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ...children,
        ],
      ),
    );
  }
}

// صف بيانات
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(
                color: reviewSecondary,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: reviewNavy,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// عنصر الدليل
class _EvidenceItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _EvidenceItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: reviewBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: reviewBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: reviewTeal, size: 25),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: reviewNavy,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: reviewSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.visibility_outlined,
              color: reviewSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
