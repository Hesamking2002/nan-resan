# نان‌رسان (Nan-Resan)

سیستم خصوصی سفارش نان برای ساکنان یک ساختمان آپارتمانی.

A private bread ordering system for residents of one apartment building.

## ویژگی‌ها

- **زبان و طراحی**: کاملاً فارسی، راست‌چین (RTL)، مینیمال و تمیز با رنگ‌های گرم نانوایی
- **نقش‌ها**:
  - **مشتری (ساکن)**: مشاهده موجودی، برنامه زمانی، سفارش بسته (هر بسته ۴ نان، ۲۵٬۰۰۰ تومان)، مشاهده سفارش‌ها
  - **مدیر**: فعال/غیرفعال کردن سفارش، تنظیم موجودی، زمان‌بندی، مدیریت سفارش‌ها، علامت‌گذاری تحویل و پرداخت

## تکنولوژی

- **Flutter** (Cross-platform برای Android و iOS)
- **Firebase** (Authentication + Cloud Firestore) برای دیتابیس و احراز هویت

## ساختار دیتابیس (Firestore Collections)

### users
- name (String)
- phone (String)
- roomNumber (String)
- role (String: "customer" | "admin")
- approved (bool)

### orders
- orderNumber (String)
- userId (String)
- roomNumber (String)
- packageQuantity (int)
- totalPrice (int)
- orderDate (Timestamp)
- orderStatus (String: "submitted" | "preparing" | "delivered" | "cancelled")
- paymentStatus (String: "unpaid" | "paid")

### settings (document: current)
- packagePrice (int) = 25000
- breadsPerPackage (int) = 4
- availablePackages (int)
- orderingEnabled (bool)

### schedule
- day (String)
- startTime (String HH:mm)
- endTime (String HH:mm)

## قوانین کسب‌وکار

- فقط ساکنان تأیید شده می‌توانند سفارش دهند.
- سفارش فقط در ساعات تعیین‌شده مجاز است.
- هر بسته دقیقاً ۴ نان و ۲۵٬۰۰۰ تومان.
- پرداخت هنگام تحویل (بدون درگاه پرداخت).
- موجودی پس از ثبت سفارش کاهش می‌یابد و هرگز منفی نمی‌شود.
- در صورت لغو، موجودی بازگردانده می‌شود.
- جلوگیری از ثبت تکراری تصادفی.
- مشتری پس از تأیید نمی‌تواند سفارش را ویرایش کند.

## راه‌اندازی

1. Flutter را نصب کنید (https://flutter.dev).
2. یک پروژه Firebase بسازید و Authentication و Cloud Firestore را فعال کنید.
3. فایل‌های پیکربندی Firebase را اضافه کنید.
4. `flutter pub get`
5. `flutter run`

## ساختار پروژه

کد اصلی در پوشه `lib/` قرار دارد. مدل‌ها، سرویس‌ها، صفحات مشتری و مدیر، و ویجت‌های مشترک پیاده‌سازی شده‌اند.

این پروژه برای سادگی، قابلیت اطمینان و سهولت استفاده طراحی شده است.