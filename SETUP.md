# راهنمای راه‌اندازی نان‌رسان

## ۱. پیش‌نیازها
- Flutter SDK (نسخه ۳ به بالا)
- حساب Firebase
- Android Studio / Xcode

## ۲. راه‌اندازی Firebase

1. به [Firebase Console](https://console.firebase.google.com) بروید.
2. پروژه جدید بسازید (مثلاً `nan-resan`).
3. Authentication را فعال کنید و روش **Email/Password** را روشن کنید.
4. Cloud Firestore را در حالت Production یا Test ایجاد کنید.
5. در تنظیمات پروژه، اپ Android و iOS را اضافه کنید و فایل‌های پیکربندی را دانلود کنید:
   - `google-services.json` → `android/app/`
   - `GoogleService-Info.plist` → `ios/Runner/`
6. (اختیاری اما توصیه‌شده) از FlutterFire CLI استفاده کنید:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

## ۳. قوانین امنیتی Firestore (نمونه)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        (request.auth.uid == userId || get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }
    match /orders/{orderId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth != null;
    }
    match /settings/{doc} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    match /schedule/{doc} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

## ۴. ساخت اولین مدیر

پس از اجرای اپ، می‌توانید از طریق کد یا مستقیماً در Firestore یک کاربر با `role: "admin"` و `approved: true` بسازید.

یا یک صفحه موقت برای `createAdmin` اضافه کنید.

## ۵. اجرا

```bash
flutter pub get
flutter run
```

## نکات مهم

- قیمت و تعداد نان در هر بسته ثابت است (۲۵۰۰۰ تومان و ۴ نان).
- موجودی با تراکنش کاهش/افزایش می‌یابد تا منفی نشود.
- فقط کاربران تأییدشده می‌توانند سفارش دهند.
- پرداخت فقط هنگام تحویل است.
