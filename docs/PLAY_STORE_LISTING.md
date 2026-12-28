# دليل نشر تطبيق «Tennis Scoring» على Google Play Console

## 1) الملفات الجاهزة للرفع
- **ملف التطبيق الموقّع (Signed Release AAB):**
  `build/app/outputs/bundle/release/app-release.aab`
  - Package ID: `com.samra.tennis_scoring`
  - Version: `1.0.0 (1)` | `minSdk: 24` | `targetSdk: 36`
  - موقّع بمفتاح الإطلاق: `android/upload-keystore.jks` *(احتفظ بنسخة احتياطية آمنة من هذا الملف ومن `android/key.properties` ولا ترفعهما على GitHub)*
- **أيقونة المتجر (512×512 PNG):**
  `docs/play_store_assets/play_store_icon_512.png`
- **صورة الغلاف (Feature Graphic — 1024×500 PNG):**
  `docs/play_store_assets/feature_graphic_1024x500.png`
- **صفحة سياسة الخصوصية الجاهزة:**
  `docs/privacy-policy.html` و `docs/PRIVACY_POLICY.md`
- **لقطات شاشة الهاتف (Phone screenshots):**
  التقط 2 إلى 6 لقطات من التطبيق (شاشة الإعداد، لوحة النتيجة، لوحة النتيجة مع الإحصائيات المتقدمة، شاشة الإحصائيات، سجل المباريات).

---

## 2) بيانات بطاقة المتجر (Store Listing) — جاهزة للنسخ

### الإنجليزية (English — Default)
- **App name (≤ 30 chars):**
  `Tennis Scoring`
- **Short description (≤ 80 chars):**
  `Pro on-court tennis scoreboard: Super Tie-break, Deciding Point & Voice Umpire`
- **Full description:**
```text
Track every point on court effortlessly with Tennis Scoring — a fast, high-contrast tennis scoreboard built for players, coaches, and club matches.

Fast Setup, Full Flexibility
• Ready to play in 2 seconds: enter player names and start right away with smart defaults (1 Set, 6 Games, Deuce, 7-pt Tie-break).
• Customize any rule with one tap: Singles or Doubles, 1 / Best of 3 / Best of 5 sets, or standalone 10-pt Super Tie-break.
• Flexible set lengths: 4, 6, or 9 games per set.
• Flexible tie-breaks: 7-pt or 10-pt tie-break starting at 3-3 / 4-4, 5-5 / 6-6, or 8-8 / 9-9.
• Choose Deuce (Advantage) or Deciding Point (No-Ad at 40-40), plus Super Tie-break (10 pts) for deciding final sets.

Built for Real Court Play
• Automatic ITF server indicator, official tie-break serve rotation, and Change Ends reminders.
• Instant callouts for Match Point, Set Point, Deciding Point, Break Point, Tie-break, and Super Tie-break.
• Optional Pro Stats mode: one-tap Ace, Smart Fault (1st/2nd Serve & 1st Serve %), Double Fault, per-player Winner and Unforced Error buttons.
• Optional English Voice Umpire: announces live scores aloud ("Thirty, Fifteen", "Deuce", "Deciding Point", "Game, Set, and Match").
• Unlimited Undo/Redo, match timer, automatic local save, match history, and one-tap score sharing.
• Bilingual interface (English & Arabic) — 100% offline, no ads, no account required.
```

### العربية (Arabic — Optional Secondary Language)
- **اسم التطبيق:**
  `Tennis Scoring - مسجل التنس`
- **الوصف المختصر (≤ 80 حرفاً):**
  `مسجل نقاط التنس الاحترافي: سوبر تاي بريك، Deciding Point وحكم صوتي`
- **الوصف الكامل:**
```text
سجّل مباريات التنس بسهولة واحترافية داخل الملعب مع تطبيق Tennis Scoring — لوحة نتائج واضحة وعالية التباين مصممة للاعبين والمدربين ومباريات الأندية.

• بداية فورية في ثانيتين: أدخل أسماء اللاعبين وابدأ مباشرة بالإعدادات الافتراضية، مع إمكانية تعديل أي قاعدة بضغطة واحدة.
• كل أنظمة التنس: فردي أو زوجي، 1 Set أو Best of 3 أو Best of 5 أو سوبر تاي بريك مباشر (10 نقاط).
• مرونة كاملة للأشواط والتاي بريك: 4 أو 6 أو 9 أشواط، وتحديد بداية التاي بريك (3-3 أو 4-4 / 5-5 أو 6-6 / 8-8 أو 9-9)، ونظام Deuce أو Deciding Point.
• إدارة تلقائية بقوانين ITF: تبديل صاحب الإرسال في الأشواط والتاي بريك، وتنبيهات تبديل الملاعب (Change Ends) و Match / Set / Break / Deciding Point.
• وضع الإحصائيات المتقدمة الاختياري: Ace، و Fault ذكي يحسب نسبة الإرسال الأول (1st Serve %)، و Winner و Unforced Error بضغطة واحدة داخل خانة كل لاعب.
• حكم صوتي اختياري ينطق النتيجة بالإنجليزي، مع Undo/Redo غير محدود، سجل مباريات، ومشاركة النتيجة.
• يعمل 100% بدون إنترنت، بدون إعلانات، وبدون تسجيل دخول.
```

- **App type & Category:**
  - Type: `App`
  - Category: `Sports` (الرياضة)

---

## 3) إجابات استبيانات Google Play الإلزامية (App Content)
1. **Privacy policy:** ارفع `docs/privacy-policy.html` على رابط عام (GitHub Pages / Vercel / Google Sites) وضع الرابط في Play Console.
2. **App access:** اختر **All functionality in my app is available without any access restrictions**.
3. **Ads:** اختر **No, my app does not contain ads**.
4. **Content rating:** أكمل الاستبيان — تطبيق رياضي بدون محتوى حساس (تصنيف **3+ / Everyone**).
5. **Target audience:** اختر **13 and over** أو **18 and over** (لا تختر أطفال دون 13).
6. **Data safety:**
   - Does your app collect or share any of the required user data types? اختر **No** (كل البيانات محفوظة محلياً على جهاز المستخدم فقط).
7. **Government apps / Financial features / Health:** اختر **No** للجميع.

---

## 4) خطوات الرفع على Google Play Console
1. افتح Google Play Console واضغط **+ Create app**.
2. أدخل الاسم `Tennis Scoring`، اللغة الافتراضية `English (United States)` (ويمكنك إضافة العربية أيضاً)، `App`، `Free`.
3. أكمل **App content** و **Main store listing** (ارفع أيقونة `512×512` وبانر `1024×500` واللقطات).
4. ارفع ملف **`build/app/outputs/bundle/release/app-release.aab`** في مسار **Closed testing** (أو **Production** حسب حالة حسابك) وأرسله للمراجعة.
