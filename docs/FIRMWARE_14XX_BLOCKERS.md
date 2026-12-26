# عوائق توافق PS5 14.xx

**الحالة:** عوائق تحقق، وليست كلها أعطالًا مؤكدة. لا يوجد دليل يثبت أن التطبيق يعمل على 14.23.
**النطاق:** `main` عند `d1efdec5f424f1528f13cb1add4a96512c794271` فقط؛ لا يشمل `develop`، الذي كان متباعدًا بـ539 التزامًا عن `main` وقت الفحص.

## العوائق ذات الأولوية

| الأولوية | العائق | دليل المشروع/المصدر | الحالة والأثر | ما الذي يزيل العائق؟ |
|---|---|---|---|---|
| حرج | لا يوجد إثبات لسلسلة بدء التطبيق وtitle mounting أو ELF loader على 14.23 | `README.md`, `TROUBLESHOOTING.md`, `app/src/discord/client.cpp::start_core`, `app/tooling/native/sce_module_writer.cpp::write_executable` [1–4] | وثائق المشروع تصف 13.00 فقط ومتطلبات العنوان/المحمّل. قد يمنع ذلك تشغيل التطبيق أو core قبل الوصول إلى ميزات Discord. لا نملك توثيقًا عامًا يقرر الفشل على 14.23. | توثيق مصدر عام لمسار تشغيل صالح للإصدار المستهدف، ثم اختبار بدء مضبوط على جهاز اختبار بعد موافقة منفصلة؛ لا تشغيل ثنائية غير متحققة. |
| عالٍ | الاعتماد المثبت قديم بالنسبة إلى نطاق 14.xx المراد | `tools/deps.sh` و`app/tools/setup-native-dependencies.sh` يثبتان Payload SDK v0.42 [5–7] | ملاحظات v0.42 تذكر 13.60؛ إصدارات لاحقة تشير إلى 14.20/14.22 دون 14.23 في سجل الإصدارات الذي فُحص [8]. لا يثبت هذا أن v0.42 يفشل، لكنه لا يمنح أساسًا موثقًا لدعم 14.23. | تحديد SDK رسمي يذكر 14.23 على نحو صريح، والتحقق من hashes وتوافق toolchain ثم بناء معزول. إذا لم يوجد، تبقى نتيجة الاختبار «غير متحقق». |
| عالٍ | تحقق ملفات العنوان/الحاوية محدود وغير كافٍ | `app/tools/build.sh`; `app/tooling/native/sce_module_writer.cpp::write_executable` [3–4] | السكربت يذكر تحققًا من ثوابت الحاوية/المحمّل على 6.02 و12.70 فقط؛ لا يوجد ما يثبتها لـ14.23. | تحليل ELF/metadata واختبارات host، ثم اختبار قبول وتشغيل على بيئة مخصصة ومصرح بها؛ عدم تخمين offsets أو تغيير ثوابت. |
| عالٍ | ربط النظام وحل الرموز غير مثبت على 14.23 | `app/src/platform/ps5/sce_module.cpp::core_dlsym`; وحدات PS5 أخرى تستعمل واجهات أصلية [9] | تغير/غياب واجهة أو رمز قد يمنع العرض أو الإدخال أو المستخدم أو الصوت؛ لا يوجد تقرير API diff عام ضمن الأدلة التي فُحصت. | حصر الرموز والواجهات مع توثيق SDK رسمي، ثم اختبار كل واجهة على حدة. لا تُفترض تواقيع غير موثقة. |
| عالٍ | دورة حياة core تعتمد على تشغيل خارجي/محمّل وعلى سلوك التطبيق في الواجهة الأمامية والخلفية | `src/main.c::main`, `core_quit`, `claim_instance`; `app/src/discord/client.cpp::start_core`, `Client::set_front` [2,10] | بدء/إيقاف/استمرار core على 14.23 غير مختبر. | قياس بدء/إيقاف/إعادة تشغيل وتبديل foreground مع تسجيل حالة core على جهاز اختبار، بعد بوابة الإقلاع. |
| متوسط | الصوت والميكروفون واجهتان خاصتان بالجهاز | `app/src/platform/ps5/voice_audio.cpp::VoiceAudio::mic_run/link_run`; `app/src/audio/output.cpp::AudioOutput::open` [11] | الوظيفة قد تتأثر حتى لو نجحت الشبكة والرسائل؛ لا دليل 14.23. | مصفوفة اختبار صوت منفصلة تشمل فتح/التقاط/إخراج/تحرير الموارد، ثم voice تكاملي. |
| متوسط | العرض، يد التحكم وIME غير مختبرة | `app/src/platform/ps5/display_egl.cpp::Display::open`; `pad.cpp::Pad::open/read`; `ime.cpp::Ime::open/poll` [12] | خطر شاشة سوداء أو فشل إدخال؛ لا يوجد تقرير توافق 14.23. | اختبارات عرض/أزرار/نص مستقلة، مع تسجيل حالات الفشل وإعادة المحاولة. |
| متوسط | الشبكة والمصادقة المحمولة جزئيًا فقط | `src/tls.c::tls_connect`, `resolve_all`; `src/main.c::login/read_token`; `src/web.c::signed_in` [13–14] | مكتبات/بروتوكولات عامة تقلل مخاطر النقل، لكن sockets/resolver والتخزين والتكامل مع التطبيق لا تزال غير مثبتة. | اختبار host ثم endpoint اختباري على الجهاز، دون أسرار فعلية؛ تحقق DNS/TLS/session expiry/logout. |
| متوسط | الإشعارات وقيود الخلفية قد تختلف في التشغيل | `src/notify.c::notify_system`; `src/main.c::app_alert`; `Client::set_front` [10,15] | يمكن أن يعمل core دون إشعار أو يتوقف عند تبديل الحالة؛ لا دليل 14.23. | سيناريوهات foreground/background وإشعار وإعادة تشغيل منفصلة. |
| منخفض/متوسط | التحديث/استعادة التطبيق قد تعتمد على صلاحيات ومسارات ملفات خاصة بالبيئة | `src/update.c::try_release`, `update_apply`, `restore`, `go_back` [16] | هذا تحديث للتطبيق، لا تراجع لبرمجية النظام. سلوك المسارات/الإغلاق غير مثبت على 14.23. | اختبار حزم اصطناعية ومسار الاستعادة في بيئة معزولة، دون نشر أو تغيير firmware. |

## ما يبدو محمولًا، وما لا يزال غير مثبت

المرشح للنقل هو منطق بروتوكول Discord وJSON وبعض إدارة البيانات وTLS/HTTP؛ مصدره في core ومكتبات عامة. «محمول» هنا وصف لبنية الكود، وليس إعلانًا عن نجاحه على PS5. أما بدء التطبيق، ELF/container، الرموز الديناميكية، العرض/الإدخال، الصوت والإشعارات، ودورة core فتتصل مباشرة بواجهات PS5 أو بيئة التشغيل؛ وهذه هي نقاط الحظر العملية قبل ميزات المنتج.

## ما ينقص لإزالة المخاطر

1. مرجع رسمي أو موثوق يثبت حدود دعم SDK/loader لـ14.23 تحديدًا؛ سجل Sony العام لا يصف تغييرات ABI/API [8,17].
2. فحص ثابت كامل وموثق للرموز والاعتمادات والخصائص المرتبطة بالـfirmware، بما فيها الأجزاء التي تُحمّل ديناميكيًا.
3. سجل بناء reproducible باستخدام بيئة وSDK محددين، دون تعديل pin أو تصريحات التوافق في هذه المرحلة.
4. نتائج بدء التطبيق وcore ثم اختبارات الشبكة/المصادقة وواجهات العرض والتحكم والصوت والإشعارات على جهاز اختبار مناسب، بموافقة منفصلة.
5. تغطية صريحة لنسخة 14.23؛ النجاح على 14.20 أو 14.22 لا يثبت 14.23، ونجاح نسخة واحدة لا يثبت سلسلة 14.xx كاملة.

## ما لا ينبغي فعله الآن

لا تغيّر إعلان التوافق، ولا تحذف تحذيرات firmware أو فحوص السلامة، ولا تخمّن offsets أو واجهات، ولا ترفع إصدارًا، ولا تثبت تحديثًا أو downgrade، ولا تشغّل ملفًا تنفيذيًا غير متحقق على جهاز المستخدم. تُعرض النتائج أولًا وتُطلب موافقة قبل أي تعديل مصدرّي أو اختبار جهاز.

## المراجع

1. [المستودع — README.md](https://github.com/Booskazed/ps5-discord/blob/main/README.md)
2. [المستودع — TROUBLESHOOTING.md](https://github.com/Booskazed/ps5-discord/blob/main/TROUBLESHOOTING.md)
3. [المستودع — app/tools/build.sh](https://github.com/Booskazed/ps5-discord/blob/main/app/tools/build.sh)
4. [المستودع — sce_module_writer.cpp](https://github.com/Booskazed/ps5-discord/blob/main/app/tooling/native/sce_module_writer.cpp)
5. [المستودع — tools/deps.sh](https://github.com/Booskazed/ps5-discord/blob/main/tools/deps.sh)
6. [المستودع — app/tools/setup-native-dependencies.sh](https://github.com/Booskazed/ps5-discord/blob/main/app/tools/setup-native-dependencies.sh)
7. [PS5 Payload SDK — v0.42](https://github.com/ps5-payload-dev/sdk/releases/tag/v0.42)
8. [PS5 Payload SDK — سجل الإصدارات](https://github.com/ps5-payload-dev/sdk/releases)؛ [Sony — سجل تحديثات PS5](https://www.playstation.com/en-us/support/hardware/ps5/system-software-info/)
9. [المستودع — app/src/platform/ps5/sce_module.cpp](https://github.com/Booskazed/ps5-discord/blob/main/app/src/platform/ps5/sce_module.cpp)
10. [المستودع — app/src/discord/client.cpp](https://github.com/Booskazed/ps5-discord/blob/main/app/src/discord/client.cpp)
11. [المستودع — الصوت](https://github.com/Booskazed/ps5-discord/tree/main/app/src/platform/ps5)
12. [المستودع — العرض ويد التحكم وIME](https://github.com/Booskazed/ps5-discord/tree/main/app/src/platform/ps5)
13. [المستودع — src/tls.c](https://github.com/Booskazed/ps5-discord/blob/main/src/tls.c)
14. [المستودع — src/main.c وsrc/web.c](https://github.com/Booskazed/ps5-discord/tree/main/src)
15. [المستودع — src/notify.c](https://github.com/Booskazed/ps5-discord/blob/main/src/notify.c)
16. [المستودع — src/update.c](https://github.com/Booskazed/ps5-discord/blob/main/src/update.c)
17. [Sony — دليل تحديث برمجيات PS5](https://www.playstation.com/en-us/support/hardware/ps5/system-software/)
