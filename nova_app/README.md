# نوفا — تطبيق Flutter (MVP)

شاشات: الشات، التعليم (مصر)، البرمجة. صور وفيديو "قريباً".

## تشغيل
```bash
flutter create . --platforms=android,ios   # مرة واحدة لتوليد مجلدات المنصات (لا يمس lib/)
flutter pub get
flutter run --dart-define=API_URL=http://10.0.2.2:8000 --dart-define=API_KEY=change-me
```
الباك إند: ملف nova-backend.zip (docker compose up).

## تم
المعلم، الامتحان (أسئلة من الباك إند + تصحيح فوري)، التقدم (أيام متتالية ونقاط ضعف محلياً).

## الخطوات التالية
1. تسجيل الدخول (Supabase/Firebase) بدل x-user-id الثابت، ومزامنة التقدم للسيرفر.
2. شاشة تصوير السؤال (camera + OCR) والمحادثة الصوتية.
3. لوحة ولي الأمر (تحتاج حسابات).
4. الاشتراكات: RevenueCat.
