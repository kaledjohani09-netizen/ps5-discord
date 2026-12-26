# تدقيق توافق PS5 Firmware 14.xx — تركيز 14.23

**الحالة:** تدقيق مكتبي أولي؛ لا يثبت التوافق ولا يغيّر إعلاناته.
**تاريخ المراجعة:** 2026-12-26.
**النتيجة المختصرة:** لا يوجد في الأدلة التي فُحصت ما يثبت تشغيل `ps5-discord` على 14.23. دعم هذه النسخة ممكن نظريًا إذا أمكن توفير سلسلة تشغيل وأدوات وواجهات مناسبة، لكنه غير مثبت، ولا يصح وصفه حاليًا بأنه مدعوم.

## النطاق والمنهج

انصب التدقيق على الفرع الافتراضي `main` من المستودع `Booskazed/ps5-discord` عند الالتزام `d1efdec5f424f1528f13cb1add4a96512c794271` بتاريخ 2026-10-31. يحتوي هذا الفرع على 883 ملفًا متتبعًا. لا يشمل هذا التقرير فرع `develop`؛ ففي وقت الفحص كان `main` متقدمًا عليه بستة التزامات ومتأخرًا عنه بـ539 التزامًا. لذلك لا ينبغي تفسير النتائج على أنها حكم على محتوى `develop` أو دمج محتواه ضمن هذا التدقيق دون تصريح.

قُرئت وثائق المشروع الأساسية، ومسارات البناء والاعتمادات وواجهات PS5 ذات الصلة وملفات الاختبار وCI، وأُجري بحث عن القيود وأسماء ملفات firmware/profile/compatibility. لم يظهر ملف تعريف firmware مستقل على `main`. هذا فحص وثائقي وشيفري فقط: لم يُشغّل بناء أو اختبار، ولم تُشغّل أي ثنائيات على جهاز PS5، ولم تتغير أي ملفات مصدر أو تصريحات توافق.

## خلاصة الأدلة

وثائق المشروع تجعل 13.00 خط الأساس المعروف: `README.md` يعلن الاستهداف لـ13.00 ويحذر من تثبيت/تشغيل 14.00 فأعلى، و`TROUBLESHOOTING.md` يقول إن الاختبار كان على 13.00 فقط، و`ROADMAP.md` يربط الدمج إلى `main` باختبار جهاز على 13.00 [4–6]. هذا دليل واضح على غياب دعم معلن لـ14.xx، وليس برهانًا على استحالة التوافق.

كل من `tools/deps.sh` و`app/tools/setup-native-dependencies.sh` يثبت PS5 Payload SDK v0.42 مع التحقق من SHA-256 [7–8]. ملاحظات v0.42 تذكر دعمًا حتى 13.60؛ وتذكر ملاحظات إصدارات عامة لاحقة 14.00/14.10 ثم 14.20/14.22، لكن لا تذكر 14.23 في الإصدارات التي فُحصت [2]. هذا يجعل SDK المثبت في المشروع حاجزًا واضحًا للتحقق، ولا يثبت أن تغيير SDK وحده يكفي.

`app/tools/build.sh` يصرح بأن ثوابت الحاوية/محمّل العنوان الأصلي تم التحقق منها على 6.02 و12.70 فقط؛ وللتطبيق الإعلامي يوجد قيد مستقل لحجم جدول صفحات الذاكرة [9]. لا تُعد هذه القياسات إثباتًا لتوافق 13.00 أو 14.23. مسار إنشاء ELF الأصلي موجود في `app/tooling/native/sce_module_writer.cpp::write_executable`، كما يستخدم التطبيق `app/src/platform/ps5/sce_module.cpp::core_dlsym` لحل بعض الرموز من core. لا توجد نتيجة اختبار منشورة في المستودع تثبت قبول الحاوية أو ELF أو دقة الرموز على 14.23 [10–11].

تسجل Sony الإصدار `26.07-14.23.00` وتصف التغيير بعبارة عامة هي إصلاحات أمنية لبرمجيات النظام؛ صفحة الإصدارات العامة لا تشرح تغييرات ABI/API أو SDK أو تحميل التطبيقات [1]. عدم وجود تفاصيل عامة لا يعني عدم حدوث تغييرات مؤثرة، ولا يسمح باستنتاج توافق ثنائي من تطابق أرقام الإصدارات.

## تقييم الجدوى

**هل دعم 14.23 ممكن تقنيًا؟** لا يمكن حسم ذلك من المواد العامة المتاحة. لا يظهر في التصميم ما يجعل كل المنطق مستحيل النقل: بروتوكولات Discord ومعالجة JSON وطبقات TLS/الشبكة وبعض منطق الواجهة مكتوبة في مكونات عامة نسبيًا. لكن تشغيل المنتج على الجهاز يعتمد على سلسلة خارج تلك الطبقات: تحميل العنوان/الحاوية، قبول ELF وتشغيل core، واستمرار واجهات النظام للعرض والإدخال والصوت والمستخدم والإشعارات والملفات. تلك الطبقات غير مثبتة على 14.23. لذا الحكم الدقيق هو **ممكن مبدئيًا، غير متحقق، ولا توجد مطالبة دعم صالحة حاليًا**.

## سجل المخاطر الأولي

| المجال والدليل في المصدر | السلوك المعروف | وضع فرق 14.xx | الأثر المحتمل والتوصية القابلة للاختبار |
|---|---|---|---|
| بدء التطبيق والعنوان: `app/src/main.cpp::main`, `app/src/discord/client.cpp::start_core`, `app/tools/build.sh` [4,9] | تشغيل تطبيق أصلي يبدأ core منفصلًا؛ قيود الحاوية/المحمّل موثقة على إصدارات أقدم فقط، ووثائق المشروع تصف 13.00 خط أساس | **مشتبه/غير محسوم**؛ لا يوجد دليل منشور يصف واجهة التحميل في 14.23 | قد لا يبدأ العنوان أو قد يفشل إطلاق core. اختبر بدءًا متدرجًا على بيئة مخصصة بعد تحقق سلسلة التحميل، وسجل نتيجة واضحة قبل اختبار الميزات. |
| SDK وواجهات النظام: `app/src/platform/ps5/sce_module.cpp::core_dlsym`, `app/tooling/native/sce_module_writer.cpp::write_executable`, `tools/deps.sh` [2,7,10–11] | اعتماد مثبت على Payload SDK v0.42؛ توجد واجهات نظام وروابط محملة ديناميكيًا | **حاجز مثبت في الاعتمادات؛ كسر 14.23 غير مثبت** | قد يفشل الربط أو حل الرموز أو استدعاء واجهة. قارن SDK المثبت بمرشح عام يذكر 14.23 صراحة، ثم نفّذ تدقيقًا ثابتًا للرموز/الربط واختبار بناء معزولًا دون تغيير إعلان التوافق. |
| دورة core: `src/main.c::main`, `core_quit`, `claim_instance`; `app/src/discord/client.cpp::start_core` [4–5] | core مستقل يُطلق عبر ELF loader؛ وثائق الاستكشاف تصف متطلبات العنوان/المحمّل | **مشتبه/غير محسوم** | قد يُرفض ELF أو يتوقف core أو لا يُغلق نظيفًا. اختبر بدء/إيقاف/إعادة فتح core مع سجلات وعزل دورة الحياة، بعد إثبات مسار التشغيل. |
| ELF والحاوية: `app/tooling/native/sce_module_writer.cpp::write_executable`, `app/tools/build.sh` [9–10] | منشئ مخصص للحاوية/ELF؛ تحقق الثوابت يقتصر حسب السكربت على 6.02 و12.70 | **غياب تحقق موثق**، وليس فشلًا مثبتًا | تعطل التحميل أو خطأ في بيانات الملف التنفيذي. اختبر بنية ELF والبيانات الوصفية محليًا، ثم على جهاز اختبار فقط بعد موافقة مستقلة؛ لا تخترع offsets أو تعدل الثوابت بناءً على التخمين. |
| الشبكة وTLS: `src/tls.c::tls_global_init`, `resolve_all`, `tls_connect`, `tls_read`, `tls_write_all` [12] | طبقة TLS/اتصال ومحلل أسماء ضمن core؛ تدفق HTTP/WebSocket جزء كبير منه عام | **قابلية النقل مرجحة للكود، واجهات النظام غير متحققة على 14.23** | قد يفشل DNS أو إنشاء المقابس أو الثقة بالشهادة أو إعادة الاتصال. افصل اختبار host عن اختبار PS5، ثم تحقق من DNS/TLS/WebSocket على شبكة اختبار دون بيانات اعتماد حقيقية. |
| المصادقة والجلسات: `src/main.c::login`, `read_token`; `src/web.c::signed_in`; `app/src/discord/client.cpp::Client::start` [12–13] | إدارة رمز دخول وطلبات/جلسة Discord، مع مسار متصل بتطبيق PS5 | **لا دليل على فرق 14.23؛ جزء التطبيق غير متحقق** | قد تتعطل القراءة الآمنة للرمز أو انتقال حالة الدخول/الاقتران رغم سلامة البروتوكول. اختبر تسجيل الدخول التجريبي وتخزين الجلسة ومسحها دون كشف الرموز أو استخدام حساب أساسي. |
| الصوت والصوت المحادثي: `app/src/platform/ps5/voice_audio.cpp::VoiceAudio::mic_run`, `link_run`; `app/src/audio/output.cpp::AudioOutput::open` [14] | مسار إدخال/إخراج صوت أصلي مع اعتماد على واجهات الجهاز؛ البروتوكول منفصل جزئيًا | **مشتبه/غير محسوم** | قد يعمل Discord النصي بينما يفشل الميكروفون/السماعة/voice. اختبر فتح الجهاز، الالتقاط، الإخراج، إيقاف الموارد وإعادة فتحها كلٌّ على حدة. |
| العرض والتحكم والواجهة: `app/src/platform/ps5/display_egl.cpp::Display::open`, `app/src/platform/ps5/pad.cpp::Pad::open/read`, `app/src/platform/ps5/ime.cpp::Ime::open/poll`, `app/src/main.cpp::main` [15] | طبقة واجهة مشتركة فوق عرض وإدخال أصليين؛ المكونات العامة لا تثبت عمل ربط النظام | **مشتبه/غير محسوم** | شاشة سوداء أو دقة غير مناسبة أو فشل يد التحكم/لوحة الإدخال. ابدأ بقياس العرض، ثم إدخال أساسي، ثم IME والتنقل، مع تسجيل أحداث الفشل. |
| الإشعارات والعمل الخلفي: `src/notify.c::notify_system`, `app/src/discord/client.cpp::Client::set_front`, `src/main.c::app_alert` [16] | إشعارات وحالة foreground/core تعتمد جزئيًا على التكامل مع النظام | **مشتبه/غير محسوم** | قد تصل الأحداث دون إشعار، أو يتوقف core عند تبدل الحالة. اختبر دورة foreground/background والإشعارات بعد اختبار بدء التطبيق. |
| التحديث والتراجع: `src/update.c::try_release`, `restore`, `go_back`, `update_apply` [17] | يوجد تحديث/استعادة **للتطبيق** بملفات وسجل حالة؛ هذا ليس آلية تراجع لبرمجية PS5 نفسها | **سلوك التطبيق موجود؛ صلاحيات ومسارات الملفات على 14.23 غير متحققة** | احتمال فشل التبديل أو الاستعادة بعد الإغلاق. اختبر حالات تحديث تطبيق تجريبية وفساد التنزيل في بيئة معزولة، ولا تنفذ تحديثًا للنظام أو downgrade. |

لا يوجد في هذا السجل أي تعارض مُثبت سببه تغيير محدد في 14.23؛ لا توفر ملاحظات Sony العامة هذه التفاصيل. الحالات الموسومة «مشتبه» هي نقاط تحقق لازمة بسبب الاعتماد على واجهات الجهاز وغياب اختبار firmware، وليست ادعاءً بوجود كسر فعلي.

## أصغر خطوة تالية آمنة

بعد موافقتك على مرحلة التنفيذ، أصغر خطوة مفيدة هي **تحقق host/static معزول**: الاحتفاظ بفرع المصدر والتصريحات كما هي، مراجعة نسخة SDK عامة لا تدعي أكثر من سجلها، إجراء فحوص ELF/metadata واختبارات المضيف وإنتاج قائمة رموز/اعتمادات موثقة. لا يتضمن ذلك نشر إصدار أو تثبيتًا أو تشغيلًا على جهازك. لا يبدأ اختبار الجهاز إلا بموافقة منفصلة وبوجود وسيلة تشغيل موثقة وبيئة اختبار مخصصة؛ ولا تُختبر ثنائية غير متحققة على جهاز المستخدم.

## المراجع

1. [Sony — معلومات تحديثات برمجيات نظام PS5](https://www.playstation.com/en-us/support/hardware/ps5/system-software-info/)
2. [PS5 Payload SDK — سجل الإصدارات](https://github.com/ps5-payload-dev/sdk/releases) و[الإصدار v0.42](https://github.com/ps5-payload-dev/sdk/releases/tag/v0.42)
3. [PS5 Payload SDK — README](https://github.com/ps5-payload-dev/sdk)
4. [المستودع — README.md على main](https://github.com/Booskazed/ps5-discord/blob/main/README.md)
5. [المستودع — TROUBLESHOOTING.md على main](https://github.com/Booskazed/ps5-discord/blob/main/TROUBLESHOOTING.md)
6. [المستودع — ROADMAP.md على main](https://github.com/Booskazed/ps5-discord/blob/main/ROADMAP.md)
7. [المستودع — tools/deps.sh](https://github.com/Booskazed/ps5-discord/blob/main/tools/deps.sh)
8. [المستودع — app/tools/setup-native-dependencies.sh](https://github.com/Booskazed/ps5-discord/blob/main/app/tools/setup-native-dependencies.sh)
9. [المستودع — app/tools/build.sh](https://github.com/Booskazed/ps5-discord/blob/main/app/tools/build.sh)
10. [المستودع — app/tooling/native/sce_module_writer.cpp](https://github.com/Booskazed/ps5-discord/blob/main/app/tooling/native/sce_module_writer.cpp)
11. [المستودع — app/src/platform/ps5/sce_module.cpp](https://github.com/Booskazed/ps5-discord/blob/main/app/src/platform/ps5/sce_module.cpp)
12. [المستودع — src/tls.c](https://github.com/Booskazed/ps5-discord/blob/main/src/tls.c)
13. [المستودع — src/main.c وsrc/web.c](https://github.com/Booskazed/ps5-discord/tree/main/src)
14. [المستودع — app/src/platform/ps5/voice_audio.cpp وapp/src/audio/output.cpp](https://github.com/Booskazed/ps5-discord/tree/main/app/src)
15. [المستودع — app/src/platform/ps5/display_egl.cpp وpad.cpp وime.cpp](https://github.com/Booskazed/ps5-discord/tree/main/app/src/platform/ps5)
16. [المستودع — src/notify.c](https://github.com/Booskazed/ps5-discord/blob/main/src/notify.c)
17. [المستودع — src/update.c](https://github.com/Booskazed/ps5-discord/blob/main/src/update.c)
18. [المستودع — CI](https://github.com/Booskazed/ps5-discord/blob/main/.github/workflows/test.yml)
