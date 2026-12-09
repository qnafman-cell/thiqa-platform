# ثِقة (Thiqa) — Flutter

مشروع Flutter بمعمارية Clean Architecture + Feature-Based + BLoC (flutter_bloc + equatable + go_router).

## التشغيل
```bash
flutter pub get
flutter analyze
flutter test
flutter run -d android
```

## إعداد Firebase (مرة واحدة)
المشروع مربوط بإعداد Android في Firebase للمشروع `thiqa-3bcd6` ومعرّف التطبيق `com.organization.thiqa`.

1. في **Authentication > Sign-in method** فعّل **Email/Password** و**Google**، وأضف بصمات SHA-1 لتطبيق Android.
2. فعّل **Cloud Firestore API** وأنشئ قاعدة البيانات الافتراضية في الموقع `me-central1` (الدوحة). موقع قاعدة البيانات لا يمكن تغييره بعد إنشائها.
3. من جذر المشروع شغّل `firebase deploy --only firestore --project thiqa-3bcd6` لنشر القواعد والفهارس من `firestore.rules` و`firestore.indexes.json`.
4. أنشئ حساباً عادياً، ثم امنحه دور المشرف بتغيير `role` إلى `admin` في مستنده داخل مجموعة `users` من Firebase Console.

مرفقات البلاغات غير مفعّلة حالياً؛ Firebase Storage يتطلب خطة Blaze وقد يترتب عليها رسوم. لا تفعّلها إلا بعد الموافقة على الفوترة وإعداد Storage وقواعده.

## البنية
- `lib/app` — التطبيق، الراوتر (go_router)، الثيم، الـ Shell، وجذر التركيب `di/app_dependencies.dart`
- `lib/core` — UseCase الأساسي، الأخطاء، أدوات عامة
- `lib/shared/widgets` — الودجتات المشتركة
- `lib/features/<feature>` — `presentation` (screens/widgets/bloc) و`domain` و`data`

## الخدمات والبيانات
- المصادقة وملفات المستخدمين، والبلاغات ولوحة المراجعة تستخدم Firebase Auth وCloud Firestore.
- التحقق من الجهات والإشعارات ما زالا يستخدمان بيانات محلية تجريبية؛ يلزم تحديد مصدر بيانات موثوق وربط الإشعارات قبل اعتبارهما جاهزين للإنتاج.
- مرفقات البلاغات تنتظر تفعيل Cloud Storage.
