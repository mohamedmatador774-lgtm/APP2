# LifeStream – نبض الحياة (أسوان)

تطبيق أندرويد باللغة العربية بالكامل (RTL-First) لدعم منظومة التبرع بالدم والطوارئ في محافظة أسوان، يربط بين المتبرعين، طالبي الدم (المرضى والأهالي)، وإدارة بنوك الدم والمستشفيات.

## المزايا الرئيسية
- **الترحيب والتوجيه لأول مرة:** شاشة تعريفية ثلاثية المراحل تظهر عند التشغيل الأول فقط، مع خيار التصفح كزائر للطوارئ.
- **حسابات حقيقية وموثقة:** تسجيل حساب متبرع جديد مع التحقق الكامل من الشروط الطبية (الاسم الرباعي، رقم الهاتف المصري، العمر 18–60، الوزن 50+ كجم)، وتسجيل دخول مشفر بكلمة مرور (`SHA-256` + `salt` عشوائي لكل مستخدم)، واستمرار الجلسة بعد إغلاق التطبيق.
- **الرئيسية والبحث الذكي:** عرض الاستغاثات النشطة فقط، فلاتر الفصائل والمراكز، إحصائيات حية محسوبة من البيانات، وبحث متقدم عن المتبرعين المتاحين مع إخفاء الهوية (الاسم المختصر فقط) وإرسال إشعار مباشر لطلب التبرع.
- **خريطة الطوارئ التفاعلية:** خريطة متجهة تعمل بدون إنترنت (`AswanMapPainter`) تعرض مستشفيات أسوان وفصائل الدم النشطة مع التكبير/التصغير وفلتر بنك دم 24 ساعة.
- **إدارة الطلبات وتأكيد QR:** إنشاء طلب استغاثة (`pending`)، مراجعة التفاصيل بعداد تنازلي حي وشريط تقدم محسوب من التبرعات المؤكدة، وإصدار بطاقة متبرع رقمية برمز `QR` وكود تحقق مع إمكانية الإلغاء وتحديث التقدم تلقائياً.
- **الإشعارات والملف الطبي:** إشعارات مخصصة لكل مستخدم مع تصفية، تحديد كمقروء، وحذف؛ وتعديل البيانات الشخصية، وتبديل الجاهزية، والوضع الليلي (`Dark Mode`) المحفوظ محلياً.
- **لوحة تحكم الإدارة:** مخصصة لحساب `admin` فقط لاعتماد/رفض الطلبات المعلقة، توثيق الكوادر الطبية، متابعة مخزون بنوك الدم، وبث تنبيهات الطوارئ العامة.

## التقنيات والمكتبات المستخدمة
- **Flutter & Dart** (دعم العربية `flutter_localizations` + واجهات Light/Dark).
- **Provider (`provider`)**: إدارة الحالة الموحدة (`loading | data | empty | error`).
- **GoRouter (`go_router`)**: التنقل عبر `StatefulShellRoute` وحماية المسارات (Guest vs Logged-in vs Admin).
- **Hive (`hive_flutter`)**: قاعدة بيانات محلية سريعة ومستمرة بدون إنترنت عبر 6 صناديق (`users`, `hospitals`, `blood_requests`, `donations`, `notifications`, `settings`).
- **Crypto (`crypto`)**: تشفير كلمات المرور باستخدام `SHA-256` مع Salt عشوائي.
- **QR Flutter (`qr_flutter`)**: توليد رموز `QR` لتصاريح التبرع.
- **Google Fonts (`google_fonts`)**: خط **Cairo** العربي.
- **AudioPlayers (`audioplayers`)**: تنبيهات صوتية داخل شاشة الإشعارات.

## حسابات التجربة الافتراضية (Demo Accounts)
> **تنبيه:** هذه البيانات وهمية للتجربة والعرض فقط ويتم زرعها تلقائياً عند أول تشغيل للتطبيق:

| الدور | الاسم | رقم الهاتف | كلمة المرور | ملاحظات |
|---|---|---|---|---|
| **متبرع** | أحمد مصطفى التوني | `01012345678` | `12345678` | فصيلة `O-`، لديه 2 تبرع سابق و4 إشعارات |
| **أدمن (الإدارة)** | د. طارق محمود إدارة | `01000000000` | `admin1234` | يفتح لوحة تحكم الإدارة `/admin` |
| **كادر بانتظار التوثيق** | د. هاني عبد الرحيم | `01055566677` | `12345678` | يظهر للأدمن في قائمة اعتماد الكوادر |

## طريقة التشغيل والبناء
1. تثبيت الاعتماديات:
   ```bash
   flutter pub get
   ```
2. فحص الكود:
   ```bash
   flutter analyze
   ```
3. تشغيل التطبيق على المحاكي أو الهاتف:
   ```bash
   flutter run
   ```
4. بناء نسخة Release APK للتسليم:
   ```bash
   flutter build apk --release
   ```
   سيتم إنتاج الملف في:
   `build/app/outputs/flutter-apk/app-release.apk`

## هيكل المشروع
```text
lib/
├── core/
│   ├── constants.dart
│   ├── router.dart
│   ├── theme.dart
│   ├── theme_provider.dart
│   ├── security/password_hasher.dart
│   └── state/view_state.dart
├── data/
│   ├── local/ (hive_service.dart, seed_data.dart, app_dependencies.dart)
│   └── repositories/ (interfaces + Hive/Local implementations)
├── models/ (user, hospital, blood_request, donation, notification)
├── providers/ (auth, hospitals, requests, donations, notifications, donors_search, admin)
├── services/ (blood_compatibility_service.dart)
├── widgets/ (shared UI & loading/empty/error state views)
├── features/
│   ├── admin/
│   ├── auth/
│   ├── compatibility/
│   ├── home/
│   ├── map/
│   ├── notifications/
│   ├── profile/
│   ├── requests/
│   └── search/
└── main.dart
```

## لقطات الشاشة (Screenshots)
- `[placeholder: Welcome & Onboarding (_11)]`
- `[placeholder: Register & Login (_7)]`
- `[placeholder: Home (_2)]`
- `[placeholder: Search Donors (_3)]`
- `[placeholder: Emergency Map (_1)]`
- `[placeholder: Create Blood Request (_6)]`
- `[placeholder: Request Details (_8)]`
- `[placeholder: Donation QR Pass (qr)]`
- `[placeholder: Notifications (_9)]`
- `[placeholder: Profile & Medical File (_5)]`
- `[placeholder: Compatibility Guide (_4)]`
- `[placeholder: Admin Dashboard (_10)]`
