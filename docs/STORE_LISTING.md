# Store listing - 4.0 (What's New and release notes: 4.5.0)

Listing text for the App Store and Google Play, per language, and the plan for
the screenshots each language shows. Field limits are checked by
`python3 scripts/store_screenshots/check_listing.py` (characters, except the
App Store's keywords, which count UTF-8 bytes).

Translations follow the app's own wording (`lib/l10n/app_<code>.arb`): the
same word for Duas, Ziyarats, Qaza, My Stats and so on as the app's menus.
**Have a native speaker read each language before it goes live** - especially
the religious terms.

## Which languages go where

| Language | App Store | Google Play |
| --- | --- | --- |
| English | en-US (primary) | en-US (primary) |
| Arabic | ar-SA | ar |
| Urdu | ur | ur |
| Persian | **not offered** - Persian-speaking iPhones see the English page | fa |
| Gujarati | gu | gu |

The App Store added Urdu and Gujarati in 2026; it has no Persian. Play has all
four.

## What the screenshots show in each language

Same ten slides, same layouts, same order - each captured with the app in that
language (`openApp`'s `locale`), with the captions translated. What changes is
what the app can actually show in that language:

| Slide | English | Arabic | Urdu | Persian (Play only) | Gujarati |
| --- | --- | --- | --- | --- | --- |
| 01 light & dark | Home | Home in Arabic | Home in Urdu | Home in Persian | Home in Gujarati |
| 02 reader | Kumayl, English | Kumayl, Arabic only (the reader hides translation in Arabic) | Kumayl with Urdu | Kumayl, Arabic only (no Persian dua translations yet) | Kumayl with Gujarati |
| 03 languages | the four languages | same | same | same | same |
| 04 Quran | Ya-Sin, English | Ya-Sin, Arabic only | Ya-Sin, Urdu | Ya-Sin, Persian | Ya-Sin, Gujarati |
| 05 listen | playlists + player | in Arabic | in Urdu | in Persian | in Gujarati |
| 06 My Stats | | in Arabic | in Urdu | in Persian | in Gujarati |
| 07 calendar | | in Arabic | in Urdu | in Persian | in Gujarati |
| 08 tools | | in Arabic | in Urdu | in Persian | in Gujarati |
| 09 duas (App Store) | Kumayl in Urdu | Ziyarat Ashura, Arabic | Ziyarat Ashura with Urdu | Ziyarat Ashura, Arabic (Play has no slot 9) | Ziyarat Ashura, Arabic |
| 10 library (App Store) | | - | - | - | - |

Rules behind the table:

- **Lead with the language itself.** On a localized page slide 03 says
  "now in Urdu", in Urdu - the reason someone opens that page.
- **Never promise a translation the app doesn't have.** Persian and Arabic
  have no dua translations, so their slide 09 shows what they do get. Urdu
  says "famous duas", not "all duas".
- **No Library slide outside English.** Its books are all in English.
- **Slide 09 is Ziyarat Ashura everywhere but English**, so Urdu and
  Gujarati don't show Kumayl twice: with its Urdu translation in Urdu, and as
  Arabic text, under a caption that promises nothing more, elsewhere.

## English

### App Store

**Name** (30)
```
Shia Companion
```

**Subtitle** (30)
```
Prayer times, duas & ziyarats
```

**Promotional text** (170)
```
New in 4.0: a fresh design, the whole app in Urdu, Persian, Arabic and Gujarati, Quran translations, My Stats, and Hijri dates from the moon where you are.
```

**Keywords** (100 bytes)
```
dua,ziyarat,quran,qibla,azan,namaz,hijri,tasbeeh,qaza,kumayl,ashura,mafatih,muharram,ramazan
```

**Description** (4000)
```
Everything a follower of the Ahlul Bayt (a.s.) reaches for each day, in one calm, ad-free app.

PRAYER TIMES AND AZAN
• Accurate prayer times for where you are, worked out on your phone, even offline
• Azan at each prayer time, with your choice of reciter
• Prayer times in flight, for every prayer along your route
• Qibla finder with a live compass

DUAS, ZIYARATS AND THE QURAN
• Hundreds of duas, ziyarats, munajaat and taqibaat, with Arabic, translation and transliteration
• Listen to recitations, play a whole playlist, or download them for offline
• The Quran with translations in English, Urdu, Persian and Gujarati
• Keep a Khatm, add notes to any verse, and pick up where you left off
• Bookmark the line you stopped at; auto-scroll reads with you

NEW IN 4.0
• A fresh design, in light and dark
• The whole app in Urdu, Persian, Arabic and Gujarati
• Famous duas translated into Urdu, and Dua Kumayl into Gujarati - missing one? Request it in the app
• My Stats: your daily streak, zikrs, verses and qaza made up
• Hijri months that start from the crescent as seen where you live

EVERY DAY
• Today's duas and ziyarat, and the hadith of the day
• Hijri calendar with the Islamic events of each month
• Tasbeeh counter, rakaat counter and qaza tracker
• A library of over a thousand books
• Home screen widgets and Apple Watch

Free, with no ads. Spotted a mistake in a text? Select it to report it.
```

**What's New** (4000)
```
Shia Companion 4.5:
• Aamaal Tracker: the recommended aamaal of Rajab, Shaban, Shab-e-Qadr and other special nights and days, to tick off as you go
• Learn Namaz: the five daily prayers, step by step with photos, and how to do wudu
• Slideshow: a dua or surah one verse at a time, full screen, in any mix of languages
• Search finds duas by their name in any script, and the app's features and settings
• The Qibla Finder follows your exact position, even close to the Kaaba
• Added: funeral rites and talqeen, aqiqah, Nad-e-Ali and more, recitations for the daily duas of Ramazan, more translations, and corrections
• Fixes to syncing, azan and reminders

Jazakallah to everyone who sent corrections and requests.
```

### Google Play

**Title** (30)
```
Shia Companion: Duas & Quran
```

**Short description** (80)
```
Prayer times, duas, ziyarats & Quran - now in Urdu, Persian, Arabic, Gujarati
```

**Full description** (4000): the App Store description with the Apple Watch
line swapped for the Wear OS app. Play rejects a Wear OS build whose listing
does not name its tile and its complications (2026-11-28), so keep both words.
```
Everything a follower of the Ahlul Bayt (a.s.) reaches for each day, in one calm, ad-free app.

PRAYER TIMES AND AZAN
• Accurate prayer times for where you are, worked out on your phone, even offline
• Azan at each prayer time, with your choice of reciter
• Prayer times in flight, for every prayer along your route
• Qibla finder with a live compass

DUAS, ZIYARATS AND THE QURAN
• Hundreds of duas, ziyarats, munajaat and taqibaat, with Arabic, translation and transliteration
• Listen to recitations, play a whole playlist, or download them for offline
• The Quran with translations in English, Urdu, Persian and Gujarati
• Keep a Khatm, add notes to any verse, and pick up where you left off
• Bookmark the line you stopped at; auto-scroll reads with you

NEW IN 4.0
• A fresh design, in light and dark
• The whole app in Urdu, Persian, Arabic and Gujarati
• Famous duas translated into Urdu, and Dua Kumayl into Gujarati - missing one? Request it in the app
• My Stats: your daily streak, zikrs, verses and qaza made up
• Hijri months that start from the crescent as seen where you live

EVERY DAY
• Today's duas and ziyarat, and the hadith of the day
• Hijri calendar with the Islamic events of each month
• Tasbeeh counter, rakaat counter and qaza tracker
• A library of over a thousand books
• Home screen widgets
• Wear OS app: prayer times, the Hijri calendar and a tasbeeh counter on your watch, a prayer times tile, and watch face complications for the next prayer, the Hijri date and your tasbeeh count

Free, with no ads. Spotted a mistake in a text? Select it to report it.
```

**Release notes** (500)
```
Shia Companion 4.5:
• Aamaal Tracker: the aamaal of Rajab, Shaban, Shab-e-Qadr and other special days, to tick off
• Learn Namaz: the five prayers, step by step with photos, and wudu
• Slideshow: one verse at a time, full screen, in any mix of languages
• Search by name in any script
• Qibla from your exact position
• Funeral rites, aqiqah, Nad-e-Ali and more, recitations for Ramazan's daily duas, and corrections
• Fixes to syncing, azan and reminders
• Now for Android 7 and later
```

### Screenshot captions

| Slide | Caption | Callouts |
| --- | --- | --- |
| 01 | Prayer times, duas and Quran in one app | - |
| 02 | Read and understand every dua | Arabic + translation / Bookmark a line / Auto-scroll |
| 03 | Now in Urdu, Persian, Arabic and Gujarati | - |
| 04 | The Quran, with your own Khatm | Translated / Notes on any verse / Track every Khatm |
| 05 | Listen to duas, or a whole playlist | - |
| 06 | Keep up your daily recitation | Daily streaks / Zikrs, verses, qaza |
| 07 | Hijri dates from the moon where you are | Islamic events / Prayer times |
| 08 | Qibla, tasbeeh and qaza tracker | - |
| 09 | Famous duas, translated | Kumayl, Nudba, Tawassul / Gujarati too / Missing one? |
| 10 | A library of over a thousand books | 1,162 books / Request a book |

## Arabic - العربية

### App Store

**Name**
```
Shia Companion
```

**Subtitle**
```
أدعية وزيارات ومواقيت الصلاة
```

**Promotional text**
```
الجديد في 4.0: تصميم جديد، والتطبيق كاملاً بالعربية والأردية والفارسية والغوجاراتية، وإحصائياتي، وبداية الأشهر الهجرية من رؤية الهلال في مدينتك.
```

**Keywords**
```
دعاء,زيارة,قرآن,قبلة,أذان,صلاة,تسبيح,قضاء,كميل,عاشوراء
```

**Description**
```
كل ما يحتاجه محبّو أهل البيت (ع) كل يوم، في تطبيق واحد هادئ وبلا إعلانات.

مواقيت الصلاة والأذان
• مواقيت صلاة دقيقة لمكانك، تُحسب على هاتفك حتى دون اتصال
• الأذان في وقت كل صلاة، بصوت القارئ الذي تختاره
• مواقيت الصلاة في الطائرة على طول مسار رحلتك
• تحديد القبلة ببوصلة حيّة

الأدعية والزيارات والقرآن
• مئات الأدعية والزيارات والمناجاة والتعقيبات
• استمع إلى التلاوات، أو شغّل قائمة كاملة، أو نزّلها للاستماع دون اتصال
• القرآن الكريم مع إمكان متابعة الختمة وإضافة ملاحظة على أي آية
• ضع إشارة على السطر الذي توقفت عنده، والتمرير التلقائي يقرأ معك

الجديد في 4.0
• تصميم جديد بالوضعين الفاتح والداكن
• التطبيق كاملاً بالعربية والأردية والفارسية والغوجاراتية
• إحصائياتي: أيام المواظبة، والأذكار، والآيات، والقضاء
• بداية الأشهر الهجرية من رؤية الهلال حيث تعيش

كل يوم
• أدعية اليوم وزيارته، وحديث اليوم
• التقويم الهجري مع مناسبات كل شهر
• عدّاد التسبيح، وعدّاد الركعات، ومتابعة صلوات القضاء
• مكتبة تضم أكثر من ألف كتاب (بالإنجليزية)
• أدوات للشاشة الرئيسية وساعة Apple

مجاني وبلا إعلانات. وجدت خطأ في نص؟ حدّده للإبلاغ عنه.
```

**What's New**
```
Shia Companion 4.5:
• متتبع الأعمال: الأعمال المستحبة لرجب وشعبان وليالي القدر وسائر الليالي والأيام المخصوصة، تضع علامة على ما تؤديه
• تعلّم الصلاة: الصلوات اليومية الخمس خطوة بخطوة مع الصور، والوضوء
• عرض الشرائح: دعاء أو سورة، آية أو سطر في كل مرة بملء الشاشة
• البحث عن الأدعية بأسمائها بأي أبجدية، وعن ميزات التطبيق وإعداداته
• محدّد القبلة يتابع موقعك الدقيق، حتى قرب الكعبة
• آداب الميت والتلقين والعقيقة وغيرها، وتلاوات لأدعية أيام شهر رمضان، وتصحيحات

جزاكم الله خيراً على كل تصحيح واقتراح.
```

### Google Play

**Title**
```
Shia Companion: أدعية وقرآن
```

**Short description**
```
مواقيت الصلاة والأدعية والزيارات والقرآن، بالعربية والأردية والفارسية
```

**Full description**: as English, the App Store description with the Wear OS
app in place of Apple Watch.
```
كل ما يحتاجه محبّو أهل البيت (ع) كل يوم، في تطبيق واحد هادئ وبلا إعلانات.

مواقيت الصلاة والأذان
• مواقيت صلاة دقيقة لمكانك، تُحسب على هاتفك حتى دون اتصال
• الأذان في وقت كل صلاة، بصوت القارئ الذي تختاره
• مواقيت الصلاة في الطائرة على طول مسار رحلتك
• تحديد القبلة ببوصلة حيّة

الأدعية والزيارات والقرآن
• مئات الأدعية والزيارات والمناجاة والتعقيبات
• استمع إلى التلاوات، أو شغّل قائمة كاملة، أو نزّلها للاستماع دون اتصال
• القرآن الكريم مع إمكان متابعة الختمة وإضافة ملاحظة على أي آية
• ضع إشارة على السطر الذي توقفت عنده، والتمرير التلقائي يقرأ معك

الجديد في 4.0
• تصميم جديد بالوضعين الفاتح والداكن
• التطبيق كاملاً بالعربية والأردية والفارسية والغوجاراتية
• إحصائياتي: أيام المواظبة، والأذكار، والآيات، والقضاء
• بداية الأشهر الهجرية من رؤية الهلال حيث تعيش

كل يوم
• أدعية اليوم وزيارته، وحديث اليوم
• التقويم الهجري مع مناسبات كل شهر
• عدّاد التسبيح، وعدّاد الركعات، ومتابعة صلوات القضاء
• مكتبة تضم أكثر من ألف كتاب (بالإنجليزية)
• أدوات للشاشة الرئيسية
• تطبيق لساعات Wear OS: مواقيت الصلاة والتقويم الهجري وعدّاد التسبيح على ساعتك، وبطاقة (Tile) لمواقيت الصلاة، وإضافات (Complications) لواجهة الساعة تعرض الصلاة القادمة والتاريخ الهجري وعدد التسبيح

مجاني وبلا إعلانات. وجدت خطأ في نص؟ حدّده للإبلاغ عنه.
```

**Release notes**: the What's New above.

### Screenshot captions

| Slide | Caption | Callouts |
| --- | --- | --- |
| 01 | مواقيت الصلاة والأدعية والقرآن في تطبيق واحد | - |
| 02 | اقرأ كل دعاء وتدبّره | النص العربي / ضع إشارة على سطر / التمرير التلقائي |
| 03 | الآن بالعربية والأردية والفارسية والغوجاراتية | - |
| 04 | القرآن الكريم، مع ختمتك الخاصة | ملاحظات على أي آية / تابع كل ختمة |
| 05 | استمع إلى الأدعية، أو إلى قائمة كاملة | - |
| 06 | واظب على تلاوتك اليومية | أيام المواظبة / الأذكار والآيات والقضاء |
| 07 | الأشهر الهجرية من رؤية الهلال حيث أنت | المناسبات الإسلامية / مواقيت الصلاة |
| 08 | القبلة والتسبيح ومتابعة القضاء | - |
| 09 | زيارة عاشوراء وأكثر | مئات الأدعية والزيارات |

## Urdu - اردو

### App Store

**Name**
```
Shia Companion
```

**Subtitle**
```
نماز کے اوقات، دعائیں، زیارات
```

**Promotional text**
```
ورژن 4.0 میں نیا: نیا ڈیزائن، پوری ایپ اردو، فارسی، عربی اور گجراتی میں، قرآن کا اردو ترجمہ، مشہور دعاؤں کا اردو ترجمہ، اور میرے اعداد و شمار۔
```

**Keywords**
```
دعا,زیارت,قرآن,قبلہ,اذان,نماز,تسبیح,قضا,کمیل,عاشورہ
```

**Description**
```
محبانِ اہلِ بیت (ع) کی روزمرہ ضرورت کی ہر چیز، ایک پُرسکون اور اشتہارات سے پاک ایپ میں۔

نماز کے اوقات اور اذان
• آپ کے مقام کے مطابق نماز کے درست اوقات، فون پر ہی حساب، انٹرنیٹ کے بغیر بھی
• ہر نماز کے وقت اذان، اپنے پسندیدہ مؤذن کی آواز میں
• پرواز میں نماز: سفر کے راستے پر ہر نماز کا وقت
• زندہ قطب نما کے ساتھ قبلہ

دعائیں، زیارات اور قرآن
• سیکڑوں دعائیں، زیارات، مناجات اور تعقیبات، عربی متن، ترجمہ کے ساتھ
• تلاوت سنیں، پوری پلے لسٹ چلائیں، یا آف لائن کے لیے ڈاؤن لوڈ کریں
• قرآن مجید کا اردو ترجمہ
• ختم کا حساب رکھیں، کسی بھی آیت پر نوٹ لکھیں، اور وہیں سے پڑھیں جہاں چھوڑا تھا
• جس سطر پر رکے اسے بک مارک کریں؛ خودکار اسکرول آپ کے ساتھ پڑھتا ہے

ورژن 4.0 میں نیا
• نیا ڈیزائن، روشن اور تاریک دونوں انداز میں
• پوری ایپ اردو، فارسی، عربی اور گجراتی میں
• مشہور دعاؤں کا اردو ترجمہ: کمیل، ندبہ، توسل، زیارت عاشورہ، حدیث کساء اور مزید - کوئی دعا نہیں ملی؟ ایپ میں ترجمے کی درخواست کریں
• میرے اعداد و شمار: روزانہ کا تسلسل، اذکار، آیات اور ادا شدہ قضا
• ہجری مہینے آپ کے شہر سے چاند دیکھنے کے مطابق

ہر روز
• آج کی دعائیں اور زیارت، اور آج کی حدیث
• ہجری کیلنڈر، ہر مہینے کی مناسبتوں کے ساتھ
• تسبیح، رکعات کا شمار اور قضا نمازوں کا حساب
• ایک ہزار سے زیادہ کتابوں کی لائبریری (انگریزی میں)
• ہوم اسکرین ویجیٹس اور Apple Watch

مفت، بغیر اشتہارات کے۔ کسی متن میں غلطی نظر آئی؟ اسے منتخب کر کے اطلاع دیں۔
```

**What's New**
```
Shia Companion 4.5:
• اعمال ٹریکر: رجب، شعبان، شبِ قدر اور دیگر خاص دنوں کے مستحب اعمال، نشان لگاتے جائیں
• نماز سیکھیں: پانچوں نمازیں مرحلہ وار، تصویروں کے ساتھ، اور وضو
• سلائیڈ شو: ایک ایک آیت، پوری اسکرین پر، پسند کی زبانوں میں
• تلاش: دعا کا نام کسی بھی رسم الخط میں، اور ایپ کی سہولیات
• قبلہ نما آپ کے عین مقام کے مطابق
• تجہیز و تکفین، تلقین، عقیقہ اور مزید، رمضان کی روزانہ دعاؤں کی تلاوت، اور تصحیحات
• سنک، اذان اور یاد دہانیوں میں بہتری

آپ کی تصحیحات اور تجاویز کا شکریہ۔ جزاک اللہ۔
```

### Google Play

**Title**
```
Shia Companion: دعا اور قرآن
```

**Short description**
```
نماز کے اوقات، دعائیں، زیارات اور قرآن - اب اردو ترجمے کے ساتھ
```

**Full description**: as English, the App Store description with the Wear OS
app in place of Apple Watch.
```
محبانِ اہلِ بیت (ع) کی روزمرہ ضرورت کی ہر چیز، ایک پُرسکون اور اشتہارات سے پاک ایپ میں۔

نماز کے اوقات اور اذان
• آپ کے مقام کے مطابق نماز کے درست اوقات، فون پر ہی حساب، انٹرنیٹ کے بغیر بھی
• ہر نماز کے وقت اذان، اپنے پسندیدہ مؤذن کی آواز میں
• پرواز میں نماز: سفر کے راستے پر ہر نماز کا وقت
• زندہ قطب نما کے ساتھ قبلہ

دعائیں، زیارات اور قرآن
• سیکڑوں دعائیں، زیارات، مناجات اور تعقیبات، عربی متن، ترجمہ کے ساتھ
• تلاوت سنیں، پوری پلے لسٹ چلائیں، یا آف لائن کے لیے ڈاؤن لوڈ کریں
• قرآن مجید کا اردو ترجمہ
• ختم کا حساب رکھیں، کسی بھی آیت پر نوٹ لکھیں، اور وہیں سے پڑھیں جہاں چھوڑا تھا
• جس سطر پر رکے اسے بک مارک کریں؛ خودکار اسکرول آپ کے ساتھ پڑھتا ہے

ورژن 4.0 میں نیا
• نیا ڈیزائن، روشن اور تاریک دونوں انداز میں
• پوری ایپ اردو، فارسی، عربی اور گجراتی میں
• مشہور دعاؤں کا اردو ترجمہ: کمیل، ندبہ، توسل، زیارت عاشورہ، حدیث کساء اور مزید - کوئی دعا نہیں ملی؟ ایپ میں ترجمے کی درخواست کریں
• میرے اعداد و شمار: روزانہ کا تسلسل، اذکار، آیات اور ادا شدہ قضا
• ہجری مہینے آپ کے شہر سے چاند دیکھنے کے مطابق

ہر روز
• آج کی دعائیں اور زیارت، اور آج کی حدیث
• ہجری کیلنڈر، ہر مہینے کی مناسبتوں کے ساتھ
• تسبیح، رکعات کا شمار اور قضا نمازوں کا حساب
• ایک ہزار سے زیادہ کتابوں کی لائبریری (انگریزی میں)
• ہوم اسکرین ویجیٹس
• Wear OS گھڑی کی ایپ: گھڑی پر نماز کے اوقات، ہجری کیلنڈر اور تسبیح، نماز کے اوقات کا ٹائل (Tile)، اور گھڑی کے ڈائل پر اگلی نماز، ہجری تاریخ اور تسبیح کی گنتی کے لیے کمپلیکیشنز (Complications)

مفت، بغیر اشتہارات کے۔ کسی متن میں غلطی نظر آئی؟ اسے منتخب کر کے اطلاع دیں۔
```

**Release notes**: the What's New above.

### Screenshot captions

| Slide | Caption | Callouts |
| --- | --- | --- |
| 01 | نماز کے اوقات، دعائیں اور قرآن ایک ایپ میں | - |
| 02 | ہر دعا پڑھیں اور سمجھیں | عربی + اردو ترجمہ / سطر بک مارک کریں / خودکار اسکرول |
| 03 | اب اردو، فارسی، عربی اور گجراتی میں | - |
| 04 | قرآن مجید، آپ کے اپنے ختم کے ساتھ | اردو ترجمہ / کسی بھی آیت پر نوٹ / ہر ختم کا حساب |
| 05 | دعائیں سنیں، یا پوری پلے لسٹ | - |
| 06 | روزانہ کی تلاوت جاری رکھیں | روزانہ کا تسلسل / اذکار، آیات، قضا |
| 07 | ہجری تاریخیں آپ کے شہر کے چاند سے | اسلامی مناسبتیں / نماز کے اوقات |
| 08 | قبلہ، تسبیح اور قضا کا حساب | - |
| 09 | مشہور دعائیں، اردو ترجمے کے ساتھ (Ziyarat Ashura) | دعائے کمیل، ندبہ، توسل / کوئی دعا نہیں ملی؟ |

## Persian - فارسی (Google Play only)

**Title**
```
Shia Companion: دعا و قرآن
```

**Short description**
```
اوقات شرعی، دعاها، زیارت‌ها و قرآن - اکنون به زبان فارسی
```

**Full description**
```
هر آنچه دوستداران اهل بیت (ع) هر روز به آن نیاز دارند، در یک برنامهٔ آرام و بدون تبلیغات.

اوقات شرعی و اذان
• اوقات شرعی دقیق برای مکان شما، محاسبه‌شده روی گوشی، حتی بدون اینترنت
• اذان در وقت هر نماز، با صدای مؤذنی که انتخاب می‌کنید
• نماز در پرواز: وقت هر نماز در طول مسیر سفر
• قبله‌نما با قطب‌نمای زنده

دعاها، زیارت‌ها و قرآن
• صدها دعا، زیارت، مناجات و تعقیبات
• تلاوت‌ها را بشنوید، یک فهرست پخش کامل را پخش کنید، یا برای پخش بدون اینترنت دانلود کنید
• قرآن کریم با ترجمهٔ فارسی آیت‌الله مکارم شیرازی
• ختم قرآن را دنبال کنید، روی هر آیه یادداشت بگذارید، و از همان‌جا که ماندید ادامه دهید
• سطری را که در آن ماندید نشانه‌گذاری کنید؛ پیمایش خودکار همراه شما می‌خواند

تازه‌های نسخهٔ 4.0
• طراحی تازه، در حالت روشن و تیره
• تمام برنامه به فارسی، اردو، عربی و گجراتی
• آمار من: روزهای پیوسته، اذکار، آیات و قضای به‌جاآورده
• آغاز ماه‌های قمری بر اساس رؤیت هلال در شهر شما

هر روز
• دعاها و زیارت امروز، و حدیث روز
• تقویم قمری با مناسبت‌های هر ماه
• تسبیح‌شمار، شمارندهٔ رکعات و حساب نمازهای قضا
• کتابخانه‌ای با بیش از هزار کتاب (به انگلیسی)
• ویجت‌های صفحهٔ اصلی
• برنامهٔ ساعت Wear OS: اوقات شرعی، تقویم قمری و تسبیح‌شمار روی ساعت، کاشی (Tile) اوقات شرعی، و کامپلیکیشن‌های (Complications) صفحهٔ ساعت برای نماز بعدی، تاریخ قمری و شمار تسبیح

رایگان و بدون تبلیغات. اشتباهی در متنی دیدید؟ آن را انتخاب کنید و گزارش دهید.
```

**Release notes**
```
Shia Companion 4.5:
• دفتر اعمال: اعمال مستحب رجب، شعبان، شب‌های قدر و دیگر شب‌ها و روزهای ویژه، با امکان علامت زدن
• آموزش نماز: نمازهای پنج‌گانه، گام‌به‌گام و با عکس، و وضو
• نمایش اسلایدی: هر بار یک فراز، تمام‌صفحه، به زبان‌های دلخواه
• جستجوی دعا با نامش به هر خطی، و جستجوی تنظیمات
• قبله‌نما بر اساس موقعیت دقیق شما
• آداب میت و تلقین، عقیقه، ناد علی و موارد دیگر، صوت دعاهای روزانهٔ ماه رمضان، و اصلاحات
• رفع اشکال در همگام‌سازی، اذان و یادآورها
• اکنون برای اندروید ۷ و بالاتر
```

### Screenshot captions

| Slide | Caption | Callouts |
| --- | --- | --- |
| 01 | اوقات شرعی، دعاها و قرآن در یک برنامه | - |
| 02 | هر دعا را بخوانید | متن عربی / نشانه‌گذاری سطر / پیمایش خودکار |
| 03 | اکنون به فارسی، اردو، عربی و گجراتی | - |
| 04 | قرآن کریم، با ختم خودتان | ترجمهٔ فارسی / یادداشت روی هر آیه / پیگیری هر ختم |
| 05 | دعاها را بشنوید، یا یک فهرست کامل | - |
| 06 | تلاوت روزانه را ادامه دهید | روزهای پیوسته / اذکار، آیات، قضا |
| 07 | ماه‌های قمری از رؤیت هلال در شهر شما | مناسبت‌های اسلامی / اوقات شرعی |
| 08 | قبله، تسبیح و حساب قضا | - |
| 09 | زیارت عاشورا و صدها دعای دیگر (not used: Play has 8 slots) | صدها دعا و زیارت |

## Gujarati - ગુજરાતી

### App Store

**Name**
```
Shia Companion
```

**Subtitle**
```
નમાઝના સમય, દુઆઓ, ઝિયારતો
```

**Promotional text**
```
4.0 માં નવું: નવી ડિઝાઇન, આખી એપ ગુજરાતી, ઉર્દૂ, ફારસી અને અરબીમાં, કુરઆનનો ગુજરાતી અનુવાદ, દુઆએ કુમૈલ ગુજરાતીમાં, અને મારા આંકડા.
```

**Keywords**
```
દુઆ,ઝિયારત,કુરઆન,કિબલા,નમાઝ,dua,quran
```

**Description**
```
અહલેબૈત (અ.સ.)ને ચાહનારાઓને રોજ જે જોઈએ તે બધું, એક શાંત અને જાહેરાત વગરની એપમાં.

નમાઝના સમય અને અઝાન
• તમારા સ્થાન માટે નમાઝના સાચા સમય, ફોન પર જ ગણતરી, ઇન્ટરનેટ વગર પણ
• દરેક નમાઝના સમયે અઝાન, તમે પસંદ કરેલા અવાજમાં
• ફ્લાઇટમાં નમાઝ: મુસાફરીના રસ્તે દરેક નમાઝનો સમય
• જીવંત હોકાયંત્ર સાથે કિબલા

દુઆઓ, ઝિયારતો અને કુરઆન
• સેંકડો દુઆઓ, ઝિયારતો, મુનાજાત અને તઅકીબાત
• તિલાવત સાંભળો, આખી પ્લેલિસ્ટ ચલાવો, અથવા ઑફલાઇન માટે ડાઉનલોડ કરો
• કુરઆનનો ગુજરાતી અનુવાદ
• ખત્મનો હિસાબ રાખો, કોઈ પણ આયત પર નોંધ લખો, અને જ્યાં અટક્યા ત્યાંથી આગળ વાંચો
• દુઆએ કુમૈલ ગુજરાતી અનુવાદ સાથે - કોઈ દુઆ ન મળી? એપમાં અનુવાદની વિનંતી કરો

4.0 માં નવું
• નવી ડિઝાઇન, લાઇટ અને ડાર્ક બંનેમાં
• આખી એપ ગુજરાતી, ઉર્દૂ, ફારસી અને અરબીમાં
• મારા આંકડા: રોજનો સિલસિલો, ઝિક્ર, આયતો અને અદા કરેલી કઝા
• હિજરી મહિના તમારા શહેરમાં ચાંદ દેખાવાના આધારે

દરરોજ
• આજની દુઆઓ અને ઝિયારત, અને આજની હદીસ
• હિજરી કેલેન્ડર, દરેક મહિનાના પ્રસંગો સાથે
• તસ્બીહ, રકાતની ગણતરી અને કઝા નમાઝનો હિસાબ
• હજારથી વધુ પુસ્તકોની લાઇબ્રેરી (અંગ્રેજીમાં)
• હોમ સ્ક્રીન વિજેટ્સ અને Apple Watch

મફત, જાહેરાત વગર. કોઈ લખાણમાં ભૂલ દેખાઈ? તેને પસંદ કરીને જણાવો.
```

**What's New**
```
Shia Companion 4.5:
• આમાલ ટ્રેકર: રજબ, શાબાન, શબે કદ્ર અને બીજી ખાસ રાતો અને દિવસોના મુસ્તહબ આમાલ, જે કરો તેના પર નિશાની કરતા જાઓ
• નમાઝ શીખો: પાંચ વખતની નમાઝ, એક એક પગલે, ફોટા સાથે, અને વુઝૂ
• સ્લાઇડશો: દુઆ કે સૂરહ, એક એક આયત કે લીટી, આખી સ્ક્રીન પર, તમારી પસંદની ભાષાઓમાં
• શોધ: કોઈ પણ લિપિમાં દુઆનું નામ, અને એપની સુવિધાઓ અને સેટિંગ્સ
• કિબલા શોધક તમારા ચોક્કસ સ્થાન મુજબ, કાબાની નજીક પણ
• દફનની વિધિ અને તલ્કીન, અકીકો, નાદે અલી અને બીજું ઘણું, રમઝાનની રોજની દુઆઓનું પઠન, અને સુધારા
```

### Google Play

**Title**
```
Shia Companion: દુઆ અને કુરઆન
```

**Short description**
```
નમાઝના સમય, દુઆઓ, ઝિયારતો અને કુરઆન - હવે ગુજરાતીમાં
```

**Full description**: as English, the App Store description with the Wear OS
app in place of Apple Watch.
```
અહલેબૈત (અ.સ.)ને ચાહનારાઓને રોજ જે જોઈએ તે બધું, એક શાંત અને જાહેરાત વગરની એપમાં.

નમાઝના સમય અને અઝાન
• તમારા સ્થાન માટે નમાઝના સાચા સમય, ફોન પર જ ગણતરી, ઇન્ટરનેટ વગર પણ
• દરેક નમાઝના સમયે અઝાન, તમે પસંદ કરેલા અવાજમાં
• ફ્લાઇટમાં નમાઝ: મુસાફરીના રસ્તે દરેક નમાઝનો સમય
• જીવંત હોકાયંત્ર સાથે કિબલા

દુઆઓ, ઝિયારતો અને કુરઆન
• સેંકડો દુઆઓ, ઝિયારતો, મુનાજાત અને તઅકીબાત
• તિલાવત સાંભળો, આખી પ્લેલિસ્ટ ચલાવો, અથવા ઑફલાઇન માટે ડાઉનલોડ કરો
• કુરઆનનો ગુજરાતી અનુવાદ
• ખત્મનો હિસાબ રાખો, કોઈ પણ આયત પર નોંધ લખો, અને જ્યાં અટક્યા ત્યાંથી આગળ વાંચો
• દુઆએ કુમૈલ ગુજરાતી અનુવાદ સાથે - કોઈ દુઆ ન મળી? એપમાં અનુવાદની વિનંતી કરો

4.0 માં નવું
• નવી ડિઝાઇન, લાઇટ અને ડાર્ક બંનેમાં
• આખી એપ ગુજરાતી, ઉર્દૂ, ફારસી અને અરબીમાં
• મારા આંકડા: રોજનો સિલસિલો, ઝિક્ર, આયતો અને અદા કરેલી કઝા
• હિજરી મહિના તમારા શહેરમાં ચાંદ દેખાવાના આધારે

દરરોજ
• આજની દુઆઓ અને ઝિયારત, અને આજની હદીસ
• હિજરી કેલેન્ડર, દરેક મહિનાના પ્રસંગો સાથે
• તસ્બીહ, રકાતની ગણતરી અને કઝા નમાઝનો હિસાબ
• હજારથી વધુ પુસ્તકોની લાઇબ્રેરી (અંગ્રેજીમાં)
• હોમ સ્ક્રીન વિજેટ્સ
• Wear OS ઘડિયાળ માટે એપ: ઘડિયાળ પર નમાઝના સમય, હિજરી કેલેન્ડર અને તસ્બીહ, નમાઝના સમયની ટાઇલ (Tile), અને ઘડિયાળના ડાયલ પર આગલી નમાઝ, હિજરી તારીખ અને તસ્બીહની ગણતરી માટે કોમ્પ્લિકેશન્સ (Complications)

મફત, જાહેરાત વગર. કોઈ લખાણમાં ભૂલ દેખાઈ? તેને પસંદ કરીને જણાવો.
```

**Release notes**: the What's New above.

### Screenshot captions

| Slide | Caption | Callouts |
| --- | --- | --- |
| 01 | નમાઝના સમય, દુઆઓ અને કુરઆન એક જ એપમાં | - |
| 02 | દરેક દુઆ વાંચો અને સમજો | અરબી + ગુજરાતી અનુવાદ / લાઇન બુકમાર્ક કરો / ઑટો-સ્ક્રોલ |
| 03 | હવે ગુજરાતી, ઉર્દૂ, ફારસી અને અરબીમાં | - |
| 04 | કુરઆન, તમારા પોતાના ખત્મ સાથે | ગુજરાતી અનુવાદ / કોઈ પણ આયત પર નોંધ / દરેક ખત્મનો હિસાબ |
| 05 | દુઆઓ સાંભળો, અથવા આખી પ્લેલિસ્ટ | - |
| 06 | રોજની તિલાવત ચાલુ રાખો | રોજનો સિલસિલો / ઝિક્ર, આયતો, કઝા |
| 07 | હિજરી તારીખો તમારા શહેરના ચાંદથી | ઇસ્લામી પ્રસંગો / નમાઝના સમય |
| 08 | કિબલા, તસ્બીહ અને કઝાનો હિસાબ | - |
| 09 | ઝિયારતે આશૂરા અને સેંકડો દુઆઓ | સેંકડો દુઆઓ અને ઝિયારતો / અનુવાદ નથી મળ્યો? |

## French - Français (release notes only)

Both stores have a French page (fr-FR), written in their consoles; only its
notes for each release are kept here.

### App Store

**What's New**
```
Shia Companion 4.5 :
• Suivi des a‘mal : les actes recommandés de Rajab, de Sha’aban, des nuits du Qadr et d’autres jours, à cocher
• Apprendre la prière : les cinq prières, étape par étape, en photos, et les ablutions
• Diaporama : un verset à la fois, en plein écran, dans les langues de votre choix
• Recherche par nom dans toutes les écritures
• Qibla selon votre position exacte
• Rites funéraires, aqîqa, Nad-e-Ali, récitations des douas de Ramadan
• Hadith du jour et événements en français
```

### Google Play

**Release notes**: the What's New above.

## Next release (4.6.0): draft

The Ziyarat Guide's point for the What's New of both stores, in the words of
the app's own note (`whatsNew149ZiyaratGuide`), reviewed in each language. At
release, move it into each language's What's New and release notes above, with
whatever else ships. Google Play allows 500 characters for the whole note.

**English** (196)
```
• Ziyarat Guide: the shrines of Madinah, Iraq, Iran and Damascus, city by city, with what to recite at each, who is buried there, and maps whose tombs and gates you can tap. Find it in All features.
```

**Arabic** (177)
```
• دليل الزيارة: مراقد المدينة المنورة والعراق وإيران ودمشق، مدينةً مدينةً، مع ما يُقرأ عند كل منها، ومن دُفن فيها، وخرائط يمكنك الضغط على أضرحتها وأبوابها. تجده في «جميع الميزات».
```

**Urdu** (185)
```
• زیارت گائیڈ: مدینہ، عراق، ایران اور دمشق کے روضے شہر بہ شہر، ہر جگہ کیا پڑھنا ہے، وہاں کون مدفون ہیں، اور نقشے جن میں مزاروں اور دروازوں پر ٹیپ کیا جا سکتا ہے۔ یہ «تمام سہولیات» میں ہے۔
```

**Persian (Google Play only)** (217)
```
• راهنمای زیارت: حرم‌های مدینه، عراق، ایران و دمشق، شهر به شهر، همراه با آنچه در هر حرم می‌خوانید، نام کسانی که آنجا مدفون‌اند، و نقشه‌هایی که می‌توانید روی آرامگاه‌ها و درب‌هایشان بزنید. آن را در «همهٔ امکانات» ببینید.
```

**Gujarati** (186)
```
• ઝિયારત માર્ગદર્શિકા: મદીના, ઇરાક, ઈરાન અને દમાસ્કસના રોઝા, શહેર પ્રમાણે. દરેક જગ્યાએ શું પઢવું, ત્યાં કોણ દફન છે, અને નકશા જેમાં મઝારો અને દરવાજા પર ટૅપ કરી શકાય. તે «બધી સુવિધાઓ»માં છે.
```

**French** (273)
```
• Guide des ziyarats : les sanctuaires de Médine, d’Irak, d’Iran et de Damas, ville par ville, avec ce qu’il faut réciter dans chacun, les personnes qui y sont inhumées et des plans dont vous pouvez toucher les tombeaux et les entrées. Il se trouve dans Toutes les fonctions.
```
