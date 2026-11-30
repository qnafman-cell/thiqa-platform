
import 'package:flutter/material.dart';

const usersNavy = Color(0xFF173B57);
const usersTeal = Color(0xFF238B78);
const usersBg = Color(0xFFF5F7F8);
const usersBorder = Color(0xFFDFE3EA);
const usersSecondary = Color(0xFF718096);

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'الكل';

  final List<Map<String, dynamic>> admins = [
    {
      'name': 'أحمد محمد',
      'email': 'ahmed@example.com',
      'role': 'مدير النظام',
      'active': true,
    },
    {
      'name': 'سارة عبدالله',
      'email': 'sara@example.com',
      'role': 'مشرف مراجعة',
      'active': true,
    },
    {
      'name': 'خالد علي',
      'email': 'khaled@example.com',
      'role': 'مشرف مراجعة',
      'active': true,
    },
    {
      'name': 'محمد حسن',
      'email': 'mohammed@example.com',
      'role': 'مشرف قراءة',
      'active': false,
    },
  ];

  final List<String> filters = [
    'الكل',
    'مدير النظام',
    'مشرف مراجعة',
    'مشرف قراءة',
  ];

  List<Map<String, dynamic>> get filteredAdmins {
    return admins.where((admin) {
      final matchesFilter =
          selectedFilter == 'الكل' || admin['role'] == selectedFilter;

      final query = searchController.text.trim().toLowerCase();

      final matchesSearch =
          admin['name'].toString().toLowerCase().contains(query) ||
              admin['email'].toString().toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void showMessage(String message, {Color? color}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
        ),
      );
  }

  Future<void> showAddAdminDialog() async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();

    String role = 'مشرف مراجعة';

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                title: const Text(
                  'إضافة مشرف جديد',
                  style: TextStyle(
                    color: usersNavy,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'اسم المشرف',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'البريد الإلكتروني',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                        value: role,
                        decoration: const InputDecoration(
                          labelText: 'الدور الوظيفي',
                          prefixIcon: Icon(
                            Icons.admin_panel_settings_outlined,
                          ),
                        ),
                        items: filters
                            .where((item) => item != 'الكل')
                            .map((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              role = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(color: usersSecondary),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final name = nameController.text.trim();
                      final email = emailController.text.trim();

                      final emailPattern = RegExp(
                        r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$',
                      );

                      if (name.isEmpty || email.isEmpty) {
                        showMessage('يرجى إدخال جميع البيانات');
                        return;
                      }

                      if (!emailPattern.hasMatch(email)) {
                        showMessage('يرجى إدخال بريد إلكتروني صحيح');
                        return;
                      }

                      final emailExists = admins.any(
                            (admin) =>
                        admin['email'].toString().toLowerCase() ==
                            email.toLowerCase(),
                      );

                      if (emailExists) {
                        showMessage('هذا البريد الإلكتروني مسجل مسبقاً');
                        return;
                      }

                      setState(() {
                        admins.add({
                          'name': name,
                          'email': email,
                          'role': role,
                          'active': true,
                        });
                      });

                      Navigator.pop(dialogContext);

                      showMessage(
                        'تمت إضافة المشرف تجريبياً',
                        color: usersTeal,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: usersNavy,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('إضافة'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      emailController.dispose();
    }
  }

  void showPermissions(String role) {
    List<String> permissions;

    switch (role) {
      case 'مدير النظام':
        permissions = [
          'عرض جميع البلاغات',
          'مراجعة البلاغات واعتمادها ورفضها',
          'إدارة حسابات المشرفين',
          'إدارة الصلاحيات',
          'عرض التقارير والإحصائيات',
        ];
        break;

      case 'مشرف مراجعة':
        permissions = [
          'عرض البلاغات',
          'مراجعة تفاصيل البلاغات',
          'الاطلاع على الأدلة',
          'إضافة ملاحظات',
          'اعتماد البلاغات أو رفضها',
        ];
        break;

      default:
        permissions = [
          'عرض قائمة البلاغات',
          'الاطلاع على تفاصيل البلاغات',
          'عرض التقارير المتاحة',
        ];
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'صلاحيات $role',
            style: const TextStyle(
              color: usersNavy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: permissions.map((permission) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: usersTeal,
                      size: 19,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        permission,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  void toggleAdminStatus(int index) {
    if (index < 0 || index >= admins.length) return;

    final admin = admins[index];
    final isActive = admin['active'] == true;
    final isSystemManager = admin['role'] == 'مدير النظام';

    // منع إيقاف آخر مدير نظام نشط.
    if (isActive && isSystemManager) {
      final activeManagers = admins.where((item) {
        return item['role'] == 'مدير النظام' &&
            item['active'] == true;
      }).length;

      if (activeManagers <= 1) {
        showMessage(
          'لا يمكن إيقاف آخر مدير نظام نشط',
          color: Colors.redAccent,
        );
        return;
      }
    }

    setState(() {
      admin['active'] = !isActive;
    });

    showMessage(
      isActive
          ? 'تم إيقاف الحساب تجريبياً'
          : 'تم تفعيل الحساب تجريبياً',
      color: usersTeal,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: usersBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: usersNavy),
          title: const Text(
            'إدارة المشرفين',
            style: TextStyle(
              color: usersNavy,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: showAddAdminDialog,
          backgroundColor: usersNavy,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('إضافة مشرف'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'فريق الإشراف',
                    style: TextStyle(
                      color: usersNavy,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'إدارة حسابات المشرفين وأدوارهم داخل المنصة',
                    style: TextStyle(
                      color: usersSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 17),

                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          title: 'إجمالي المشرفين',
                          value: '${admins.length}',
                          icon: Icons.people_outline,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryCard(
                          title: 'الحسابات النشطة',
                          value:
                          '${admins.where((a) => a['active'] == true).length}',
                          icon: Icons.verified_user_outlined,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 17),

                  TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم المشرف أو البريد الإلكتروني',
                      hintStyle: const TextStyle(fontSize: 12),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: usersSecondary,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: const BorderSide(color: usersBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: const BorderSide(color: usersBorder),
                      ),
                    ),
                  ),

                  const SizedBox(height: 13),

                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filters.length,
                      separatorBuilder: (_, _) =>
                      const SizedBox(width: 7),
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
                          selectedColor: usersNavy,
                          backgroundColor: Colors.white,
                          showCheckmark: false,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : usersNavy,
                            fontSize: 11,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: filteredAdmins.isEmpty
                  ? const Center(
                child: Text(
                  'لا توجد حسابات مطابقة',
                  style: TextStyle(color: usersSecondary),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
                itemCount: filteredAdmins.length,
                itemBuilder: (context, index) {
                  final admin = filteredAdmins[index];
                  final originalIndex = admins.indexOf(admin);

                  return _AdminCard(
                    admin: admin,
                    onPermissions: () {
                      showPermissions(admin['role']);
                    },
                    onToggle: () {
                      toggleAdminStatus(originalIndex);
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

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: usersBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: usersTeal, size: 23),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: usersNavy,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: usersSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  final Map<String, dynamic> admin;
  final VoidCallback onPermissions;
  final VoidCallback onToggle;

  const _AdminCard({
    required this.admin,
    required this.onPermissions,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final bool active = admin['active'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: usersBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFEAF4F2),
                child: const Icon(
                  Icons.person_outline,
                  color: usersTeal,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      admin['name'],
                      style: const TextStyle(
                        color: usersNavy,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      admin['email'],
                      style: const TextStyle(
                        color: usersSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFEAF4F2)
                      : const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  active ? 'نشط' : 'متوقف',
                  style: TextStyle(
                    color: active ? usersTeal : Colors.redAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(
                Icons.admin_panel_settings_outlined,
                color: usersSecondary,
                size: 17,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  admin['role'],
                  style: const TextStyle(
                    color: usersNavy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: onPermissions,
                child: const Text(
                  'الصلاحيات',
                  style: TextStyle(
                    color: usersTeal,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: onToggle,
                child: Text(
                  active ? 'إيقاف' : 'تفعيل',
                  style: TextStyle(
                    color: active ? Colors.redAccent : usersTeal,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
