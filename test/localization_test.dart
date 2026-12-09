import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiqa/app/localization/app_localizations.dart';
import 'package:thiqa/app/localization/locale_cubit.dart';
import 'package:thiqa/features/authentication/domain/validators/auth_validators.dart';
import 'package:thiqa/shared/widgets/app_text_field.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Arabic names pass the shared name validator unchanged', () {
    expect(AuthValidators.name('  فاطمة المهدي  '), 'فاطمة المهدي');
  });

  test('loads the Arabic catalog from its bundled ARB asset', () async {
    final strings = await AppLocalizations.delegate.load(const Locale('ar'));

    expect(strings.locale.languageCode, 'ar');
    expect(strings.text('حسابي'), 'حسابي');
  });

  test('localizes dynamic password validation messages', () async {
    final arabic = await AppLocalizations.delegate.load(const Locale('ar'));
    final english = await AppLocalizations.delegate.load(const Locale('en'));

    expect(
      arabic.text('كلمة المرور يجب ألا تقل عن 8 أحرف'),
      'كلمة المرور يجب ألا تقل عن 8 أحرف',
    );
    expect(
      english.text('كلمة المرور يجب ألا تقل عن 8 أحرف'),
      'Password must be at least 8 characters',
    );
  });

  test('defaults to Arabic and persists a selected English locale', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final localeCubit = LocaleCubit(preferences);
    addTearDown(localeCubit.close);

    expect(localeCubit.state.languageCode, 'ar');

    await localeCubit.setLocale(const Locale('en'));

    final restoredCubit = LocaleCubit(preferences);
    expect(restoredCubit.state.languageCode, 'en');
    await restoredCubit.close();
  });

  testWidgets('localizes copy and applies RTL/LTR with the selected locale',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    Future<void> pumpLocale(Locale locale) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(
            body: SingleChildScrollView(
              child: Builder(
                builder: (context) {
                  final strings = AppLocalizations.of(context);
                  return Column(
                    children: [
                      Text(strings.text('حسابي')),
                      Text(strings.text('أدخل اسمك')),
                      Text(
                        strings.message(
                          'إرسال رابط آمن لإعادة تعيين كلمة المرور إلى {email}؟',
                          {'email': 'user@example.test'},
                        ),
                        key: const ValueKey('reset-confirmation'),
                      ),
                      Text(
                        strings.message(
                          'قوة الدليل: {strength}',
                          {'strength': strings.text('قوي')},
                        ),
                      ),
                      Text(
                        strings.date('03/12/2026'),
                        key: const ValueKey('localized-date'),
                      ),
                      Text(
                        strings.number(1234),
                        key: const ValueKey('localized-number'),
                      ),
                      AppTextField(
                        key: const ValueKey('localized-input'),
                        label: 'وصف الحادثة',
                        controller: controller,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    await pumpLocale(const Locale('ar'));
    final inputField = find.descendant(
      of: find.byKey(const ValueKey('localized-input')),
      matching: find.byType(TextField),
    );
    expect(find.text('حسابي'), findsOneWidget);
    expect(find.text('أدخل اسمك'), findsOneWidget);
    expect(find.text('قوة الدليل: قوي'), findsOneWidget);
    expect(
      find.text(
        'إرسال رابط آمن لإعادة تعيين كلمة المرور إلى user@example.test؟',
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(inputField).textDirection,
      TextDirection.rtl,
    );
    const mixedText = 'تحويل ١٢٣ ر.ي. إلى payment ID THQ-456!';
    await tester.enterText(inputField, mixedText);
    expect(controller.text, mixedText);
    final arabicDate = tester
        .widget<Text>(
          find.byKey(const ValueKey('localized-date')),
        )
        .data;
    final arabicNumber = tester
        .widget<Text>(
          find.byKey(const ValueKey('localized-number')),
        )
        .data;

    await pumpLocale(const Locale('en'));
    expect(find.text('My account'), findsOneWidget);
    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Evidence strength: Strong'), findsOneWidget);
    expect(
      find.text('Send a secure password reset link to user@example.test?'),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(inputField).textDirection,
      TextDirection.ltr,
    );
    expect(controller.text, mixedText);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('localized-date'))).data,
      isNot(arabicDate),
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('localized-number'))).data,
      NumberFormat.decimalPattern('en').format(1234),
    );
    expect(arabicNumber, NumberFormat.decimalPattern('ar').format(1234));
  });
}
