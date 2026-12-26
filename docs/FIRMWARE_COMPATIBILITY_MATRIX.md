# مصفوفة توافق Firmware — PS5 14.xx

**النطاق:** `main` عند `d1efdec5f424f1528f13cb1add4a96512c794271` (2026-10-31)، لا يشمل `develop`.
**القراءة العامة:** يدعم المستودع/يوثق الاختبار على 13.00 فقط؛ لا يثبت أي صف أدناه التشغيل على 14.23. لا تعني قابلية النقل الظاهرية توافقًا على الجهاز.

| المجال | موضع التنفيذ الأساسي | دليل خط الأساس الحالي | ما نعرفه عن 14.23 | الحالة | أثر الفشل | تحقق آمن مقترح |
|---|---|---|---|---|---|---|
| بدء التطبيق وtitle mounting | `app/src/main.cpp::main`; `app/tools/build.sh`; `README.md` | تطبيق PS5 أصلي وحاوية/عنوان مخصصان؛ البناء يذكر التحقق من ثوابت الحاوية على 6.02 و12.70، والوثائق تصف 13.00 فقط | Sony تسجل إصدار 14.23 مع ملاحظة إصلاحات أمنية عامة، بلا عقد تحميل أو API منشور [1] | **غير متحقق؛ خطر مرتفع** | قد لا يبدأ العنوان أو قد يرفضه مسار التشغيل | فحص metadata محليًا ثم اختبار بدء مسجل على جهاز اختبار بعد موافقة مستقلة وتوثيق مسار تشغيله |
| System API وSDK | `tools/deps.sh`; `app/tools/setup-native-dependencies.sh`; `app/src/platform/ps5/sce_module.cpp::core_dlsym` | كلا سكربتي الاعتماد يثبت Payload SDK v0.42؛ توجد استدعاءات/حل رموز من وحدات النظام [2–4] | الملاحظات العامة اللاحقة تصل إلى 14.20/14.22 بحسب الإصدارات التي فُحصت، ولا تذكر 14.23 [2] | **حاجز SDK موثق؛ الكسر غير مثبت** | عدم بناء أو ربط الرموز أو اختلاف السلوك | قارن وثائق SDK الرسمية وسجل الرموز؛ لا تحدّث pin قبل مراجعة، ثم build معزول على host |
| دورة حياة core بالخلفية | `app/src/discord/client.cpp::start_core`; `src/main.c::main`, `core_quit`, `claim_instance` | core مستقل يبدأه التطبيق، ويتطلب ELF loader حسب وثائق التشغيل [5–6] | لا يوجد اختبار تشغيل/إيقاف على 14.23 منشور | **غير متحقق؛ خطر مرتفع** | فشل إطلاق core أو توقفه أو بقاء عملية معلقة | اختبار launch/quit/relaunch وتبادل health signal بعد التحقق من loader، مع سجلات ودون تغيير صلاحيات النظام |
| ELF والتوافق التنفيذي | `app/tooling/native/sce_module_writer.cpp::write_executable`; `app/tools/build.sh` | أداة مخصصة لصياغة ELF/بيانات العنوان؛ تحقق الثوابت في build.sh يذكر 6.02 و12.70 فقط [7] | لا يوجد تقرير توافق ELF/حاوية منشور لـ14.23 | **غير متحقق؛ خطر مرتفع** | رفض الملف أو تعطل مبكر | تحليل ELF والmetadata محليًا بأدوات host، ثم اختبار محدود على جهاز مخصص بعد اجتياز بوابة الأمان |
| الشبكات وTLS | `src/tls.c::tls_global_init`, `resolve_all`, `tls_connect`, `tls_read`, `tls_write_all` | منطق TLS والاتصال ضمن core ويستخدم مكتبات عامة مع تكامل resolver/مقابس | لا توجد وثيقة فرق شبكة PS5 في 14.23 ضمن المصادر العامة التي فُحصت | **المنطق مرشح للنقل؛ الواجهة غير متحققة** | DNS/TLS/اتصال WebSocket قد يفشل أو ينقطع | اختبارات مضيف على DNS/TLS ثم اختبار جهاز على خدمة تجريبية وشهادات صحيحة؛ لا تستخدم رموز دخول حقيقية |
| مصادقة Discord والجلسات | `src/main.c::login`, `read_token`; `src/web.c::signed_in`; `app/src/discord/client.cpp::Client::start` | إدارة الدخول والجلسة جزء من core مع واجهة تطبيق | لا دليل فرق 14.23؛ تكامل واجهة الجهاز لم يُختبر | **جزئيًا قابل للنقل؛ غير متحقق** | فشل إكمال الدخول أو قراءة/حفظ الرمز أو تجدد الجلسة | حساب اختباري، تحقق من حالات الدخول والخروج وتجدد الجلسة وحذف الأسرار بعد الاختبار |
| الصوت وvoice | `app/src/platform/ps5/voice_audio.cpp::VoiceAudio::mic_run`, `link_run`; `app/src/audio/output.cpp::AudioOutput::open` | واجهات صوت أصلية ومسار نقل voice؛ لا يوجد اختبار 14.xx في المشروع | لا يوجد فرق API موثق ولا اختبار صوت 14.23 | **غير متحقق؛ خطر مرتفع للميزة** | قد يعمل النص دون التقاط/إخراج صوت | اختبر الميكروفون والإخراج وفتح/إغلاق الموارد كلًا منفصلًا، ثم محادثة اختبار بعد ثبوت الشبكة |
| UI والتوجيه/التحكم | `app/src/main.cpp::main`; `display_egl.cpp::Display::open`; `pad.cpp::Pad::open/read`; `ime.cpp::Ime::open/poll` | واجهة مشتركة مع backend عرض وإدخال وIME خاص بـPS5 | لا توجد نتيجة 14.23 منشورة | **منطق الواجهة محمول جزئيًا؛ backend غير متحقق** | شاشة سوداء، إدخال مفقود، أو تعطل إدخال النص | تحقق من فتح العرض والدقة، ثم أزرار أساسية وIME/تنقل دون اختبار جميع الميزات دفعة واحدة |
| الإشعارات والعمل بالخلفية | `src/notify.c::notify_system`; `src/main.c::app_alert`; `app/src/discord/client.cpp::Client::set_front` | إشعارات وحالة foreground/background متصلة بتكامل النظام | لا توجد مصفوفة lifecycle عامة لـ14.23 | **غير متحقق؛ أثر متوسط/مرتفع** | إشعارات لا تظهر أو core يتوقف عند تبديل الحالة | اختبار أحداث foreground/background وإعادة فتح التطبيق، ثم الإشعارات دون افتراض استمرار التطبيق بالخلفية |
| تحديث التطبيق والتراجع | `src/update.c::try_release`, `update_apply`, `restore`, `go_back` | يوجد تنزيل/تبديل/استعادة لإصدارات **التطبيق** [8] | صلاحيات ومسارات الملفات واستمرارية الاستعادة على 14.23 غير مثبتة؛ هذا ليس تحديثًا أو تراجعًا لبرمجية النظام | **المنطق موجود؛ تشغيل المنصة غير متحقق** | تعذر تحديث التطبيق أو استعادته بعد فشل | اختبر حزمًا تجريبية وهمية/معزولة، وفشل التنزيل والتبديل؛ لا تغير firmware ولا تنفذ downgrade |

## تفسير العلامات

- **موثق/مؤكد:** حقيقة مباشرة في المصدر أو سجل رسمي، مثل إصدار SDK المثبت أو قيد الوثائق على 13.00.
- **غير متحقق/مشتبه:** خطر استدلالي بسبب اعتماد على واجهة PS5 دون اختبار 14.23؛ ليس ادعاءً بحدوث تعارض مؤكد.
- **مرشح للنقل:** أجزاء تعتمد على بروتوكولات أو مكتبات عامة، لكن لا يثبت نجاح بناء/تشغيل النظام الكامل.

## الخلاصة

لا يوجد صف يملك دليلًا إيجابيًا على 14.23. القيود الأكثر إلحاحًا هي سلسلة بدء العنوان وELF/core، ثم SDK/واجهات النظام؛ بعد إثباتها تصبح الشبكة والمصادقة والصوت والعرض والتحكم اختبارات منفصلة. فحوص CI الحالية تعمل على Ubuntu وتنفذ `make deps` و`make test`، ولذلك لا تثبت واجهات console أو بدء التطبيق على firmware [9].

## المراجع

1. [Sony — معلومات تحديثات نظام PS5](https://www.playstation.com/en-us/support/hardware/ps5/system-software-info/)
2. [PS5 Payload SDK — الإصدارات](https://github.com/ps5-payload-dev/sdk/releases)
3. [المستودع — tools/deps.sh](https://github.com/Booskazed/ps5-discord/blob/main/tools/deps.sh)
4. [المستودع — app/tools/setup-native-dependencies.sh](https://github.com/Booskazed/ps5-discord/blob/main/app/tools/setup-native-dependencies.sh)
5. [المستودع — README.md](https://github.com/Booskazed/ps5-discord/blob/main/README.md)
6. [المستودع — TROUBLESHOOTING.md](https://github.com/Booskazed/ps5-discord/blob/main/TROUBLESHOOTING.md)
7. [المستودع — أداة إنشاء ELF الأصلية وملف البناء](https://github.com/Booskazed/ps5-discord/tree/main/app/tooling/native)
8. [المستودع — src/update.c](https://github.com/Booskazed/ps5-discord/blob/main/src/update.c)
9. [المستودع — CI](https://github.com/Booskazed/ps5-discord/blob/main/.github/workflows/test.yml)
