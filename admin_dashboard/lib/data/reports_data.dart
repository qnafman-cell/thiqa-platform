
class ReportsData {
  // المصدر المشترك لجميع البلاغات
  static final List<Map<String, dynamic>> reports = [
    {
      'id': 'TH-1028',
      'name': 'متجر النور الإلكتروني',
      'identifier': '777123456',
      'type': 'متجر إلكتروني',
      'date': '29 نوفمبر 2026',
      'status': 'قيد المراجعة',
    },
    {
      'id': 'TH-1027',
      'name': 'محفظة إلكترونية',
      'identifier': '967771234567',
      'type': 'محفظة إلكترونية',
      'date': '28 نوفمبر 2026',
      'status': 'قيد المراجعة',
    },
    {
      'id': 'TH-1026',
      'name': 'شركة الأمان للتجارة',
      'identifier': 'www.example.com',
      'type': 'شركة',
      'date': '27 نوفمبر 2026',
      'status': 'معتمد',
    },
    {
      'id': 'TH-1025',
      'name': 'رقم هاتف مشبوه',
      'identifier': '777987654',
      'type': 'رقم هاتف',
      'date': '26 نوفمبر 2026',
      'status': 'مرفوض',
    },
    {
      'id': 'TH-1024',
      'name': 'متجر التقنية',
      'identifier': 'tech-store',
      'type': 'متجر إلكتروني',
      'date': '25 نوفمبر 2026',
      'status': 'قيد المراجعة',
    },
  ];

  // إجمالي البلاغات
  static int get total => reports.length;

  // البلاغات قيد المراجعة
  static int get pending =>
      reports.where((report) => report['status'] == 'قيد المراجعة').length;

  // البلاغات المعتمدة
  static int get approved =>
      reports.where((report) => report['status'] == 'معتمد').length;

  // البلاغات المرفوضة
  static int get rejected =>
      reports.where((report) => report['status'] == 'مرفوض').length;
}
