# سكن - Flutter Web App

منصة زواج شرعية مبنية بـ Flutter + Firebase

## هيكل المشروع

```
lib/
├── main.dart                          # نقطة الدخول + Firebase init
├── firebase_options.dart              # إعدادات Firebase (يجب تعديلها)
├── core/
│   ├── app_config.dart               # إعدادات التطبيق والثوابت
│   ├── theme/
│   │   ├── app_colors.dart           # ألوان التطبيق (تيل + وردي)
│   │   └── app_theme.dart            # ThemeData الكامل بخط Cairo
│   ├── navigation/
│   │   └── app_router.dart           # GoRouter مع RBAC
│   └── shared/widgets/
│       ├── default_button.dart       # زر موحد (عادي / مخطط / تحميل)
│       ├── default_field.dart        # حقل إدخال + Dropdown موحد
│       ├── app_card.dart             # بطاقة بزوايا 24px
│       ├── shimmer_card.dart         # هيكل تحميل Shimmer
│       └── status_badge.dart         # شارة الحالة (انتظار/مراجعة/توافق)
├── features/
│   ├── auth/                         # المصادقة
│   ├── home/                         # الصفحة الرئيسية
│   ├── register/                     # نموذج التسجيل 4 خطوات
│   ├── track/                        # متابعة حالة الطلب
│   ├── courses/                      # دورات الزواج
│   ├── applicants/data/              # نموذج البيانات + Repository
│   └── admin/                        # لوحة الإدارة
│       ├── cubit/                    # AdminDashboardCubit + ApplicantsCubit
│       └── ui/                       # 3 شاشات إدارة
```

## خطوات الإعداد

### 1. إنشاء مشروع Firebase
1. اذهب إلى [Firebase Console](https://console.firebase.google.com)
2. أنشئ مشروعاً جديداً باسم `sakan`
3. فعّل الخدمات التالية:
   - **Authentication** → Email/Password
   - **Firestore Database** → ابدأ في وضع التطوير
   - **Storage** (اختياري)

### 2. ربط Flutter بـ Firebase
```bash
# ثبّت FlutterFire CLI
dart pub global activate flutterfire_cli

# في مجلد المشروع
flutterfire configure
```
هذا سيولّد `lib/firebase_options.dart` تلقائياً.

### 3. إنشاء حساب الأدمن في Firebase
في Firebase Console → Authentication → Add user:
- Email: `admin@sakan.com`
- Password: اختر كلمة مرور قوية

ثم في Firestore → collections → `users` → أضف مستنداً:
```json
{
  "uid": "UID_من_Authentication",
  "email": "admin@sakan.com",
  "role": "admin"
}
```

### 4. تشغيل التطبيق
```bash
flutter pub get
flutter run -d chrome         # للويب
flutter run -d android        # للأندرويد
flutter run -d ios            # للـ iOS
```

### 5. بناء النسخة الإنتاجية (ويب)
```bash
flutter build web --release
# الملفات في build/web/ - ارفعها على Firebase Hosting أو أي استضافة
```

## Firestore Collections

### `applicants`
| الحقل | النوع | الوصف |
|-------|-------|-------|
| trackingCode | String | رمز التتبع (SKN-XXXXXXXX) |
| gender | String | male / female |
| fullName | String | الاسم الكامل |
| age | Number | العمر |
| city | String | المدينة |
| status | String | pending/reviewing/matched/rejected |
| createdAt | Timestamp | تاريخ التسجيل |

### `courses`
أضف دوراتك يدوياً في Firestore:
```json
{
  "title": "اسم الدورة",
  "description": "وصف الدورة",
  "youtubeUrl": "https://youtu.be/...",
  "instructor": "اسم المحاضر",
  "duration": "45 دقيقة"
}
```

## استيراد CSV
- اذهب إلى لوحة الإدارة → استيراد CSV
- رفع ملف CSV من Google Sheets
- الأعمدة المطلوبة: `full_name, gender, age, city, phone_number`
- يُرفع الملف دفعة دفعة (WriteBatch) لضمان الكفاءة مع 15,000+ مستخدم

## Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null && request.auth.uid == userId;
    }
    match /applicants/{id} {
      allow read, write: if request.auth != null &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
      allow create: if true; // السماح بالتسجيل بدون حساب
    }
    match /courses/{id} {
      allow read: if true;
      allow write: if request.auth != null &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```
