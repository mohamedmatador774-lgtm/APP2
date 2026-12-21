# مذكرة التوثيق النهائية للتقرير – LifeStream (نبض الحياة أسوان)

هذا الملف يجمع المادة التقنية الجاهزة لاستخدامها في التقرير النهائي ومناقشة المشروع.

---

## 1. مخطط الكيانات والعلاقات (ERD)

```mermaid
erDiagram
    USERS {
        string id PK
        string name
        string phone UK
        string passwordHash
        string passwordSalt
        string role
        string bloodType
        string city
        string area
        int age
        double weightKg
        datetime lastDonationDate
        bool isAvailable
        bool isVerified
        string staffApprovalStatus
        string staffTitle
        string staffNotes
        datetime createdAt
    }

    HOSPITALS {
        string id PK
        string name
        string address
        double latitude
        double longitude
        string phone
        string workingHours
        bool has24hBank
        map stock
        string stockStatus
        int stockPercent
        double distanceKm
    }

    BLOOD_REQUESTS {
        string id PK
        string hospitalId FK
        string createdBy FK
        string bloodType
        int unitsRequired
        string urgency
        string contactName
        string contactPhone
        string notes
        string status
        datetime createdAt
        datetime expiresAt
    }

    DONATIONS {
        string id PK
        string requestId FK
        string donorId FK
        string status
        string verificationCode
        string hospitalName
        datetime createdAt
    }

    NOTIFICATIONS {
        string id PK
        string userId FK
        string relatedRequestId FK
        string type
        string title
        string body
        bool isRead
        datetime createdAt
    }

    USERS ||--o{ BLOOD_REQUESTS : "creates (createdBy)"
    HOSPITALS ||--o{ BLOOD_REQUESTS : "hosts (hospitalId)"
    USERS ||--o{ DONATIONS : "responds (donorId)"
    BLOOD_REQUESTS ||--o{ DONATIONS : "receives (requestId)"
    USERS ||--o{ NOTIFICATIONS : "owns (userId)"
    BLOOD_REQUESTS ||--o{ NOTIFICATIONS : "triggers (relatedRequestId)"
```

---

## 2. جدول الـ Collections (Hive Boxes) والحقول

| اسم الـ Box | المفتاح | الحقول الأساسية المخزنة (JSON String) |
|---|---|---|
| `users` | `id` | `id`, `name`, `phone`, `passwordHash`, `passwordSalt`, `role`, `bloodType`, `city`, `area`, `age`, `weightKg`, `lastDonationDate`, `isAvailable`, `isVerified`, `staffApprovalStatus`, `staffTitle`, `staffLicense`, `staffHospital`, `staffNotes`, `distanceKm`, `chronicDiseases`, `createdAt` |
| `hospitals` | `id` | `id`, `name`, `address`, `latitude`, `longitude`, `phone`, `workingHours`, `has24hBank`, `stock` (Map فصيلة -> عدد), `stockStatus`, `stockPercent`, `distanceKm`, `isVerified`, `urgentBloodTypes`, `requiredUnits` |
| `blood_requests` | `id` | `id`, `hospitalId`, `hospitalName`, `bloodType`, `unitsRequired`, `urgency`, `contactName`, `contactPhone`, `notes`, `createdBy`, `status`, `createdAt`, `expiresAt`, `locationAddress`, `department`, `doctorName`, `patientRoom`, `distanceKm` *(ملاحظة: `unitsCollected` يتم حسابها ديناميكياً من `donations`)* |
| `donations` | `id` | `id`, `requestId`, `donorId`, `status`, `verificationCode`, `hospitalName`, `department`, `donationType`, `createdAt` |
| `notifications` | `id` | `id`, `userId`, `type`, `title`, `body`, `isRead`, `relatedRequestId`, `hospitalName`, `distanceText`, `createdAt` |
| `settings` | `key` | `theme_mode` (`light`/`dark`), `onboarding_seen` (`true`/`false`), `current_user_id`, `seeded_v1` |

---

## 3. عمليات الـ Repository لكل شاشة

| الشاشة | الـ Providers المستخدمة | عمليات الـ Repository المنفذة |
|---|---|---|
| **Splash & Welcome (`_11`)** | `AuthProvider`, `NotificationsProvider` | `restoreSession()`, `isOnboardingSeen()`, `setOnboardingSeen()`, `getNotificationsForUser()` |
| **التسجيل والدخول (`_7`)** | `AuthProvider`, `NotificationsProvider` | `login()`, `register()` (فحص تكرار الهاتف + تشفير SHA-256 + حفظ الجلسة), `setOnboardingSeen()` |
| **الرئيسية (`_2`)** | `RequestsProvider`, `AuthProvider`, `DonationsProvider`, `DonorsSearchProvider`, `NotificationsProvider` | `getActiveRequests()`, `getAllDonations()`, `getAllUsers()`, `updateUser()` (تبديل الجاهزية) |
| **البحث عن متبرعين (`_3`)** | `DonorsSearchProvider`, `NotificationsProvider`, `AuthProvider` | `getAvailableDonors(bloodType, city, area)`, `createNotification()` |
| **دليل التوافق (`_4`)** | — (`BloodCompatibilityService`) | بيانات مرجعية طبية ثابتة في ملف خدمة واحد بدون قاعدة بيانات |
| **خريطة الطوارئ (`_1`)** | `HospitalsProvider`, `RequestsProvider`, `NotificationsProvider` | `getAllHospitals()`, `getActiveRequests()` |
| **إنشاء طلب دم عاجل (`_6`)** | `HospitalsProvider`, `RequestsProvider`, `AuthProvider` | `getAllHospitals()`, `createRequest()` بحالة `pending` |
| **الطلبات + تفاصيل الطلب (`_8`)** | `RequestsProvider`, `DonationsProvider`, `AuthProvider` | `getActiveRequests()`, `getRequestById()`, `hasActiveDonationForRequest()`, `createDonation()` |
| **تأكيد التبرع QR (`qr`)** | `DonationsProvider`, `RequestsProvider` | `getDonationById()`, `getRequestById()`, `updateDonation(status: 'cancelled')` |
| **الإشعارات (`_9`)** | `NotificationsProvider`, `AuthProvider`, `RequestsProvider` | `getNotificationsForUser()`, `markAsRead()`, `markAllAsRead()`, `deleteNotification()` |
| **حسابي والملف الطبي (`_5`)** | `AuthProvider`, `DonationsProvider`, `ThemeProvider`, `NotificationsProvider` | `getDonationsByDonor()`, `updateUser()`, `setThemeMode()`, `logout()` |
| **لوحة تحكم الأدمن (`_10`)** | `AdminProvider`, `RequestsProvider`, `AuthProvider` | `getAllRequests()`, `getAllUsers()`, `getAllHospitals()`, `updateRequest()`, `updateUser()`, `createNotifications()` |

---

## 4. جدول المميزات حسب الدور (Features per Role)

| الدور | الميزة / المتطلب الوظيفي | الحالة |
|---|---|---|
| **الزائر (Guest)** | تصفح الرئيسية، البحث (قراءة فقط)، الخريطة، ودليل التوافق | مكتمل |
| **الزائر (Guest)** | تحويل تلقائي إلى تسجيل الدخول عند أي إجراء محمي أو مسار محظور | مكتمل |
| **المتبرع (Donor)** | تسجيل حساب جديد بتحقق كامل + تشفير كلمة المرور + جلسة محفوظة | مكتمل |
| **المتبرع (Donor)** | تصفح الطلبات النشطة وتصفيتها حسب الفصيلة والمنطقة | مكتمل |
| **المتبرع (Donor)** | الاستجابة لنداء استغاثة ومنع التكرار + توليد تصريح QR + إلغاء الاستجابة | مكتمل |
| **المتبرع (Donor)** | إدارة الجاهزية للطوارئ، تعديل الملف الطبي، سجل التبرعات، والوضع الليلي | مكتمل |
| **المتبرع (Donor)** | استعراض الإشعارات، تحديدها كمقروءة، أو حذفها بشكل دائم | مكتمل |
| **طالب الدم (Requester)** | البحث عن متبرعين متاحين وإرسال طلب تبرع مباشر (بإخفاء الهوية) | مكتمل |
| **طالب الدم (Requester)** | إنشاء طلب دم عاجل وربطه بالمستشفى وحفظه بانتظار اعتماد الإدارة | مكتمل |
| **الأدمن (Admin)** | حماية المسار `/admin` ومنع غير المسؤولين من الوصول إليه | مكتمل |
| **الأدمن (Admin)** | عرض مؤشرات حية، اعتماد/رفض الطلبات المعلقة مع إشعار المتبرعين المطابقين | مكتمل |
| **الأدمن (Admin)** | توثيق/رفض الكوادر الطبية، متابعة مخزون بنوك الدم، وبث تنبيه طوارئ عام | مكتمل |

---

## 5. سيناريوهات الاختبار (Test Scenarios)

| # | السيناريو | الخطوات | النتيجة المتوقعة | الحالة |
|---|---|---|---|---|
| 1 | التشغيل الأول والترحيب | فتح التطبيق أول مرة -> الضغط على تخطي -> إغلاق وإعادة فتح | تظهر `Welcome` أول مرة فقط، وفي المرة الثانية يفتح تسجيل الدخول مباشرة | تم التحقق برمجياً |
| 2 | التسجيل ومنع التكرار | تسجيل برقم جديد + كلمة مرور ثم محاولة التسجيل بنفس الرقم | يُنشأ المستخدم مشفراً ويُرفض التكرار برسالة عربية واضحة | تم التحقق برمجياً |
| 3 | حفظ الجلسة والخروج | الدخول بالحساب التجريبي `01012345678` -> إعادة تشغيل -> ثم تسجيل الخروج | يظل مسجلاً بعد إعادة التشغيل، والخروج يمسح الجلسة | تم التحقق برمجياً |
| 4 | إنشاء طلب واعتماد الأدمن | إنشاء طلب من حساب متبرع -> الدخول كأدمن -> اعتماده | يظهر في قائمة الانتظار عند الأدمن، وبعد الاعتماد يظهر في الرئيسية ويصل إشعار | تم التحقق برمجياً |
| 5 | الاستجابة والـ QR والإلغاء | فتح تفاصيل طلب -> "أنا جاهز للتبرع" -> نسخ كود QR -> إلغاء الاستجابة | يزيد عداد الأكياس في الطلب، ويظهر كود فريد، والإلغاء يعيد العداد | تم التحقق برمجياً |
| 6 | الإشعارات والملف الشخصي | تعديل البيانات + تبديل الوضع الليلي + حذف إشعار -> إعادة تشغيل | تبقى كافة التعديلات والإشعارات المحذوفة محفوظة في Hive | تم التحقق برمجياً |
| 7 | حماية مسار الأدمن | محاولة دخول `/admin` كزائر أو متبرع | يُحوَّل الزائر لتسجيل الدخول والمتبرع للرئيسية | تم التحقق برمجياً |

---

## 6. التحديات وكيف تم حلها
1. **إزالة الاعتماد على MockDataService بدون كسر الواجهات:** تم فصل الطبقة التحتية في `Repositories` خلف واجهات مجردة (`abstract classes`) وربط كل شاشة تدريجياً بالـ `Providers` مع الإبقاء على التصميم الأصلي.
2. **حفظ السجلات المعقدة في Hive بدون مشاكل TypeAdapter:** تم تخزين كل سجل كـ `JSON String` عبر `jsonEncode`/`jsonDecode` مما ألغى الحاجة لتوليد كود `build_runner` ومنع أخطاء توافق الـ Types.
3. **حساب نسبة التقدم بدقة في الطلبات:** بدلاً من تخزين رقم ثابت لـ `unitsCollected` قد يتعارض مع الواقع، يتم حسابها لحظياً داخل `HiveBloodRequestRepository` من تبرعات `donations` غير الملغاة.
4. **أمان كلمات المرور والخصوصية:** تم تطبيق `SHA-256` مع Salt عشوائي لكل مستخدم عبر `PasswordHasher`، وإظهار الاسم المختصر فقط (`abbreviatedName`) في شاشة البحث.
5. **توحيد الثيم ودعم Dark Mode:** إزالة الألوان الثابتة من الشاشات المنفردة (مثل لوحة الأدمن وشاشة البحث) وتوحيدها تحت `AppTheme` و `AppColors`.

---

## 7. الحدود الحالية والتطوير المستقبلي
- **الحدود الحالية:** التخزين محلي على الجهاز عبر `Hive`، مما يعني عدم وجود مزامنة لحظية بين أجهزة مختلفة في الوقت الفعلي (كل جهاز يحتفظ بقاعدته الخاصة).
- **التطوير المستقبلي:**
  - استبدال تطبيقات `Hive*Repository` بتطبيقات `FirebaseFirestore` / REST API دون أي تعديل في كود الشاشات أو الـ `Providers` بفضل طبقة الـ Repository المجردة.
  - تفعيل إشعارات الدفع الفورية (`FCM`) وربط خرائط الملاحة الخارجية (`url_launcher`) عند توفر اتصال دائم.
