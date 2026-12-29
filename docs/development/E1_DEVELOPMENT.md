# تطوير E1

**المكوّن:** E1 — Page & Canvas  
**الفرع:** `development/e1`  
**نقطة الانطلاق:** تشغيل 1967 — commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`  
**الحالة:** فحص خط الأساس وحصر فجوات E1 أُنجزا مبدئياً؛ لم يبدأ تعديل الكود بعد. هذه وثيقة عمل حيّة تسجل الموجود والفجوات وما نُفّذ فعلياً.

## طريقة العمل

- نعدّل الكود مباشرةً، ثم نسجل هنا ما نُفّذ فعلياً.
- نفحص العقود القائمة في الكود قبل إضافة أي عقد أو تغييره.
- نحدد عقود E1 مع كل محرك ونظام بحسب الحاجة، ونترك ما لم يُحسم مفتوحاً.
- عند الانتقال إلى مكوّن آخر، نطوّر العقود المشتركة معه ونحدّث E1 عند الحاجة.
- لا نسجل أي تعديل أو اختبار على أنه منجز قبل تنفيذه والتحقق منه.

## سجل العمل

| التاريخ | العمل | الملفات المتأثرة | النتيجة |
|---|---|---|---|
| 2026-12-28 | فحص قراءة فقط لخط أساس E1 في تشغيل 1967 | ملفات E1 المبينة في قسم جرد الكود | اكتمل الفحص الأولي؛ لا تغييرات برمجية ولا تشغيل اختبارات في هذه الجولة |
| 2026-12-28 | مراجعة عقد G02 وتثبيت حدود ما يمكن استنتاجه من هندسة 1967 وسجل التدقيق | `exam_document.dart`، `exam_editor_page.dart`، مسارات PDF، سجل التدقيق الوظيفي | سُجلت الثوابت التصميمية والقرارات المفتوحة وقواعد توافق Schema v1؛ لا تغييرات برمجية ولا اختبارات |
| 2026-12-28 | تتبع إنشاء العناصر وتسلسل الإحداثيات وعرضها واستيراد PDF في تشغيل 1967 | `exam_document.dart`، `exam_editor_page.dart`، `exam_paper_template.dart`، `purple_exam_template_painter.dart`، اختبارات نموذج المستند | حُسم التفسير الفعلي لإحداثيات Schema v1 على مستوى فضاء الصفحة القديم؛ بقيت الوحدة الرسمية المستقبلية والدقة العددية مفتوحتين؛ قراءة فقط دون تشغيل اختبارات |
| 2026-12-29 | اعتماد NOON Page Point (NPP) كوحدة مرجعية للإصدارات الجديدة وتوحيد صياغة عقد G02 بعد الاعتماد | `E1_DEVELOPMENT.md` | تم توثيق الاعتماد وإزالة العبارات الشرطية السابقة؛ Schema v1 محفوظ دون تحويل؛ G02 ما تزال مفتوحة للتحقق والترحيل |
| 2026-12-29 | استكمال التصميم الهندسي لعقد G02: فضاء الصفحة وفضاء العرض والتحويل الأمامي/العكسي وحدود mapping | `E1_DEVELOPMENT.md`، `exam_editor_page.dart` في Run 1967 | صيغ عقد هندسي framework-independent؛ مراجعة مصدرية فقط، دون تعديل كود أو تشغيل اختبارات |

## جرد E1 في تشغيل 1967

### 1. مركز التنفيذ الحالي

الملف المحوري هو `lib/features/editor/exam_editor_page.dart`، ويبلغ 2169 سطراً. يجمع حالياً إدارة حالة المستند والصفحات، بناء مساحة الرسم، عرض العناصر، تحرير الأسئلة، إعدادات الورقة، التكبير، الحفظ، استيراد PDF وتصديره والطباعة.

هذا يعني أن E1 موجود فعلياً ويعمل، لكنه ليس وحدة مستقلة مفصولة عن مسؤوليات المحركات والأنظمة الأخرى. كثير من مسؤوليات E2–E7 وS1–S5 متداخلة حالياً في هذا الملف.

### 2. نموذج الصفحة والإحداثيات

الموجود في `lib/models/exam_document.dart`:

- `ExamDocument`: هوية المستند وعنوانه ومادته وتاريخ إنشائه وإصدار المخطط والصف والصفحات وإعدادات الورقة ولغة الامتحان ونوعه وشهر الاختبار.
- `ExamPage`: العرض والارتفاع، وعلامة `isImportedPdf`، وقائمة العناصر.
- `ExamElement`: الهوية والنوع والموقع والحجم والمحتوى وحجم الخط والتنسيق والمحاذاة وتسميات جانبي السؤال وهوية مجموعة السؤال وترتيب الجزء وعدد الأجزاء.
- تظهر في خط الأساس قيم افتراضية 595 × 842 وتُستخدم في مسارات العرض الحالية، لكن لا يُعد ذلك وحده قراراً معمارياً مثبتاً بأن وحدة الصفحة المرجعية هي PDF points أو أن جميع الصفحات A4. وحدة القياس وأصل الإحداثيات واتجاه المحاور ما تزال قرارات مفتوحة وفق سجل التدقيق.
- النماذج توفر `toMap()` و`fromMap()` لحفظ واسترجاع البنية.

ملاحظة: أبعاد `ExamPage.width/height` محفوظة في النموذج، لكن لوحة المحرر نفسها مبنية حالياً على 595 × 842 ثابتة؛ لم يظهر أن أبعاد الصفحة المخزنة تتحكم في أبعاد العرض.

### 3. تركيب لوحة الصفحة والرسم

الدالة `_buildPaperCanvas()` في `exam_editor_page.dart` تبني صفحة من طبقات متراكبة:

1. مساحة بيضاء بإطار وظل.
2. علامة مائية اختيارية.
3. قالب الورقة الثابت عبر `ExamPaperTemplate`، ما لم تكن الصفحة مستوردة من PDF.
4. لوحتا جانبي السؤال عبر `QuestionSidePanels`، ما لم تكن الصفحة مستوردة من PDF.
5. عناصر الصفحة موضوعة بإحداثياتها وأحجامها بعد ضربها في مقياس العرض.

العناصر المعروضة حالياً بحسب `type`:

- `text`: نص عادي.
- `question`: نص سؤال مع قياس وموضع وتسميات جانبية خاصة.
- `image`: صورة من مسار ملف محلي.
- `pdf_background`: صورة خلفية صفحة PDF.
- `math`: صيغة عبر `flutter_math`.
- `chemistry`: معادلة من بيانات JSON.
- `matrix`: مصفوفة من صفوف وأعمدة وخلايا.
- `geometry`: أشكال مرسومة من بيانات JSON عبر `CustomPainter`.

هناك عرض لهذه الأنواع داخل E1، لكن وجود العرض لا يعني أن المحرك المتخصص المقابل مفصول أو أن عقده مكتمل.

### 4. القالب الثابت للورقة

الملفات:

- `lib/widgets/exam_paper_template.dart`
- `lib/widgets/purple_exam_template_painter.dart`
- `lib/widgets/exam_grade_grid.dart`

القالب يُرسم برمجياً، ولا يعتمد على صورة خلفية كاملة. `PurpleExamTemplatePainter` يرسم الإطار الخارجي، أقسام الترويسة، شريط اسم الطالب، شبكة الدرجات، شريط التعليمات، مساحة الأسئلة والتذييل. الإحداثيات مضبوطة على 595 × 842، واللون البنفسجي الأساسي `#A93DCA`.

طبقة النص `_TemplateTextLayer` تضع النصوص داخل مناطق محددة، وتشمل:

- خمسة أسطر للجهة التعليمية والمدرسة.
- عنوان الامتحان والصف والمادة والتاريخ والزمن.
- اسم الطالب في الصفحة الأولى.
- تسميات شريط التعليمات.
- عناوين شبكة الدرجات وقيمها والمجاميع.
- اسم مدير المدرسة واسم المعلم ورسالة التذييل.

توجد معالجة لتطويل بعض النصوص العربية بالكشيدة وقياس النصوص لتناسب المساحات.

شبكة الدرجات 9 أعمدة × 3 صفوف (27 خلية)، وترتيب الخلايا المنطقي من اليمين إلى اليسار. الحساب الحالي يخصص ستة أسئلة لكل صفحة، وبحد أقصى 18 سؤالاً عبر ثلاث صفحات. تُحسب درجات الصفحة والمجموع الكلي، وتوجد معالجة توافقية للدرجات القديمة المخزنة في `questionGrades`.

### 5. إدارة الصفحات والعرض

الموجود في `exam_editor_page.dart`:

- يبدأ المستند بقائمة صفحات من النموذج، والصفحة النشطة محددة بـ `_pageIndex`.
- تبويبات للتنقل بين الصفحات.
- إضافة صفحة وحذف الصفحة الحالية بعد تأكيد.
- لا يسمح بحذف آخر صفحة.
- الحد الأقصى المطبق في المحرر ثلاث صفحات.
- شريط إدارة الصفحات قابل للفتح والإغلاق.
- عرض عادي ملائم لعرض الشاشة مع تمرير رأسي.
- وضع تكبير مستقل يستخدم `InteractiveViewer` و`TransformationController`، بحد أقصى للتكبير 4×، مع حساب الملاءمة وإعادة التوسيط عند تغيير الصفحة أو أبعاد نافذة العرض.
- وضع التكبير يخفي أشرطة النظام ويعيدها عند الخروج.

لم يظهر في واجهة E1 الحالية إجراء لترتيب الصفحات أو نسخ صفحة.

### 6. التفاعل مع عناصر اللوحة

العناصر موضوعة داخل `Positioned` وملفوفة بـ `GestureDetector`، لكن هذا الـ `GestureDetector` لا يحتوي حالياً على معالجات نقر أو سحب أو تحديد. لذلك لم يظهر في هذه النسخة تفاعل مباشر على العنصر لتحريكه أو تغيير حجمه أو تحديده.

تحرير الأسئلة يتم من شاشة إدارة الأسئلة، وليس بالنقر على السؤال داخل اللوحة. كما لم يظهر في واجهة المحرر الحالية مسار إضافة وتحرير متكامل للنصوص والصور والرياضيات والهندسة والكيمياء والمصفوفات.

### 7. الأسئلة وتدفقها بين الصفحات

الملفات ذات الصلة:

- `lib/features/editor/exam_editor_page.dart`
- `lib/features/editor/question_layout.dart`
- `lib/features/editor/question_side_panels.dart`
- `lib/features/editor/exam_management_pages.dart`

السلوك الموجود:

- الأسئلة من النوع `question`، ولها قياس نصي خاص.
- عرض السؤال 475 نقطة تقريباً، ويبدأ نطاق الأسئلة عند Y=265.5 وينتهي عند Y=770.737، مع فجوة 18 نقطة.
- القياس يعتمد على اتجاه اللغة، وحجم الخط، والوزن، والميل، وارتفاع التسميات الجانبية.
- السؤال الطويل يمكن أن يُخزن كأجزاء متعددة، لكل جزء `id`، مع `questionGroupId` مشترك و`segmentIndex` و`segmentCount`.
- إعادة بناء الأسئلة تعيد توزيعها على الصفحات مع الإبقاء على العناصر غير التابعة للأسئلة.
- عند تجاوز مساحة الجزء ينتقل إلى الصفحة التالية، ولا يُسمح بتجاوز ثلاث صفحات.
- يوجد تحرير وحذف وإعادة ترتيب للأسئلة المنطقية من شاشة الإدارة.
- الترقيم يستمر عبر الصفحات، ويُخفى رقم السؤال في صفحة استمرار السؤال.
- لكل سؤال لوحتان جانبيتان مستقلتان: رقم السؤال والدرجة، مع حدود وفواصل مرسومة ومقاسة.
- تُحوّل الدرجات إلى صياغة عربية أو إنجليزية للعرض، وتُحسب المجاميع من القيم الرقمية.

### 8. إعدادات الورقة والشعار والعلامة المائية

تُحفظ الإعدادات في `ExamSheetSettings`، وتشمل الترويسة والصف والمادة والتاريخ والعنوان والفصل والسنة والتعليمات والزمن وتسميات الدرجات وأسماء المدير والمعلم ومسار الشعار وخيارات الشعار الافتراضي والعلامة المائية وشفافيتها وحجمها.

واجهة الإعدادات في `ExamSheetSettingsPage` تسمح بتعديل الترويسة والتاريخ والزمن وتسميات مربعات السؤال والدرجة والشعار والعلامة المائية والتوقيعات والتذييل.

الشعار الافتراضي هو `assets/images/school_logo_noon.png`، ويمكن اختيار شعار من المعرض ونسخه إلى مجلد التطبيق الخاص. الشعار والعلامة المائية يستخدمان مصدر الصورة نفسه، مع إمكانية إظهار الشعار الافتراضي أو الشعار المخصص.

### 9. الأصول والملفات

`lib/data/app_storage.dart` يحدد مجلدات التطبيق الدائمة للأصول والعلامة التجارية وملفات PDF الأصلية وصور صفحات PDF والأصول المستعادة، إضافة إلى مجلد مؤقت منفصل.

E1 يتعامل حالياً مع مسارات الملفات مباشرةً في عناصر الصور والخلفيات والشعار. هذا ارتباط قائم مع E6 وS3، ويحتاج تحديد ملكية الأصل ومعرّفه ودورة حياته عند تطوير العقود المشتركة.

### 10. الحفظ والاستيراد والتصدير

الحفظ الحالي:

- `_save()` يحفظ المستند كاملاً عبر `ExamDatabase.instance.save()`.
- توجد مؤشرات `_dirty` و`_saving` و`_saveQueued` لمعالجة الحفظ الجاري وطلب حفظ إضافي.
- التغييرات الأساسية تستدعي الحفظ الهادئ، وفقدان التركيز عن حقول العنوان والمادة يحفظ البيانات الوصفية.
- `dispose()` يتخلص من وحدات التحكم ولا ينفذ حفظاً.
- لا يطبق `ExamEditorPage` حالياً `WidgetsBindingObserver` لمراقبة انتقال التطبيق إلى الخلفية.

استيراد PDF:

- يحتفظ التطبيق بنسخة من ملف PDF الأصلي.
- يحاول أولاً استعادة مشروع NOON القابل للتحرير من مرفق JSON داخل PDF، مع إعادة استخراج الصور والشعار المضمنين.
- عند عدم وجود المشروع المضمن، يستخرج النص الرقمي ويحوّله إلى عناصر نصية، ويرسم الصفحة كخلفية صورة مع تغطية مواضع النص المستخرج لإبقائه قابلاً للتحرير.
- لا يوجد OCR في هذا المسار؛ الصفحات التي لا تحتوي نصاً رقمياً تحفظ كخلفية مرئية.
- يطبق الاستيراد حد الصفحات الثلاث ويضبط الصفحة المستوردة على 595 × 842.
- الصفحات المستوردة تتجاوز القالب الثابت ولوحات الأسئلة.

تصدير PDF والطباعة:

- يلتقط كل صفحة من اللوحة بعد رسمها، بمعدل مستهدف يقارب 2480 بكسل عرضاً (نحو 300 DPI).
- يضيف الصورة الناتجة إلى صفحة PDF بحجم A4؛ أي إن المخرج المرئي Raster وليس عناصر PDF متجهية مستقلة.
- يرفق JSON للمشروع القابل للتحرير، مع تضمين ملفات الصور والخلفيات والشعار بترميز Base64.
- الطباعة ترسل بايتات PDF إلى خدمة الطباعة، والتصدير يتيح اختيار مكان حفظ الملف.

هذه الوظائف موجودة في ملف المحرر، لكن ملكية PDF/Print النهائية تقع ضمن S5، والحفظ ضمن S3.

### 11. الأدوات المتخصصة الموجودة ومدى اتصالها بـ E1

يوجد ملف `lib/features/editor/exam_tools_page.dart` لأدوات الرياضيات والكيمياء والهندسة والمصفوفات. ويعرّف `ExamToolResult` ويعيد بيانات متخصصة أو صورة ملتقطة من معاينة الأداة.

لكن `ExamEditorPage` في نقطة الأساس لا يستورد `ExamToolsPage` ولا يظهر أنه يستدعيه. لذلك الأدوات موجودة في المستودع، وعرض بعض أنواع عناصرها موجود في E1، لكن مسار الربط بين واجهة الأداة وإضافة العنصر إلى صفحة المستند غير مثبت في هذا المسار.

### 12. اختبارات E1 الحالية

الاختبارات ذات الصلة التي ظهرت في شجرة 1967:

- `test/widget_test.dart`: عرض المحرر والقالب والشعار، إعدادات الترويسة، التعليمات، التذييل، لوحات السؤال، وبعض شاشات الإدارة.
- `test/exam_document_test.dart` و`test/models/exam_document_test.dart`: تسلسل المستند والصفحات والعناصر والإعدادات، الصفحات المستوردة، استمرار السؤال، ومرفق مشروع PDF.
- `test/exam_grade_grid_test.dart`: سعة شبكة الدرجات وترتيبها وحساب المجاميع وترحيل القيم القديمة.
- `test/question_layout_test.dart`: قياس ارتفاع السؤال واتجاه الإنجليزية والتنسيق.
- `test/question_side_panels_test.dart`: ترقيم الأسئلة والدرجات وقياس اللوحات واستمرار السؤال بين الصفحات.

لم تُشغّل الاختبارات في جولة الفحص هذه؛ هذا جرد لمصادر الاختبار فقط.

## عقود E1 مع بقية المكونات

الجدول التالي يسجل الموجود المرصود، ولا يحكم باكتمال أي عقد. تُحسم التفاصيل أثناء تطوير كل مكوّن.

| المكوّن | الموجود حالياً عند حد E1 | ما يحتاج الحسم أو التطوير |
|---|---|---|
| E2 — Text | عناصر `text` و`question` تحمل المحتوى والموقع والحجم والخط والمحاذاة؛ E1 يقيس ويعرض النص | عقد النص المنظم، القياس، الالتفاف، الاتجاه، التحقق، وحدود ملكية E2 مقابل E1 |
| E3 — Mathematics & Matrix | E1 يعرض `math` عبر LaTeX و`matrix` عبر JSON للصفوف والأعمدة والخلايا | عقد بيانات الرياضيات والمصفوفة، التحقق، القياس، العرض، والتحرير |
| E4 — Geometry | عنصر `geometry` يحمل JSON فيه `canvas_width` و`canvas_height` و`shapes`; E1 يرسم الأشكال | عقد الشكل والإحداثيات والتحجيم والتحقق والتحرير |
| E5 — Chemistry | عنصر `chemistry` يحمل JSON للمتفاعلات والنواتج والمعاملات والسهم؛ E1 يعرض المعادلة | عقد المعادلة الكيميائية ودلالاتها والتحقق والقياس والعرض |
| E6 — Assets | صور وخلفيات وشعار بمسارات ملفات محلية، وتضمينها في PDF والنسخ الاحتياطي | عقد AssetId والمرجع والملكية ودورة الحياة والفقد والاستعادة، بدلاً من الاعتماد الضمني على المسارات |
| E7 — Exam & Question | `question` وحقول الهوية والتجزئة والتسميات الجانبية وإدارة الأسئلة والدرجات | عقد الهوية المنطقية للسؤال والأجزاء والترتيب والدرجات وملكية دلالات السؤال |
| S1 — Document Core | نماذج المستند والصفحة والعنصر، وتعديلات مباشرة على قوائم الصفحات والعناصر | سلطة قبول/رفض مركزية، قواعد صحة المستند، وحدود التعديل المقبول؛ غير موجودة كسلطة موحدة مثبتة هنا |
| S2 — Command & History | عمليات تعديل مباشرة داخل حالة المحرر ثم حفظ؛ لا يظهر سجل أوامر موحد | عقد الأوامر والنتائج والتراجع والإعادة والنشر |
| S3 — Persistence | حفظ المستند كاملاً في SQLite عبر `ExamDatabase.save()` واسترجاعه عبر `all()` | الإصدارات والتعارضات والنتائج الدائمة وحفظ الأصول وضمانات دورة الحياة |
| S4 — Page Flow | إعادة توزيع الأسئلة بين الصفحات وحد أقصى ثلاث صفحات وقواعد قياس ثابتة داخل المحرر | فصل قواعد التدفق عن E1، وعقد السعة والقياس والاستمرار وإعادة التدفق |
| S5 — PDF & Print | التقاط اللوحة وتكوين PDF وإرفاق المشروع القابل للتحرير والطباعة | عقد الحالة المقبولة والأصول المحلولة ودقة التصدير والتمثيل المتجهي/الصوري ونتائج الطباعة |

## نقاط فنية تستحق المعالجة أثناء التطوير

هذه ملاحظات من الكود وليست قرارات تنفيذية مسبقة:

1. `ExamEditorPage` يجمع عدداً كبيراً من المسؤوليات في ملف واحد؛ يجب فصل المسؤوليات عند لمسها عملياً دون إعادة هيكلة شاملة لمجرد التنظيم.
2. اللوحة تعرض عناصر متعددة الأنواع، لكن GestureDetector لا يفعّل تحديد العنصر أو تحريكه أو تغيير حجمه.
3. أدوات `ExamToolsPage` غير موصولة ظاهرياً بمسار المحرر في نقطة الأساس.
4. أبعاد الصفحة من النموذج لا تتحكم حالياً في أبعاد اللوحة؛ العرض ثابت على A4.
5. حفظ التغييرات يعتمد على استدعاءات صريحة والحفظ عند فقدان تركيز حقول البيانات الوصفية؛ لا يوجد حفظ عند `dispose` أو مراقبة دورة حياة التطبيق.
6. الصور والخلفيات والشعار تعتمد على مسارات ملفات محلية؛ عقد E6 ودورة حياة الملفات غير ظاهرة كواجهة موحدة في E1.
7. تصدير PDF يلتقط اللوحة كصورة؛ يجب الحفاظ على هذا السلوك الحالي أثناء أي تطوير حتى يُتخذ قرار واعٍ بشأن بديله.
8. حدود الصفحة وسعة الأسئلة ومقاييس القالب موزعة على عدة ملفات وثوابت؛ يلزم تثبيت مصدر الحقيقة لهذه القيم عند تطوير Page Flow والقالب.

## قرارات أثناء العمل

لا توجد قرارات تنفيذية جديدة حتى الآن. لا تُسجّل المقترحات غير المعتمدة كقرارات.

## الأعمال المتبقية

- مراجعة نقاط P1–P8 المفتوحة عند ظهور الحاجة إليها أثناء تطوير العقود أو التنفيذ؛ لا تحسم مسبقاً.
- تحديد أول جزء من E1 للتطوير بعد مراجعة هذا الحصر، ثم تسجيل التعديل والاختبار الفعليين هنا.

# حصر فجوات E1 مقارنة بالمعمارية V5 ووثيقة التدقيق

**تاريخ الحصر:** 2026-12-28  
**المراجع الحاكمة:**  
- docs/architecture/NOON_MASTER_ARCHITECTURE_V5_INDEPENDENT_SOURCE.md — §4.1 وحدود الملكية في §§5–7 و§15.
- docs/architecture/PHASE-2_ENGINES_AND_SHARED_SYSTEMS_FUNCTIONAL_AUDIT_REGISTER.md — §§4.1–4.8.3.

**نطاق المقارنة:** كود تشغيل 1967 عند commit 217a9cb4169d6d64522e8ecfdbcd16417408a039 فقط. لا تُحتسب نماذج PoC أو ملفات اختبارات تجريبية على فروع أخرى على أنها تنفيذ إنتاجي في 1967.

الحالات:
- **غير موجود في مسار الإنتاج المفحوص:** لم يظهر تنفيذ فعلي في مسار المحرر الإنتاجي.
- **جزئي:** توجد بداية أو آلية قريبة، لكنها لا تحقق معيار التدقيق.
- **موجود:** يوجد تنفيذ في النطاق المفحوص، ولا يعني ذلك وحده اكتمال القبول أو التكامل.

## A. فجوات المستوى الأول — Minimum E1

| ID | المطلوب من E1 | ما وجدناه في 1967 | الفجوة المتبقية |
|---|---|---|---|
| E1-G01 | مساحة عمل صفحة محدودة وحدود حتمية | صفحة A4 مرئية وثابتة مع عناصر موضوعة | جزئي: لا يوجد تعريف مستقل مكتمل لمساحة العمل ومشهد الصفحة وحدودها بوصفها عقداً قابلاً للاختبار |
| E1-G02 | هندسة صفحة محلية مستقلة عن الجهاز والشاشة | قيم x/y/width/height محفوظة والعرض يضربها في مقياس | جزئي: وحدة القياس والأصل واتجاه المحاور والدقة غير محسومة كعقد، والعرض ثابت A4 ولا يعتمد على أبعاد ExamPage |
| E1-G03 | تحويل إحداثيات الصفحة إلى العرض والعكس | ضرب مباشر في مقياس العرض | غير موجود كخدمة/عقد تحويل كامل: لا تحويل أمامي وعكسي موحد ولا round-trip ولا تغطية لتغيرات الكاميرا |
| E1-G04 | كاميرا مساحة العمل: zoom وpan وcenter وreset وbounds | وضع تكبير يستخدم InteractiveViewer وحد تكبير 4× مع ملاءمة/إعادة توسيط | جزئي: تكبير عرض أساسي، وليس كاميرا E1 مكتملة؛ لا تحكم موحد مثبت في pan/center/reset/bounds ولا حالة كاميرا مستقلة |
| E1-G05 | Focal Zoom حول نقطة يحددها المستخدم | لم يظهر تكبير بؤري يحافظ على نقطة الارتكاز | غير موجود |
| E1-G06 | تحويل موضع المؤشر إلى إحداثيات الصفحة | لا يظهر مسار تحويل مؤشر موحد | غير موجود كعقد إنتاجي مثبت |
| E1-G07 | Hit Testing مع تداخل العناصر وترتيب الرسم | العناصر مرسومة في Stack/Positioned | غير موجود: لا تحديد العنصر الواقع تحت المؤشر وفق حدوده وقواعد التداخل وz-order |
| E1-G08 | تحديد عنصر واحد وإلغاء التحديد | لا توجد حالة selected-element ولا callbacks مرتبطة بعناصر اللوحة | غير موجود |
| E1-G09 | توجيه التفاعل إلى المالك الصحيح | لا يوجد Interaction Router أو Arbitration ظاهر | غير موجود: لا قواعد تمنع تعارض سحب اللوحة مع تحرير النص أو تفاعلات المحركات |
| E1-G10 | تحريك العنصر عبر preview مؤقت ثم commit واحد | الإحداثيات تعرض فقط؛ لا توجد drag callbacks في GestureDetector الخاص بالعناصر | غير موجود |
| E1-G11 | تغيير حجم العنصر مع احترام قيود نوعه | لا توجد مقابض أو مسار resize عام في لوحة E1 | غير موجود |
| E1-G12 | رسم المشهد مع فصل محتوى الصفحة عن طبقات المحرر | خلفية وقالب وعلامة مائية وعناصر مرسومة | جزئي: لا توجد طبقة مستقلة مثبتة لحدود التحديد ومقابض التحويل وغيرها من overlays |
| E1-G13 | تقديم تغييرات E1 إلى سلطة التغيير والمستند المشتركة | تعديلات مباشرة عبر setState على حالة المحرر | غير موجود: لا مسار تغيير موحد عبر Command & History وDocument Core |
| E1-G14 | Commit / Cancel للتفاعل | لا يوجد تفاعل move/resize عام كي يملك دورة commit/cancel | غير موجود: لا ضمان أن الإلغاء يزيل preview دون mutation أو أن gesture تنتج تغييراً منطقياً واحداً |
| E1-G15 | عرض وتنقل متعدد الصفحات مع عزل هوية وإحداثيات كل صفحة | تبويبات، إضافة وحذف، وحد أقصى ثلاث صفحات | جزئي: يوجد تنقل وإدارة محدودة، لكن لا يوجد مشهد متعدد الصفحات أو سياسة إدارة مشهد أوسع، ولا دليل كافٍ على عزل إحداثيات المشهد. المقصود هنا إدارة الصفحات والمشهد متعدد الصفحات، وليس إظهار/إخفاء العناصر الفردية؛ فهذه تغطيها E1-G49 |
| E1-G16 | حدود الصفحة وقيم هندسية صالحة | صفحة ثابتة A4 وقيم محفوظة | جزئي: لا سياسة موحدة ظاهرة للإحداثيات السالبة وخارج الصفحة والقيم غير المنتهية، ولا قبول مرتبط بعقد Document Core |

## B. فجوات المستوى الثاني — Full E1 Foundation

هذه قدرات المستوى الثاني كما صنفتها وثيقة التدقيق؛ لا تُخلط مع متطلبات المستوى الأول.

| ID | القدرة المطلوبة | الموجود في 1967 | الفجوة |
|---|---|---|---|
| E1-G17 | Multi-selection بهويات مستقرة | لا يوجد تحديد عناصر | غير موجود |
| E1-G18 | Marquee Selection | لا يوجد تحديد بسحب مستطيل | غير موجود، بما في ذلك سياسة الاحتواء مقابل التقاطع |
| E1-G19 | Transform Handles | لا توجد مقابض تحويل | غير موجود |
| E1-G20 | Selection Bounds لمجموعة عناصر | لا توجد حالة تحديد أو حدود تحديد | غير موجود |
| E1-G21 | Alignment إلى الصفحة أو عناصر أخرى | لم يظهر نظام محاذاة عام | غير موجود |
| E1-G22 | Snapping إلى حدود/أدلة الصفحة والعناصر | لم يظهر snapping عام | غير موجود |
| E1-G23 | Alignment Guides | لا توجد أدلة محاذاة تفاعلية | غير موجود |
| E1-G24 | Z-order Operations | ترتيب الرسم يتبع تركيب العناصر الحالي، ولا توجد عمليات مستخدم عامة لتغيير الطبقات | غير موجود كقدرة تحرير؛ سياسة z-order/hit-test غير معرفة |
| E1-G25 | Lock / Unlock | لا توجد حالة قفل عامة تمنع التحويل | غير موجود |
| E1-G26 | Gesture Arbitration مكتمل | لا يوجد موجّه أو تحكيم تفاعلات عام | غير موجود |
| E1-G27 | Camera Bounds | لا توجد حدود كاميرا مستقلة مثبتة | غير موجود/غير مثبت |
| E1-G28 | Repaint Invalidation | يوجد رسم Flutter عادي للقالب والعناصر | جزئي: لا توجد سياسة invalidation طبقية تمنع stale pixels وتحد من إعادة الرسم غير الضرورية |
| E1-G29 | Viewport Culling | لا توجد آلية culling ظاهرة | غير موجود |
| E1-G30 | Multi-page Scene Management | تبويبات لثلاث صفحات | جزئي: لا توجد إدارة مشهد أوسع أو سياسة virtualization للصفحات. لا تعني visibility هنا التحكم في ظهور عنصر منفرد؛ إدارة ظهور العناصر الفردية متطلب مستقل في E1-G49 |
| E1-G31 | Touch Ergonomics | لا توجد مقابض تحويل أو أهداف تفاعل عامة | غير موجود؛ أحجام الأهداف عبر مستويات التكبير غير محددة |
| E1-G32 | Accessibility Alternatives | لا توجد واجهة تحديد/تحويل عامة ببدائل للسحب | غير موجود/غير مثبت |
| E1-G33 | Renderer Separation | القالب والعناصر والـ watermark مرسومة، والتصدير يلتقط اللوحة | جزئي: لا يوجد فصل مكتمل ومثبت بين renderer المحتوى وoverlays المحرر، والتصدير الحالي يعتمد على لقطة المحرر |
| E1-G34 | Cache Invalidation | لم يظهر عقد cache خاص بمشهد E1 | غير موجود/غير مثبت؛ يلزم إبطال المشتقات عند تغير المستند أو الخط أو الأصل أو إعدادات العرض |

## C. قدرات المستوى الثالث — Advanced E1

هذه متطلبات مستقبلية يجب ألا يمنعها تصميم E1، وليست فجوات مستوى أول.

| ID | القدرة المطلوبة | الموجود في 1967 | الفجوة |
|---|---|---|---|
| E1-G35 | Lasso Selection | لا يوجد | غير موجود |
| E1-G36 | Rotation لعناصر تدعم الدوران | لا يوجد تحويل دوران عام | غير موجود |
| E1-G37 | Advanced Group Transform | لا توجد تحويلات مجموعات | غير موجود |
| E1-G38 | Advanced Scene Tools | وظائف متفرقة داخل المحرر وأدوات متخصصة منفصلة | لا يوجد إطار أوضاع أدوات قابل للتوسعة ضمن E1 |
| E1-G39 | Large Scene Optimization | لا توجد أدلة قياس لمشاهد كبيرة | غير موجود/غير مثبت |
| E1-G40 | Advanced Spatial Indexing | لا توجد بنية فهرسة مكانية ظاهرة | غير موجود |
| E1-G41 | Advanced Cache Strategy | لا توجد استراتيجية cache متقدمة مثبتة | غير موجود |
| E1-G42 | Advanced Interaction Modes | لا يوجد نظام أوضاع تفاعل قابل للتوسعة | غير موجود |

## D. فجوات العقود مع المحركات والأنظمة

هذه ليست مسؤوليات ينفذها E1 بدلاً عن الطرف الآخر؛ المطلوب تحديد حدود استهلاكه وتقديمه للتعاقد، مع بقاء صاحب الدلالة هو المكوّن المالك.

| الطرف | ما يجب أن يقدمه/يستهلكه حد E1 | الموجود في 1967 | ما ينقص لتحديد العقد المتبادل |
|---|---|---|---|
| E2 — Text | E1 يستضيف النص ويوفر موضعاً/قيود صفحة وتحويلات مكانية؛ E2 يملك المصدر والتشكيل والقياس والمؤشر وتحديد النص | نصوص وأسئلة مرسومة وقياس سؤال في مسار منفصل | مخرجات قياس typed وحدود النص داخل الصفحة؛ تحويل إحداثيات المؤشر دون تولي caret أو text selection؛ تحكيم gesture بين النص واللوحة؛ اتفاق وحدات قياس النص P7 |
| E3 — Mathematics & Matrix | E1 يستضيف ويضع ويحدد العنصر مكانياً؛ E3 يملك معنى التعبير/المصفوفة والتحرير والقياس والعرض | عرض math وmatrix من payloads | عقد typed لأبعاد/حدود العرض والقيود المكانية وhit target وإرسال التعديل إلى E3؛ لا يستنتج E1 المعنى من الرسم |
| E4 — Geometry | E1 يملك إحداثيات مساحة العمل والتحويل العام؛ E4 يملك معنى الأشكال والإنشاء والهندسة الرياضية | رسم geometry payload عبر CustomPainter وأداة هندسة محلية منفصلة | اتفاق frame/units/angles وmapping؛ E1 لا يملك predicates أو semantics هندسية؛ تحويل عام لا يفسد هندسة E4 (P4/P5) |
| E5 — Chemistry | E1 يستضيف المعادلة ويضعها؛ E5 يملك بنية ودلالات الكيمياء والتحقق والقياس | عرض chemistry payload | عقد حدود العنصر ومخرجات layout/measurement وinteraction routing؛ لا يفسر E1 المتفاعلات أو النواتج |
| E6 — Assets | E1 يستهلك مرجع أصل قابل للحل ويطلب أبعاده/حالته؛ E6 يملك AssetId والهوية والبايتات والملكية ودورة الحياة | مسارات ملفات محلية للصور والخلفيات والشعار، مع تضمين ملفات في PDF | عقد مرجعي قائم على AssetId بدل المسار، وحالات missing/available، الأبعاد/variants، المرجع المشترك والحذف والاستعادة؛ E1 لا يملك lifecycle أو bytes |
| E7 — Exam & Question | E1 يعرض ويحدد ويحرك عناصر السؤال مكانياً؛ E7 يملك Question/Part identity والترتيب والدرجات والرقم والاستمرارية | questionGroupId وsegmentIndex/segmentCount والتسميات الجانبية والترقيم وإدارة الأسئلة | عقد يربط page placement بعناصر السؤال وهويتها وأجزائها دون أن يقرر E1 ترتيب السؤال المنطقي أو درجاته؛ فصل الترقيم/marks عن مساحة العمل؛ ضمان عدم فصل أجزاء السؤال أو فقدها |
| S1 — Document Core | E1 يرسل candidate changes / interaction results عبر المسار المعتمد، وCore وحده يقبل/يرفض حالة المستند | setState وتعديلات مباشرة على عناصر/صفحات ثم حفظ | عقد تغيير candidate، نتيجة قبول/رفض وأسبابها، ربط النتيجة بنفس candidate، وعدم اعتبار preview حالة canonical؛ لا يوجد مسار Core ظاهر |
| S2 — Command & History | E1 يقدم نية التفاعل/نتيجة التحويل المنطقية، والنظام ينسق command وundo/redo | لا يوجد Command موحد في مسار E1 المفحوص | عقد command لبدء/إنهاء/إلغاء gesture، دمج pointer updates في عملية واحدة، هوية العملية ونتائجها وundo/redo دون سجل محلي منافس |
| S3 — Persistence | E1 يطلب حفظ الحالة المقبولة عبر المسار المصرح؛ Persistence يملك الإصدار والحفظ الدائم | _save() يستدعي SQLite مباشرة من المحرر | فصل E1 عن SQLite، عقد save status/dirty state عند الحاجة، ربط الحفظ بالـ accepted snapshot، وعدم مساواة التغيير المرئي بالحفظ الدائم |
| S4 — Page Flow | E1 يعرض الصفحات والتوزيع والمواضع الناتجة؛ Page Flow يقرر pagination/overflow/continuation | إعادة توزيع أسئلة وحدود/سعة/قياسات داخل المحرر | عقد مدخلات page geometry وقيود الصفحة ومخرجات توزيع الصفحات والتحديث/الإبطال، مع إبقاء pagination وcontinuation خارج E1 |
| S5 — PDF & Print | E1 لا يصدر PDF نهائياً؛ يوفر عند الحاجة projection/renderer input أو معاينة، والنظام ينتج المخرج من accepted data وPage Flow | لقطة Raster للوحة داخل المحرر، ثم إنشاء PDF وطباعة | فصل preview/import عن final output؛ عقد صفحة/محتوى مستقل عن screenshot، وربط المخرج بالحالة المقبولة ونتائج Page Flow؛ PDF page mapping يملكه S5 (P8) |

## E. قرارات/نقاط معمارية مفتوحة تؤثر في E1

هذه نقاط معلّقة صراحة في §4.6 من سجل التدقيق، ولا يجوز حسمها بالتخمين أثناء التنفيذ:

| الرمز | المسألة المفتوحة | أثرها على E1 |
|---|---|---|
| P1 | أصل الإحداثيات واتجاه المحاور | يحدد تفسير x/y القديم والتحويلات الجديدة |
| P2 | وحدة الصفحة canonical page unit | يمنع افتراض أن PDF points هي الوحدة النهائية أو إعادة تفسير بيانات Schema v1 |
| P3 | الحفاظ على Legacy schema-v1 دون إعادة تفسير أو تغيير مقياس صامت | يحمي مواقع وأحجام المستندات القديمة |
| P4 | إطار الزاوية الرياضية | يجب أن يستهلك E1 الإطار المعلن من E4 دون إعادة تعريفه |
| P5 | تسلسل/تمثيل الأقواس الهندسية | E1 يستهلك frame/geometry contract الذي يقرره E4 |
| P6 | الدقة العددية والتقريب | لا تقريب للتحويلات الوسيطة؛ الحدود والتقريب النهائي يحتاجان أدلة |
| P7 | تحويل قياسات النص بين E2 وE1 وPDF | يجب توحيد معنى القياس والوحدات دون نقل ملكية قياس النص إلى E1 |
| P8 | ربط صفحة PDF بأبعاد/هندسة المستند | S5 يملك PDF page mapping؛ لا تستمد هندسة التصدير من viewport أو camera |

## F. اختبارات القبول التي لا يغطيها خط أساس 1967 المثبت

اختبارات النموذج والقالب الحالية لا تثبت قبول E1. الفجوات الاختبارية تشمل:

1. forward/inverse coordinate round-trip عبر مقاييس camera وترجماتها.
2. focal zoom عند مركز الصفحة وخارج المركز.
3. إثبات أن pan/zoom لا يغير serialized document geometry.
4. hit testing عند تداخل العناصر ومع قواعد z-order معلنة.
5. move preview ثم commit واحد فقط.
6. cancel أثناء move/resize يعيد الحالة الأصلية دون mutation.
7. احترام resize لقيود نوع العنصر.
8. عدم سرقة gesture من caret/text selection أو أدوات E3/E4/E5.
9. عرض متعدد الصفحات يحافظ على هوية الصفحة وعزل الإحداثيات.
10. حفظ/إعادة فتح يحافظ على المواضع والأحجام المقبولة.
11. حدود الصفحة: قيم سالبة وخارج الحدود وNaN/Infinity وفق سياسة مستند معتمدة.
12. multi-select/marquee/group transform وalignment/snapping/guides.
13. z-order متوافق بين الرسم وhit testing.
14. lock يمنع التحويل مع استمرار سلوك التحديد المسموح.
15. culling لا يخفي محتوى على حواف viewport.
16. invalidation لا يترك pixels قديمة ولا يعيد رسم كل المشهد بلا حاجة.
17. بدائل accessibility للتحديد والتنقل والتحويل دون الاعتماد على السحب وحده.
18. قياسات Android للأداء والذاكرة ومعدل الإطارات على أجهزة ممثلة.
19. Level 3: lasso/rotation/group transform/stress/indexing/cache benchmarks.

## G. ما لا يُعد فجوة E1 ولا ينبغي نقله إليه

لمنع تضخم E1 أو تداخل الملكية:

- تشكيل النص والـ caret وtext selection وقياسات النص: E2.
- معنى الرياضيات والمصفوفات: E3.
- دلالات إنشاء الأشكال والـ geometric predicates: E4.
- دلالات الكيمياء: E5.
- AssetId والبايتات والملكية ودورة حياة الأصول: E6.
- هوية السؤال وترتيبه ودرجاته واستمراريته: E7.
- القبول النهائي للحالة canonical: S1 Document Core.
- تنفيذ الأوامر والتراجع/الإعادة ونشر history: S2 Command & History.
- الإصدارات والحفظ الدائم والتعافي: S3 Persistence.
- pagination وoverflow وcontinuation/reflow: S4 Page Flow.
- PDF النهائي والطباعة والمشاركة: S5 PDF & Print.
- Responsive breakpoints وتخطيط واجهة التطبيق: Shared Presentation Foundations، لا E1.
- لا يجوز أن تغير تغييرات viewport أبعاد الصفحة المنطقية أو pagination.

## H. خلاصة الحصر

- **المستوى الأول:** توجد قاعدة مرئية وإدارة صفحات محدودة وإحداثيات محفوظة، لكن مسار الكاميرا والتحويلات الدقيقة والتحديد والتفاعل العام وربط التغييرات بالسلطة المشتركة غير مكتمل أو غير موجود في إنتاج 1967.
- **المستوى الثاني:** معظم قدرات التحرير المكاني المتقدمة الأساسية غير موجودة في مسار الإنتاج المفحوص.
- **المستوى الثالث:** القدرات المتقدمة غير موجودة، وهي مستقبلية وليست عائقاً لاعتبار مستوى أولي مكتملاً.
- **العقود:** 1967 يملك حقولاً وpayloads واتفاقات ضمنية، لكنه لا يملك العقود المتبادلة المكتملة المطلوبة لحدود E1 مع المحركات والأنظمة.
- **لا يعتمد هذا الحصر على PoC لإثبات الإنتاج.** وثيقة التدقيق تفصل صراحة بين PoC واختبارات الإنتاج.
- **لم يُنفذ أي تعديل برمجي أو اختبار في جولة الحصر هذه.**

هذا الحصر يحدد ما ينقص E1. لا يحدد ترتيب التنفيذ، ولا يحسم نقاط P1–P8، ولا يعلن اعتماد مستويات التدقيق نهائياً؛ تصنيف المستويات في سجل التدقيق ما زال موصوفاً بأنه مقترح وغير مغلق كتعريف قبول نهائي.

---

## 15. Supplemental Requirements Review — Input Lifecycle, Keyboard, Semantics and Touch Targets

**Review purpose:** Record six supplementary requirements that make existing E1 capabilities and acceptance expectations more explicit. They retain traceable IDs (G43–G48), but are not six additional standalone capabilities: each elaborates an existing gap in G01–G42.

**Evidence baseline:** commit `217a9cb4169d6d64522e8ecfdbcd16417408a039` only. This is a source inspection; no code, tests, CI, APK or device behavior was changed or executed.

### 15.1 Verified additional requirements

| ID | Level | Supplementary requirement / acceptance detail | Baseline evidence and relationship to the existing gap |
|---|---|---|---|
| E1-G43 | Level 1 | **Interrupted pointer/gesture lifecycle:** every active interaction must terminate safely on normal completion, recognizer cancellation, pointer cancellation, loss of input ownership, route interruption or relevant lifecycle interruption. A canceled operation must discard transient preview and must not commit a partial document mutation. | `exam_editor_page.dart` contains no canvas pointer lifecycle handler; the element `GestureDetector` at approximately line 1649 has no interaction callbacks. `exam_tools_page.dart` has geometry `onPanStart/onPanUpdate/onPanEnd` around lines 291–292 but no `onPanCancel`. The existing G14 already covers Commit/Cancel. G43 makes the interrupted-input cases and recovery invariant explicit as a supplementary requirement of G14; it is not a separate interaction capability. |
| E1-G44 | Level 2 | **Concurrent pointer and gesture arbitration:** define behavior for multiple active pointers and competing input streams, including the distinction between two-pointer camera gestures and element manipulation. Define which operation owns each pointer, when a gesture may be canceled or handed off, and how simultaneous device input is handled. | E1 uses `InteractiveViewer` for zoom/pan (around line 1433), but no E1-owned policy for concurrent pointers or arbitration between camera and future element-editing gestures was found. G44 elaborates G26 with explicit multi-pointer concurrency and ownership rules; it is not a separate gesture-arbitration capability. This is not evidence that Flutter's existing camera gesture is absent. |
| E1-G45 | Level 2 | **Keyboard-operable workspace:** provide a focusable workspace and defined keyboard operations for reaching/selecting elements, moving or adjusting them, confirming/canceling operations, and invoking equivalent commands where appropriate. Focus must not be trapped or stolen from E2 text editing. | In `exam_editor_page.dart`, the identified `FocusNode` instances are for title/subject metadata; no workspace-level Focus/Shortcuts/Actions or keyboard element-navigation model was found in the inspected E1 files. V5 does not specify keyboard workspace behavior. G45 makes keyboard operation a concrete acceptance dimension under G32; it is not a separate accessibility capability. |
| E1-G46 | Level 2 | **Per-element accessibility semantics:** expose page and hosted elements as individually understandable and navigable semantic items, with meaningful labels/roles/bounds and supported actions; keep selection and transient editor overlays distinguishable from canonical content. | `exam_paper_template.dart` has one aggregate `Semantics` container (around lines 70–100) whose label concatenates template text and question strings around a `CustomPaint`. No individually addressable semantic node per hosted element was found in the inspected E1 rendering path. G46 makes per-element semantic exposure a concrete acceptance dimension under G32; it is not a separate accessibility capability. Existing aggregate page semantics are acknowledged, not ignored. |
| E1-G47 | Level 2 | **Zoom-independent effective interaction targets:** define minimum usable screen-space hit areas for selection and transform handles, independent of the element's page-space geometry and current zoom. Resolve overlap between adjacent handles/targets deterministically. | No transform handles or explicit screen-space target-size policy exist in the inspected E1 baseline. G47 makes zoom-independent effective hit areas a concrete acceptance dimension for G19 and G31; it does not add a separate transform-handle or touch-ergonomics capability. |
| E1-G48 | Level 2 | **Non-drag alternatives for drag operations:** any core operation otherwise requiring a continuous drag should also have an accessible single-pointer alternative where the operation is not inherently spatial (for example select-then-tap destination, nudge controls, or numeric positioning). | The current baseline has no general element-drag editing, so this is a forward requirement, not a claim of a current broken workflow. G48 elaborates G32 by making non-drag alternatives an explicit acceptance dimension; it is not a separate accessibility capability. The WCAG reference remains design guidance, not a native Flutter conformance claim. but does not explicitly require alternatives to dragging. W3C WCAG 2.2 SC 2.5.7 is used as a design reference for this interaction principle; its formal scope is web content and is not asserted here as a native Flutter conformance claim. **Additional explicit requirement.** |

### 15.2 Explicitly not promoted to E1 requirements

- **Stylus pressure, tilt, hover, barrel buttons and eraser behavior:** Flutter exposes device-specific pointer data, but the inspected NOON architecture and E1 audit do not establish these as product requirements. Keep them as optional capabilities pending an explicit product decision; do not make them a Level 1 or Level 2 acceptance blocker by default.
- **A fixed numerical target-size threshold:** W3C publishes 24 CSS-pixel minimum and 44 CSS-pixel enhanced criteria for web content. These values must not be copied mechanically into Flutter logical pixels. E1 must define and test an appropriate screen-space target policy for its supported devices and interaction modes.
- **A separate clipboard/copy-paste engine requirement:** ownership and behavior must be coordinated with E2 and the other content engines; it is not added as an independent E1 gap in this review.

### 15.3 Source and reference traceability

**Repository source inspected**
- Baseline: `217a9cb4169d6d64522e8ecfdbcd16417408a039`.
- `lib/features/editor/exam_editor_page.dart`: workspace focus nodes, `InteractiveViewer`, and element `GestureDetector`.
- `lib/features/editor/exam_tools_page.dart`: geometry pan lifecycle.
- `lib/widgets/exam_paper_template.dart`: aggregate `Semantics` around the custom-painted template/content.
- Governing architecture: `docs/architecture/NOON_MASTER_ARCHITECTURE_V5_INDEPENDENT_SOURCE.md`, especially §4.1 E1 and Shared Presentation Foundations.
- Functional audit: `docs/architecture/PHASE-2_ENGINES_AND_SHARED_SYSTEMS_FUNCTIONAL_AUDIT_REGISTER.md`, especially §§4.1–4.3 and E1 accessibility/gesture requirements.

**External technical references**
- Flutter pointer and gesture lifecycle: https://docs.flutter.dev/ui/interactivity/gestures
- Flutter `GestureDetector.onPanCancel`: https://api.flutter.dev/flutter/widgets/GestureDetector/onPanCancel.html
- Flutter `PointerCancelEvent`: https://api.flutter.dev/flutter/gestures/PointerCancelEvent-class.html
- Flutter `PointerEvent` device and coordinate model: https://api.flutter.dev/flutter/gestures/PointerEvent-class.html
- W3C WCAG 2.2 dragging movements (design reference only; web-content scope): https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html
- W3C WCAG 2.2 target size and concurrent input criteria (web-content scope): https://www.w3.org/TR/WCAG22/

### 15.4 Result of supplemental review

Six supplementary requirements have been retained as E1-G43 through E1-G48 for source traceability and precise acceptance coverage. They do not replace or renumber G01–G42, and they are not counted as six additional standalone capabilities:

- G43 elaborates G14 — Commit / Cancel and safe termination of interrupted interaction (Level 1).
- G44 elaborates G26 — Gesture Arbitration, including concurrent pointers (Level 2).
- G45 elaborates G32 — Accessibility Alternatives through keyboard operation (Level 2).
- G46 elaborates G32 — Accessibility Alternatives through per-element semantics (Level 2).
- G47 elaborates G19 and G31 — Transform Handles and Touch Ergonomics through zoom-independent effective hit areas (Level 2).
- G48 elaborates G32 — Accessibility Alternatives through non-drag operation paths (Level 2).

The original levels are unchanged. Device-specific stylus features remain optional and are not counted as gaps.

This is a documentation-only audit supplement. **No production code was modified, no tests were run, and no implementation or acceptance status is claimed.**



---

## 16. Supplemental Product Requirements — Visibility, Tables and Matching Questions

**Purpose:** Record the approved E1-related features extracted from the three YouTube reference sources, after excluding the six features explicitly rejected by the product owner. This section distinguishes E1 spatial responsibilities from the semantic ownership of other engines and systems. It does not treat every product feature as a new E1 gap.

**Evidence baseline:** production code at Run 1967 commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`, plus the existing E1 gap register G01–G49. This is a documentation update based on source inspection; no implementation or tests are claimed.

### 16.1 E1-G49 — Element Visibility Management

| ID | Level | Requirement | Baseline evidence and disposition |
|---|---|---|---|
| E1-G49 | Level 2 | **Element visibility management:** allow an authorized user to hide and show individual hosted page elements in the editor workspace. Visibility state must be explicit, deterministic, and preserved across save/reopen. Hidden elements must not intercept pointer hit testing or appear as visible editor content. The behavior of hidden elements in PDF export/print, imported-document projections, and other downstream outputs must be governed by an explicit product/document policy rather than inferred from the editor's visual state. | The inspected `ExamElement` model contains identity, type, geometry, content, formatting, and question-fragment fields, but no visibility field. The inspected canvas rendering path does not expose per-element visibility controls. No equivalent per-element visibility state was found in the inspected Run 1967 paths. This requirement is not covered explicitly by G01–G48. **New explicit E1 requirement.** |

**Compatibility and ownership constraints**
- Existing documents that do not contain visibility data must retain the current visible behavior; the default for legacy elements is visible.
- The visibility representation and schema migration/versioning must be agreed with S1 Document Core and S3 Persistence before implementation. E1 must not independently reinterpret legacy document data.
- E1 owns applying visibility to workspace rendering and spatial interaction. The canonical document state and persistence contract remain with S1/S3.
- The effect of hidden elements on PDF/print output is intentionally left as a product/document policy decision coordinated with S5; this audit does not silently equate “hidden in editor” with “excluded from output.”
- Visibility must not delete, detach, reorder, or otherwise mutate the underlying element or its owning question/content.

### 16.2 Table hosting and editing inside questions — integration requirement, not a new standalone E1 gap

**Approved product feature:** create and edit tables, manipulate rows and columns, edit and format cells, and host a table within a question.

**Ownership split**
- **E7 — Exam & Question:** owns the question association, logical table placement within the question's content structure, and question-level semantics/identity.
- **The table/content owner (to be assigned explicitly in the relevant engine contract):** owns the table data model, row/column/cell identity, cell content and formatting semantics. E1 must not invent or own these semantics.
- **E1 — Page & Canvas:** hosts the table as a spatial page item or hosted content surface; provides page placement, bounds, coordinate mapping, selection/hit testing, viewport interaction, and spatial resize/transform behavior only where permitted by the table contract.
- **E2 — Text:** owns text editing behavior inside text-bearing cells when applicable; E1 must not take over caret, shaping, or text selection.
- **S1/S2/S3:** govern accepted document changes, commands/history, and persistence.

**Run 1967 finding**
- The inspected renderer uses Flutter `Table` to display matrix cells for the `matrix` element. This is a display implementation for a mathematical matrix payload, not evidence of a general editable table feature.
- No complete table data model or question-hosted table editing workflow was established in the inspected production paths.
- Therefore, the existing matrix renderer must not be counted as implementation of the approved table feature.

**Existing E1 gap coverage**
- Spatial hosting, element bounds, coordinate mapping, hit testing, selection, gesture routing, preview/commit/cancel, and resize constraints are already represented across G01–G16 and relevant later interaction gaps.
- Do not create duplicate E1 gap IDs for those generic spatial capabilities solely because a table uses them.
- The table's semantic data model and cell editing are integration/ownership work for the owning content engine and E2, not new E1 responsibilities.

### 16.3 Matching question (“صل”) — integration requirement, not a new standalone E1 gap

**Approved product feature:** support a matching question whose items/options can be related through user-created connections.

**Ownership split**
- **E7 — Exam & Question:** owns the matching-question type, item identities, valid relationship model, answer semantics, scoring, and question-level ordering.
- **E1 — Page & Canvas:** hosts the visual items and connection interaction; provides spatial hit testing, pointer/gesture routing, connection preview, cancellation, and rendering of committed connection geometry from the accepted question state.
- **S1 — Document Core:** remains the sole authority that accepts or rejects the resulting candidate document change.
- **S2 — Command & History:** owns the logical command and undo/redo behavior for adding, changing, or removing a connection.
- **S3 — Persistence:** persists the accepted matching-question state through the approved document contract.

**Run 1967 finding**
- The inspected `ExamElement` model and question-management paths establish ordinary question elements, question grouping/segmentation, ordering, and marks.
- No matching-question relationship model or complete connection interaction workflow was established in the inspected production paths.
- Ordinary question rendering and the geometry tool's local shape gestures do not prove implementation of matching-question connections.

**Existing E1 gap coverage**
- General coordinate mapping, hit testing, selection, interaction routing, gesture arbitration, preview/commit/cancel, and interrupted-input handling are already represented by G01–G16 and G26/G43–G44.
- Matching connections should consume those generic E1 capabilities; do not add duplicate gap IDs for a connection-specific use of the same interaction primitives.
- Any additional E1-specific rendering or routing behavior discovered when the E7 matching-question contract is defined must be assessed against the existing register before a new gap is created.

### 16.4 Other approved YouTube-source features and their disposition

The following approved features remain part of the product scope, but this review does not create new E1 gap IDs for them:

| Approved feature | E1 responsibility | Other owner / existing coverage |
|---|---|---|
| Unified selection mechanism | Common spatial selection and hit testing across hosted item types | Content semantics remain with E2–E7; existing selection/interaction gaps G07–G09, G17–G18, G26 |
| Editing pen | Spatial input routing and rendering/hosting of the resulting interaction where it belongs to the page workspace | Tool-specific drawing semantics must be assigned to the relevant owner; related advanced interaction coverage includes G38/G42 |
| Geometry board | Host/position the geometry surface and coordinate its page-space interaction | E4 owns geometry semantics; existing geometry and interaction contracts apply |
| Show/hide page elements | Apply and manage per-element visibility in the workspace | New requirement E1-G49 above; S1/S3/S5 policy coordination required |
| Insert tables into questions | Spatial hosting and interaction surface | E7 and the table/content owner own question/table semantics |
| Edit tables in the page | Spatial hosting, bounds, hit testing and gesture routing | Table/content owner and E2 own cell/table content editing |
| Matching question (“صل”) | Host items and spatial connections | E7 owns question and relationship semantics |
| Add paragraphs and other elements | Host and position content items | E2 or the relevant content engine owns the content; existing element/coordinate/interaction gaps apply |
| Add independent questions | Host question elements and their page placement | E7 owns question identity, order, marks and logical structure; 1967 already has question management and reflow |
| Save questions and elements | No independent E1 persistence authority; E1 supplies changes through the accepted document path | S1/S2/S3; 1967 has direct save behavior, while the architecture contract gaps remain |
| View/open PDF | E1 may host a preview surface when required | S5 owns PDF interpretation and output workflow; 1967 has PDF import/recovery paths |
| Print/share PDF | No ownership of final PDF generation or sharing | S5 owns PDF/print/share; 1967 has PDF export and printing, while sharing was not established in the inspected paths |

### 16.5 Explicitly excluded YouTube-source features

The product owner explicitly excluded the following six items from the E1 requirements list. They must not be reintroduced as new E1 gaps through this source review:

- Editing the paper header, its font, and its size.
- Paper header and layout.
- Page preview and zoom.
- Zoom and page-view controls.
- Page navigation.
- Paper backgrounds.

This exclusion applies to adding them as requirements from the YouTube-source list; it does not erase existing baseline functionality or previously recorded architecture/gap work that happens to share related terminology.

### 16.6 Result and status

- **One new E1 gap recorded:** E1-G49, Element Visibility Management, Level 2.
- **Two approved integration features recorded without duplicate E1 gap IDs:** editable tables inside questions, and matching-question connections.
- **The remaining approved source features are mapped to E1 and their owning engines/systems** in §16.4.
- **Six explicitly rejected source features remain excluded** under §16.5.
- No code was modified, no tests were run, and no implementation/acceptance status is claimed by this documentation update.

---

## 17. Approved Level 1 Implementation Priority — G01–G16

**Status:** Approved implementation-priority order. This order governs the sequencing of E1 Level 1 work; it does not change gap identifiers, levels, scope, or ownership.

| Priority | Gap | Implementation focus | Ordering rationale |
|---:|---|---|---|
| 1 | **G02 — Device-independent page geometry** | Establish page geometry independently of device and screen dimensions. | Foundational page-space model for all subsequent spatial behavior. |
| 2 | **G01 — Workspace and deterministic page bounds** | Define the workspace and the page's deterministic geometric bounds. | Establishes the area and limits within which E1 operates. |
| 3 | **G03 — Page/display coordinate transforms** | Define accurate transforms between document/page coordinates and display coordinates. | Required for consistent rendering and input mapping. |
| 4 | **G15 — Multi-page scene and identity/coordinate isolation** | Isolate page identity, elements, and coordinate spaces across the multi-page scene. | Prevents cross-page identity and geometry leakage. |
| 5 | **G06 — Pointer-to-page coordinate mapping** | Convert pointer positions into page-space coordinates. | Makes touch and pointer input consistent with document geometry. |
| 6 | **G12 — Content/overlay separation** | Separate canonical page content from selection, guidance, and transient interaction overlays. | Prevents editor-only visuals from becoming document content. |
| 7 | **G07 — Hit testing** | Resolve the targeted element deterministically, including overlap and z-order. | Establishes reliable spatial targeting. |
| 8 | **G08 — Single-element selection and deselection** | Implement the initial direct element-selection behavior. | Builds on reliable hit testing. |
| 9 | **G09 — Interaction Router** | Route input to the correct interaction and prevent competing handlers from taking ownership. | Establishes a single, coordinated interaction entry point. |
| 10 | **G14 — Interaction Commit/Cancel** | Define safe interaction completion and cancellation, including interrupted pointer/gesture termination. | Establishes the interaction lifecycle; supplementary requirement G43 is included here and is not a separate gap. |
| 11 | **G13 — Change handoff to Document Core and Command & History** | Define how E1 submits proposed changes for document acceptance and command/history handling. | The accepted-change path must be established before implementing persistent manipulation workflows. |
| 12 | **G10 — Move preview followed by one commit** | Preview movement transiently and commit one final change. | Depends on targeting, routing, lifecycle, and the accepted-change path. |
| 13 | **G11 — Resize with element-type constraints** | Resize elements subject to constraints owned by or agreed with their content types. | Builds on the established interaction and change-acceptance path. |
| 14 | **G16 — Page-boundary and invalid-geometry policy** | Define and enforce boundary behavior and rejection of invalid geometric values. | Closes edge cases and validity rules around spatial changes. |
| 15 | **G04 — Workspace camera** | Complete zoom, pan, center, reset, and camera-bound behavior. | Extend the existing 1967 viewing behavior without rebuilding it; establish E1-owned camera behavior on the coordinate foundation. |
| 16 | **G05 — Focal Zoom** | Zoom around a defined focal point while preserving the expected page-space anchor. | Depends on stable coordinate transforms and camera behavior. |

### 17.1 Execution rules

- This is an **implementation-priority order**, not a requirement to create sixteen isolated development phases. Related items may be delivered in coherent batches, provided their dependencies and acceptance conditions are respected.
- The order does not imply that every gap must be implemented from scratch. Before changing each item, inspect the Run 1967 baseline and retain working behavior; implement or refactor only what is missing or insufficient.
- G43 remains a supplementary acceptance requirement under G14, not a seventeenth Level 1 gap.
- G13 must be resolved sufficiently before G10/G11 are implemented, so element manipulation does not introduce direct document mutations that later need architectural rework.
- G04/G05 are late priorities because Run 1967 already provides zoom/pan behavior through `InteractiveViewer`. The goal is to establish and integrate E1's camera model, not to discard working baseline behavior or rebuild it without evidence.
- This approved order does not authorize code changes by itself. Implementation begins only under the project's existing approval and verification process.

### 17.2 Approval record

The product owner approved this exact G01–G16 priority order on 2026-12-28. The approval changes sequencing only; no gap identifier, level, requirement, or cross-component ownership assignment is changed by this section.



---

## 18. G02 — Page Geometry Contract Review (Design Review, Not Implementation)

**Review date:** 2026-12-28  
**Baseline:** Run 1967, commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`.  
**Review mode:** Read-only source and document review. No production code was changed and no tests, CI jobs, device runs, or PDF output validations were executed.

### 18.1 Findings established from the inspected baseline

- `ExamPage` stores `width` and `height`; the values participate in model serialization and restoration.
- The editor's general paper-canvas path uses fixed dimensions of 595 × 842 rather than deriving the canvas dimensions from the active page's stored dimensions.
- The zoom/fit path also uses 595 × 842 when calculating page fit and centering.
- Element positions and sizes are scaled for display; the inspected path does not establish a complete, explicit, reversible page/display coordinate-transform contract.
- PDF import normalizes extracted text geometry using 595 / source-page-width and 842 / source-page-height, then creates a 595 × 842 page. This can change the geometric proportions of non-A4 source pages.
- Imported PDF backgrounds are displayed on the normalized 595 × 842 canvas.
- PDF export captures a raster image from the editor view and places it on an A4 PDF page. The inspected export path does not preserve arbitrary per-page dimensions as PDF page geometry.
- These are source-code observations only. They do not prove runtime fidelity, visual equivalence, or actual PDF output quality.

### 18.2 Important correction: the canonical page unit is not established

The earlier wording in §2 that described document coordinates as logical points on a 595 × 842 A4 surface was too definitive. The code establishes that 595 × 842 is the current default and a value used by important rendering/import/export paths; it does **not** establish that PDF points are the approved canonical unit for all page geometry.

The functional audit leaves the following decisions open:

- **P1 — Coordinate origin and axis direction:** the canonical origin and positive axis directions must be stated explicitly.
- **P2 — Canonical page unit:** do not adopt PDF points or migrate stored values to that unit without compatibility evidence.
- **P3 — Schema v1 interpretation:** existing values must not be silently reinterpreted or rescaled.
- **P6 — Numeric precision and rounding:** characterize legacy behavior from the actual creation, storage, rendering, import, and export paths; findings and the proposed future policy are recorded in §20.

### 18.3 Proposed G02 invariants

The following are proposed design invariants for G02; they are not yet an approved implementation contract:

1. Page geometry is independent of device resolution, pixel density, window size, and orientation.
2. Each page has its own local dimensions.
3. Element positions and sizes belong to page space and do not change when the view zooms or pans.
4. Mapping page geometry to screen geometry belongs to the rendering/transform path; it must not mutate document geometry.
5. The rendering engine must not assume every page is A4.
6. Existing document data must not be silently reinterpreted or rescaled.
7. PDF page geometry is owned by PDF & Print and must not be derived from the editor camera or screen dimensions.

### 18.4 Schema v1 compatibility guardrails

Pending evidence and an explicit migration decision:

- Preserve legacy stored numeric values as-is.
- Do not multiply legacy element coordinates by a conversion factor merely because a new canonical unit is later selected.
- Do not automatically rewrite stored page `width` or `height`.
- Treat 595 × 842 as the current compatibility/default geometry, not as proof of a universal page size or canonical unit.
- Any future conversion requires an explicit migration path and tests demonstrating before/after visual and geometric equivalence.

### 18.5 Ownership boundaries

- **E1:** page-space geometry, element spatial positions and dimensions, and their workspace presentation.
- **E2–E7:** semantic content and content-specific measurement rules.
- **S1 — Document Core:** acceptance or rejection of the complete proposed document state.
- **S5 — PDF & Print:** mapping accepted page geometry to PDF page geometry and final output.
- **Workspace camera:** viewing and navigation only; it must not change document geometry.

### 18.6 Proposed acceptance dimensions

G02 should ultimately demonstrate:

- Stable page and element geometry across different screen sizes, densities, and orientations.
- No document-data mutation caused by zooming or panning.
- Rendering of pages with different stored dimensions without an implicit A4 assumption.
- No silent change to Schema v1 interpretation.
- A strict separation between page geometry and PDF output geometry.
- Defined coordinate origin, axis direction, canonical unit, numeric precision, and rounding behavior, supported by compatibility evidence.

### 18.7 Current decision and next evidence required

**Current status: design review in progress; G02 is not closed.** The source-level checks for P1, P2, P3, and P6 are recorded in §§19–20. The remaining E1 work is to finalize and validate the E1-owned geometry contract: page-space semantics, NPP dimensions, the page-to-viewport transform, numeric invariants, and the geometry mapping specification needed by the Application compatibility boundary.

The full schema migration pipeline, S1 acceptance integration, Persistence, backup/restore, and PDF serialization are separate component responsibilities. Their completion is not a prerequisite for closing E1's G02 geometry contract. See §§20.15–20.16 for the controlling scope and closure boundary.

**Status discipline:** this section records a design review and proposed constraints only. It does not claim implementation, test execution, CI validation, device verification, or PDF validation.


---

## 19. Run 1967 — Trace of Schema v1 Element Coordinates

**Review date:** 2026-12-28  
**Exact baseline:** commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`.  
**Mode:** Read-only inspection of production source and existing tests. No source code, tests, CI, device builds, or PDF outputs were changed or executed.

### 19.1 What Schema v1 actually stores

Source: `lib/models/exam_document.dart`.

- `ExamDocument.schemaVersion` defaults to `1`; deserialization also falls back to `1` when the database field is absent.
- `ExamPage.width` and `height` are doubles. New pages default to `595.0 × 842.0`; deserialization preserves supplied numeric values and uses 595/842 only when the fields are absent.
- `ExamElement.x`, `y`, `width`, and `height` are required doubles.
- `ExamElement.toMap()` writes those four values directly under `x`, `y`, `width`, and `height`. `fromMap()` reads each numeric value and converts it to double without applying a scale, offset, origin conversion, or unit conversion.
- Neither the page nor element model carries a coordinate-unit identifier, origin flag, axis-direction flag, or per-document geometry profile.
- Consequently, Schema v1 preserves numeric page-space values, but the serialized structure does not independently declare a physical unit such as PDF points or Flutter logical pixels.

### 19.2 Element creation and mutation paths

Source: `lib/features/editor/exam_editor_page.dart`.

- The general `_add(type)` path creates ordinary elements with fixed page-space values: non-question elements start at `x = 42`, `y = _questionStartY + elementCount × 62`, with width 500 and height 42. Questions start at `x = 58`, use the configured question width, and are placed using the previous question's `y + height + gap`.
- Question editing and segmentation preserve the existing `x` and `width`, recalculate height from content, and place fragments by updating `y` during question reflow.
- `_setElements()` replaces the active page's element list while preserving that page's stored width, height, and imported-PDF flag. It does not transform element geometry.
- The geometry renderer reads shape-local `left`, `top`, `width`, and `height` into `Rect.fromLTWH`; this is nested geometry content and is distinct from the host element's page-space rectangle.
- The inspected 1967 editor does not establish a general coordinate conversion during ordinary element creation, editing, copying, or question reflow.

### 19.3 What the renderer tells us about P1

The main page renderer builds the canvas at `595 × scale` by `842 × scale`. Each element is placed with:

- `left = element.x × scale`
- `top = element.y × scale`
- `width = element.width × scale`
- `height = element.height × scale`

The template painters likewise scale their fixed 595 × 842 drawing space to the available canvas size. Question ordering and reflow compare increasing `y` values and advance a downward page cursor.

**Finding for legacy Schema v1:** the editor interprets `x/y` as offsets from the page's top-left in its page-space layout: positive X moves right, and positive Y moves down. Width and height extend from that top-left element position. This conclusion is supported by the actual `Positioned(left, top, width, height)` mapping, the fixed page canvas, template scaling, and the question layout/reflow paths. It is not a claim that every third-party payload embedded in element content uses the same coordinate convention.

### 19.4 What the importer tells us about P2

In `_importPdf()`:

- Source PDF page dimensions are read from the PDF page object.
- Extracted text bounds are converted using `scaleX = 595 / sourcePage.width` and `scaleY = 842 / sourcePage.height`.
- The imported text element receives `x = bounds.left × scaleX` and `y = bounds.top × scaleY`; width and height are scaled by the same respective factors.
- The visible source page is rendered separately as a background image, but that background element is stored at `x = 0`, `y = 0`, `width = 595`, `height = 842`.
- The resulting `ExamPage` is stored as `595 × 842`, regardless of the source PDF page dimensions.

This is an explicit normalization into the editor's nominal 595 × 842 page plane. It is not preservation of source PDF physical dimensions. The importer does not store the source page dimensions as the resulting `ExamPage.width/height`.

### 19.5 P2 decision: distinguish legacy coordinate values from a future canonical unit

The source establishes that legacy values are **application page-space coordinates on a nominal 595 × 842 canvas**. They are not screen pixels: the renderer multiplies them by a view scale. They are not retained raw PDF coordinates: the importer normalizes them before storage.

The numeric plane matches the familiar A4 point dimensions, and a model comment calls them logical A4 points. However, the actual code does not attach a unit to the values, does not use arbitrary stored page dimensions in the canvas renderer, and exports a raster capture onto an A4 PDF page. Therefore, matching the numbers 595 × 842 is insufficient evidence to declare PDF points the formally approved canonical unit.

**Decision:** P1 can be resolved for legacy Schema v1 as top-left origin, +X right, +Y down. P2 can be resolved only to this compatibility-level statement: Schema v1 uses unnamed application page-space units calibrated to the nominal 595 × 842 editor canvas. The formal canonical unit for future architecture/contracts remains open; do not rename the legacy values as PDF points or Flutter logical pixels without a separate decision and compatibility proof.

### 19.6 Serialization, restoration, and existing test coverage

- Serialization/restoration is numeric pass-through for page dimensions and element geometry; no geometry migration is performed in `ExamPage.fromMap()` or `ExamElement.fromMap()`.
- Existing tests construct page/element coordinates such as (10,20), (15,80), (40,120), and question positions around (58,275), then verify document round-trip and selected coordinate values. They support preservation of values, not a unit definition or axis-origin contract.
- The inspected tests do not establish an executed PDF-import geometry test proving the source-page-to-editor mapping. Tests were read only and were not run in this review.

### 19.7 Compatibility rules derived from the trace

1. Preserve every existing Schema v1 `x/y/width/height` value exactly; do not rescale or shift it during model loading or ordinary saves.
2. Interpret legacy page element positions using the established top-left/+X-right/+Y-down layout convention.
3. Treat 595 × 842 as the legacy editor's nominal canvas and default page dimensions, not as proof that all stored pages are physically A4.
4. Do not reinterpret existing values as PDF points, device-independent pixels, or source-PDF coordinates.
5. If the future contract selects a named canonical unit, introduce an explicit versioned migration/conversion strategy only after proving legacy visual equivalence and preserving imported-page behavior.
6. Keep PDF source dimensions and PDF output page mapping in the PDF import/export boundary; do not infer them from the editor camera or screen.

### 19.8 Updated status of P1, P2, P3, and P6

| Decision | Result from this review | Status |
|---|---|---|
| P1 — origin and axis direction | Legacy top-left origin; +X right; +Y down | **Resolved for Schema v1 compatibility** |
| P2 — canonical page unit | Legacy values are app-level page-space units calibrated to 595 × 842; no formal physical unit is encoded | **Legacy interpretation established; future canonical unit remains open** |
| P3 — Schema v1 interpretation | Direct numeric serialization/deserialization with no coordinate migration | **Compatibility guardrail established; migration policy still requires a future versioned decision** |
| P6 — precision and rounding | Legacy storage is double pass-through; rounding is limited to raster dimension selection, while PDF import clamps extracted geometry. Future policy is proposed in §20. | **Evidence established; policy drafted** |

**G02 status:** not closed. Legacy interpretation and numeric behavior are evidence-based; the contract is drafted in §20. The proposed canonical unit awaits product-owner approval, and compatibility validation remains outstanding. No code changes are authorized.


---

## 20. G02 — Numeric Precision and Final Geometry Contract Proposal

**Date:** 2026-12-29. **Code baseline:** Run 1967, `217a9cb4169d6d64522e8ecfdbcd16417408a039`. Read-only source review; no code or tests changed or executed.

### 20.1 P6 — numeric findings

- `ExamPage.width/height` and `ExamElement.x/y/width/height` are doubles. Model serialization writes them directly; deserialization converts numeric values to double without rounding, scaling, offset, or clamping.
- Ordinary element creation, question measurement, and question reflow retain fractional values. Reflow adds measured double heights and gaps without integer conversion.
- Rendering multiplies page-space values by view scale; the result is presentation geometry and is not written back to the model. The current renderer still uses a fixed 595 × 842 canvas rather than the stored page dimensions.
- Generic PDF import scales extracted text bounds into 595 × 842, then clamps X to [0,594], Y to [0,840], width to [8,595−X], height to [12,100], and font size to [7,28]. These clamps can alter imported geometry; they are import heuristics, not precision preservation.
- Import raster dimensions use `round(sourcePageDimension × 2)`. This integer rounding selects image resolution; it does not round stored text-element geometry. Text-mask rectangles are separately clamped to raster bounds.
- PDF export computes a pixel ratio from 2480 pixels divided by the rendered page width and clamps it to [1,10]. It embeds the raster capture on a fixed A4 PDF page. These are output-resolution decisions, not document-coordinate rules.
- **Import boundary risk:** when X exceeds 587, the width clamp's upper bound (595−X) is below its lower bound of 8. This edge case needs a focused test/defensive rule; it was not executed in this review.
- No global geometry precision, quantization, epsilon, or rounding policy exists in 1967.

**P6 conclusion:** legacy behavior is established. Stored geometry is double pass-through; fractional creation/reflow values are retained; explicit geometry clamps are confined to generic PDF import; integer rounding is used for raster dimensions; view transforms do not mutate the model. This is source evidence, not executed numerical validation.

### 20.2 Approved future canonical unit

**Approved: NOON Page Point (NPP), defined as 1/72 of an international inch.** The product owner approved NPP on 2026-12-29 as the canonical page-geometry unit for new schema versions. Use the domain name NPP rather than making the document model depend on a PDF library. Its magnitude matches a conventional typographic/PDF point, allowing explicit physical page dimensions and direct mapping at the S5 output boundary.

- New schema page dimensions and element geometry would be expressed in NPP.
- Exact ISO A4 is approximately 595.2756 × 841.8898 NPP. The legacy nominal 595 × 842 plane must not be relabeled as exact A4 points.
- E1 maps NPP to Flutter logical display coordinates through a viewport transform. Screen size, density, orientation, zoom, and pan affect only that transform.
- S5 maps accepted NPP geometry to PDF/print page geometry. It does not derive document dimensions from the viewport.
- This is an approved future-schema unit decision. It does **not** authorize an implementation change, migration of existing documents, or reinterpretation of Schema v1.

Rationale: NPP is device-independent, framework-neutral, physically mappable, and suitable for non-A4 pages while keeping PDF as an output format rather than the owner of document geometry.

### 20.3 Proposed precision and rounding rules

1. Store canonical geometry as IEEE-754 binary64 (`double`); do not quantize to integers or fixed decimal places during editing, command processing, persistence, or restoration.
2. Preserve accepted finite values on serialization/restoration. Add round-trip tests for fractional, very small, and large supported values.
3. Reject NaN and infinities at the document-acceptance boundary. Negative page dimensions and negative element extents are invalid; zero-size behavior must be defined by element type, not silently repaired by rounding.
4. Do not define one global floating-point epsilon. Any tolerance for transforms, snapping, hit testing, or geometric algorithms must be operation-specific, expressed in NPP, justified, and tested.
5. Keep fractional values through page/view transforms. Zoom, pan, and device scaling must never quantize or rewrite canonical geometry.
6. Round to integer pixels only where raster output requires it, with an explicit rounding/tie rule at that boundary. Never feed raster rounding back into document geometry.
7. Keep import clamps as explicit importer policy, with edge-case tests; reject/report unsafe source geometry rather than silently distorting it.

### 20.4 Schema v1 and future schema are separate contracts

| Concern | Schema v1 compatibility | New schema using approved NPP |
|---|---|---|
| Unit | Unnamed application page-space values calibrated to nominal 595 × 842 | **NPP = 1/72 international inch (approved 2026-12-29)** |
| Origin/axes | Top-left; +X right; +Y down | Same convention |
| Values | Preserve existing numbers; no implicit conversion | Finite binary64 NPP values; no storage quantization |
| Page dimensions | Preserve stored values; 595 × 842 is legacy default/rendering plane, not proof of physical A4 | Explicit physical width and height in NPP |
| View | Reproduce legacy interpretation | Explicit NPP-to-viewport transform |
| PDF | Preserve legacy behavior unless versioned migration is invoked | Convert at S5 boundary; never infer from viewport |

A migration must not merely rename v1 values as NPP. It must identify the legacy source plane, target physical page size, treatment of non-default stored dimensions, and per-page mapping. It requires a schema-versioned conversion and before/after visual and geometric equivalence tests. Until then, v1 values remain unchanged and unnamed.

### 20.5 Proposed final G02 contract

> Each page owns explicit device-independent page geometry. The origin is top-left; positive X extends right and positive Y extends down. Element rectangles are local to their page and independent of viewport, density, orientation, zoom, and pan.
>
> For new schema versions, the canonical unit is the approved NPP. Geometry uses finite binary64 values and is not rounded during editing, command processing, persistence, or restoration. Numerical tolerances are operation-specific. Integer rounding is permitted only at an explicitly defined raster-output boundary.
>
> Schema v1 remains a distinct compatibility format: unnamed application page-space values calibrated to the legacy 595 × 842 plane. Existing values must not be relabeled, rescaled, shifted, or interpreted as PDF points or Flutter logical pixels. Conversion requires explicit versioned migration and proven visual/geometric equivalence.
>
> E1 owns page geometry and workspace mapping; the camera changes only the view transform. S1 accepts or rejects the complete proposed document state. S5 maps accepted page geometry to PDF/print output and never derives document geometry from the viewport.

### 20.6 G02 closure criteria and status

E1 G02 closure requires evidence for the E1-owned geometry contract only:

1. NPP is the canonical unit for new-schema page dimensions and page-space element geometry, with the approved physical definition recorded.
2. Page-space origin, axis directions, rectangle semantics, and page-local coordinate ownership are explicit.
3. The NPP-to-viewport transform and its inverse are defined; zoom, pan, density, orientation, and viewport resizing do not mutate canonical geometry.
4. Geometry values use finite binary64 precision; no quantization occurs during editing or document persistence. Any operation-specific tolerance and raster-boundary rounding rule is explicit.
5. The legacy 595 × 842 to target-page mapping supplied to the compatibility boundary is specified, including its applicability conditions and exclusions. The candidate contain-fit formula in §20.9 remains subject to geometry-level validation; it is not a universal rule for every v1 record.
6. Geometry-level evidence covers fractional values, transform round trips, page-boundary behavior, differing page dimensions, and non-mutation under viewport changes.

The following are **not** E1 G02 closure criteria: implementing or completing the Application migration gateway; schema decoding and provenance storage; S1 whole-document acceptance; database transactions, backup/restore, cache and revision handling; PDF import/export pipeline tests or final PDF page placement. Those require their owning components and separate integration/release acceptance. E1 must provide the geometry contract those components consume, but must not claim their work as its own.

**Status:** Schema v1 geometry semantics and numeric behavior are established from the inspected source. NPP is **approved** for new-schema geometry. E1 G02 remains **open** until the E1-owned geometry contract and mapping specification are finalized and supported by geometry-level evidence. This status does not authorize code changes or migration execution.

No code, tests, CI, device build, or PDF output was changed or executed.


### 20.7 Product-owner decision record — NPP approval

**Decision date:** 2026-12-29. **Decision:** Approved NOON Page Point (NPP), exactly 1/72 of an international inch, as the canonical page-geometry unit for new schema versions.

**Scope and guardrails:**

1. This decision applies to new schema versions and future canonical document geometry.
2. Schema v1 remains unchanged: its values retain the legacy unnamed application page-space interpretation on the nominal 595 × 842 plane.
3. No existing page or element values may be relabeled, rescaled, shifted, or silently migrated to NPP.
4. Any v1-to-NPP conversion requires an explicit schema-versioned migration design, defined page mapping, and visual/geometric equivalence validation.
5. This is an architectural/unit decision only. It does not authorize code edits, tests, builds, PDF changes, or migration execution.
6. E1 owns page/workspace geometry and viewport mapping; S1 remains the authority for accepting/rejecting the complete document candidate; S5 owns PDF/print mapping from accepted NPP geometry.

**Decision status:** NPP unit selection — **Approved**. G02 overall — **Open**, pending migration design and validation evidence.

### 20.8 Approved pre-release schema transition strategy

**Decision date:** 2026-12-29. **Decision scope:** architecture and migration strategy only; no code migration is authorized or performed by this record.

The application is not released, and the product owner has confirmed that public release will wait until the engines, systems, and layers are complete. Therefore, the preferred strategy is to establish one canonical geometry model before release rather than carry two active geometry systems indefinitely.

**Architectural decision:**

1. NPP is the only canonical geometry unit for the new live document model and new schema versions.
2. Schema v1 remains a supported legacy input format, not a second canonical runtime geometry model.
3. Legacy v1 documents are decoded according to their established 595 × 842 application page-space semantics, then converted through an explicit, versioned compatibility/import boundary into NPP before entering the canonical document model.
4. Any persisted development data that must be retained is converted through a controlled, repeatable schema upgrade. The upgrade must be idempotent or guarded by schema version so it cannot convert the same record twice.
5. New documents are created and saved only in the new schema. Do not dual-write v1 and NPP representations.
6. Keep a v1 reader for legacy NOON project packages and embedded PDF project payloads where backward import is required. Once decoded and converted, editing, commands, persistence, rendering, and PDF/print operate on NPP only.
7. Do not retain a permanent v1 editing path merely because the app is pre-release. Preserve compatibility at the boundary; keep the internal model singular.

**Important unresolved conversion detail:** this decision does not yet prescribe a numeric conversion formula. The legacy 595 × 842 plane is nominal and rounded; it is not exact ISO A4. Before implementing conversion, the migration design must define how each legacy page profile maps to physical NPP dimensions, including non-default stored page dimensions and imported-PDF pages. It must avoid accidental non-uniform distortion, unintended cropping, and changes to element positions or sizes. The mapping must be justified by source behavior and verified with before/after visual and geometric comparisons.

**Required migration safeguards:**

- Preserve page and element identity, ordering, content, and relationships.
- Preserve the legacy top-left origin and +X-right/+Y-down convention.
- Convert page dimensions and every page-space geometry value together using the same explicitly defined page mapping; never convert element values independently of their page.
- Treat nested geometry payloads, text metrics, font sizes, image crop data, and other engine-owned coordinate spaces according to their own contracts; do not blindly scale every numeric value in element content.
- Record source schema/version and migration outcome sufficiently to prevent repeated conversion and support diagnostics.
- Reject or quarantine malformed/non-finite geometry rather than silently repairing it through arbitrary rounding or clamping.
- Validate ordinary pages, non-default dimensions, imported PDF backgrounds/text overlays, multi-page documents, and fractional coordinates.
- Compare rendered output at a controlled physical page size and verify PDF page dimensions and placement independently of screen size and viewport transforms.

**Release architecture:** the application may continue to import Schema v1 packages through the compatibility boundary, but the canonical in-memory and persisted document geometry after conversion is NPP. This is a pre-release consolidation strategy, not a requirement to stop the app during normal future upgrades; no live-service availability constraint applies before release.

**Status:** NPP canonical model — approved. v1 compatibility-at-ingress / one-time controlled conversion — approved as the target architecture. Exact page-mapping formula, migration implementation, and validation evidence — open. G02 remains open until those are designed and verified. No code, tests, CI, device build, or PDF output was changed or executed.

### 20.9 Run 1967 page-mapping analysis — proposed v1-to-NPP conversion

**Review date:** 2026-12-29. **Exact source baseline:** `217a9cb4169d6d64522e8ecfdbcd16417408a039`. Read-only inspection; no code or tests changed or executed.

#### Evidence that constrains the mapping

- `_buildPaperCanvas()` always constructs a visual page of `595 × scale` by `842 × scale`; the renderer places elements using their stored x/y/width/height multiplied by the same view scale.
- The current renderer does not use `ExamPage.width/height` to size the visible canvas. Thus, for the observed legacy editor, the effective page coordinate plane is 595 × 842 even if a serialized page carries different width/height values. The meaning of non-default stored dimensions requires explicit compatibility handling; they cannot be assumed to have affected the old rendering.
- Generic PDF import converts extracted text bounds independently with `scaleX = 595 / sourcePage.width` and `scaleY = 842 / sourcePage.height`, then stores the page and its full-page background element at 595 × 842. The background image is rendered with `BoxFit.fill`, so the legacy import path stretches the source raster to the fixed legacy plane.
- PDF export captures the visible 595:842 canvas and places it on an exact A4 PDF page with `BoxFit.contain`. Since 595:842 is slightly narrower than exact A4, the export uses a uniform fit-to-height scale and leaves very small horizontal side margins; it does not independently stretch X and Y to fill A4.
- Text element font size is stored separately and multiplied by the same viewport scale as the page. Therefore, preserving the old visual composition requires scaling stored text font sizes with the page mapping as well as scaling element rectangles.
- Geometry element payloads have their own `canvas_width/canvas_height` and shape-local rectangles; the painter fits that local canvas inside the host element. These nested values are not page-space coordinates and must not be blindly converted with the host page mapping.

#### Proposed mapping for the legacy effective 595 × 842 plane

For a legacy page whose observed effective rendering plane is 595 × 842, map the whole plane uniformly into an exact ISO A4 page expressed in NPP:

- `W = 595.275590551 NPP`
- `H = 841.889763780 NPP`
- `s = min(W / 595, H / 842)`
- `dx = (W - 595 × s) / 2`
- `dy = (H - 842 × s) / 2`

For the stated values, `s ≈ 0.9998690781`, `dx ≈ 0.1767445338 NPP`, and `dy = 0`. The mapped legacy page occupies approximately 594.9221015 × 841.8897638 NPP, centered horizontally. This is the same uniform contain-fit principle used by the legacy PDF export, expressed in physical page units.

For each page-space element rectangle:

- `x' = dx + s × x`
- `y' = dy + s × y`
- `width' = s × width`
- `height' = s × height`
- If present, stored text `fontSize' = s × fontSize`

The target page dimensions are W × H NPP. Keep the top-left origin and positive-down Y axis. Do not round these values during conversion. This mapping avoids anisotropic distortion and preserves the legacy page composition under the same fit-contain output rule.

#### Scope limits and cases that must not be guessed

1. This formula is a candidate for the legacy effective 595 × 842 plane, not a universal formula for every possible v1 record.
2. Non-default serialized `ExamPage.width/height` values were not used by the inspected legacy renderer. Before migration, classify them and decide whether to preserve them as legacy metadata, flag them for review, or handle them with a separately evidenced rule. Do not silently treat them as proof of a custom physical page size.
3. Generic imported-PDF pages were normalized to 595 × 842 and their background raster was stretched to that plane. The original PDF page dimensions are not represented in the page model. A migration cannot reconstruct the source physical page geometry from the normalized model alone; preserve the existing visual result unless a separately retained source PDF is explicitly available and a product decision authorizes re-import.
4. Apply the page mapping only to values proven to be in the page coordinate space. Do not scale IDs, question grades, line-height multipliers, nested geometry-local coordinates, matrix dimensions/cells, chemistry semantics, LaTeX, image bytes, or arbitrary numbers inside `content`.
5. Text font size is a separately stored page-scale visual metric and must be included. Other engine-specific metrics require their own contracts and evidence.
6. Template artwork, question layout constants, side-panel geometry, and other fixed 595 × 842 presentation coordinates also need a corresponding NPP-aware mapping in the new renderer. Migrating document records alone would not complete the transition.
7. The mapping does not prove visual equivalence for every font, text wrap, imported PDF, or raster asset. It must be tested with representative fixtures and actual PDF output before adoption in code.

#### Current recommendation

Use uniform contain-fit mapping from the legacy effective 595 × 842 plane to exact A4 NPP as the default v1 conversion candidate, because it matches the observed legacy PDF placement and avoids introducing X/Y distortion. Treat non-default stored page dimensions and source-PDF recovery as explicit migration branches, not guessed variations of the formula.

**Status:** Mapping principle and default-plane formula — proposed from source evidence. Non-default page-dimension policy, fixture coverage, exact visual-equivalence results, and implementation — open. G02 remains open. No code, tests, CI, device build, or PDF output was changed or executed.


### 20.10 Schema v1 page-dimension and PDF restoration cases — test/source audit

**Review date:** 2026-12-29. **Exact source baseline:** `217a9cb4169d6d64522e8ecfdbcd16417408a039`. Read-only inspection of model, editor import/restoration paths, and existing tests. No tests were executed.

#### What the existing tests actually establish

- `test/models/exam_document_test.dart` verifies a normal document map round-trip, default `schemaVersion == 1`, and imported-page content restoration. Its constructed pages use the default `ExamPage` dimensions; it does not test non-default width/height.
- `test/exam_document_test.dart` verifies a two-page imported-PDF document round-trip with `isImportedPdf: true`, 595 × 842 background elements, editable text, and font size. The page dimensions are again the constructor defaults. It does not establish behavior for non-default dimensions.
- The same test file verifies that a PDF attachment named `exam_editor_project.json` survives PDF save/reopen, but its attachment payload is only a minimal JSON fixture. It does not call the editor's `_restoreEmbeddedProject`, deserialize a real embedded `ExamDocument`, or validate restoration of non-default page dimensions.
- `test/widget_test.dart` exercises rendering and template/widget behavior, but contains no page-dimension migration, non-default dimension, embedded-project restoration, or PDF import geometry equivalence test.
- These are authored test cases only. None were run in this review. The repository tests are fixtures, not evidence of dimensions in actual user/device databases. No live application database or user records were inspected; therefore the prevalence or existence of persisted non-default dimensions in real data is unknown.

#### Source-level classification of the four cases

| Case | Evidence in Run 1967 | What can safely be concluded |
|---|---|---|
| Default page | `ExamPage` defaults to 595 × 842; renderer uses a fixed 595 × 842 plane | This is the established legacy effective page plane and the only case currently supported by the proposed uniform A4-NPP mapping evidence. |
| Non-default persisted page dimensions | `ExamPage.toMap/fromMap` serializes and restores width/height directly; the editor's visible canvas does not use those fields to size the page | Such values can round-trip as stored metadata, but no test or renderer evidence proves they represented a custom physical page. Do not promote them to custom NPP page sizes. |
| Generic third-party PDF import | Import retains an app-owned original PDF copy, but creates page records at 595 × 842; extracted text is independently normalized to that plane; the rendered background is stored as a page image at 595 × 842 and displayed with `BoxFit.fill` | The editable model represents the legacy normalized visual page, not the source PDF's physical page dimensions. The original PDF copy is placed in app storage, but its path/identity is not stored in the `ExamPage` model, so the model alone cannot reliably associate a page with its source file. |
| Embedded editable NOON project in PDF | Export embeds `ExamDocument.toMap()` plus assets in a version-1 project attachment. Import restores assets, then calls `ExamDocument.fromMap(documentMap)`, and installs the restored pages directly | This path restores the serialized page width/height values unchanged. It bypasses generic PDF text/raster normalization; therefore it must use the same v1 compatibility decoder and migration boundary as ordinary persisted documents, while retaining the embedded project's page geometry semantics. |

#### Migration policy recommendation

1. **Default 595 × 842 pages:** decode as the known v1 effective plane and apply the proposed uniform contain-fit mapping to exact A4 NPP (`§20.9`) when migrating to the canonical model. Convert page-space element rectangles and separately stored page-scale text font size together. Keep the conversion version-guarded so it is applied once.
2. **Non-default stored width/height:** do not interpret these values as physical page dimensions and do not feed them into a custom-page conversion formula. The old renderer ignored them. For compatibility, first classify them as legacy metadata attached to the effective 595 × 842 rendered plane; migrate the page content using that effective plane only if the page can be safely classified as having followed the old renderer. Preserve the original values in migration diagnostics/source provenance. If the page's provenance or rendering path cannot be established, quarantine/flag it for explicit review rather than inventing physical geometry. This is a recommended rule, not yet a proven universal rule for every historical record.
3. **Generic imported-PDF pages:** migrate the normalized 595 × 842 composition, including the background image rectangle and editable text overlays, using the same default-plane mapping. Do not re-import the retained source PDF automatically. Re-import would change content and may alter extraction/masking; it requires an explicit product decision and a reliable source-file association. If source provenance cannot be established, preserve the stored visual composition.
4. **Embedded editable project payload:** treat the attachment as a transport container, not a separate geometry schema. Decode its embedded document as Schema v1, restore assets, then pass the document through the same single v1-to-NPP compatibility/migration boundary before it enters the canonical runtime model. Do not allow the direct `ExamDocument.fromMap` restoration path to leave a v1 document inside an NPP-only runtime.
5. **Unknown/malformed records:** preserve the original payload for diagnostics/recovery and flag the record; do not silently guess a page size, apply the A4 formula to arbitrary dimensions, or perform automatic source-PDF re-import.

#### Required evidence before implementation

- Add model round-trip fixtures for explicit non-default page dimensions and prove that v1 decoding preserves them without claiming custom physical-page semantics.
- Add a migration fixture covering a non-default-dimension record whose legacy renderer still used 595 × 842, and a separate ambiguous/provenance-unknown fixture that must be flagged rather than guessed.
- Add a generic PDF-import fixture with a non-A4 source aspect ratio, background raster, extracted text, and stored original-source provenance behavior; compare the migrated visual result.
- Add a real embedded-project fixture containing a full v1 document, multiple pages, non-default dimension metadata, and image/background assets; exercise the actual restoration/migration path, not merely PDF attachment persistence.
- Validate page dimensions, element rectangles, text font sizes, background placement, and PDF output at controlled physical dimensions. These tests must be authored and then executed under the agreed verification process; this review did not run them.
- Decide whether app-owned original PDFs need a stable source reference in the future data model. This is a provenance/recovery design question; do not retrofit a guessed path association into old records.

**Conclusion:** Existing tests prove only default-plane page fixtures and basic imported-page/attachment round trips. They do not prove the existence or intended meaning of non-default persisted page dimensions, nor do they exercise full embedded-project restoration. The defensible default migration is therefore based on the effective 595 × 842 legacy rendering plane, not the serialized width/height fields or presumed source-PDF dimensions. Non-default metadata requires classification/provenance handling; embedded projects must converge through the same v1-to-NPP boundary. G02 remains open pending fixture design, provenance policy, and visual/geometric validation.

No code, tests, CI, device build, database, or PDF output was changed or executed.


### 20.11 Mandatory v1 compatibility and migration gateway — proposed contract

**Review date:** 2026-12-29. **Legacy source baseline:** Run 1967, commit 217a9cb4169d6d64522e8ecfdbcd16417408a039. Read-only source review and architecture proposal; no implementation or tests.

#### Why a single gateway is required

The inspected Run 1967 source has these confirmed document-ingress paths:

- **SQLite persistence:** ExamDatabase.all() maps database rows directly through ExamDocument.fromMap(), then caches the resulting objects.
- **Embedded editable PDF project:** _restoreEmbeddedProject() restores embedded assets, reconstructs the document map, and calls ExamDocument.fromMap() directly before installing pages in the editor.
- **Generic third-party PDF import:** this path creates legacy-shaped pages and elements from extracted text and raster backgrounds, then saves them through the editor.
- **Editor save:** _document() copies widget.document.schemaVersion; the current editor therefore retains the incoming version instead of upgrading it.
- **Serialization/cache:** ExamDocument.toMap() writes the model schema version; ExamDatabase.save() persists the object and updates the in-memory cache.

A conversion hidden inside one importer would therefore be insufficient. The compatibility boundary must be centralized, and no v1 object may bypass it into the canonical runtime.

#### Proposed contract: LegacyDocumentCompatibilityGateway

The gateway is a single application-boundary service, not an E1-owned geometry engine. Its responsibilities are:

1. Decode and validate the source envelope and document schema version.
2. Identify the source format and available provenance without guessing missing facts.
3. Decode the source document using the version-specific reader.
4. Classify each page's legacy geometry profile using the source version and known renderer behavior.
5. Convert eligible v1 page-space geometry into the canonical NPP model exactly once.
6. Validate the complete converted document before exposing it to the canonical runtime.
7. Return either a canonical document with migration provenance, or a structured failure/quarantine result. It must never return a partially converted document.

E1 defines page-space mapping semantics; the gateway coordinates decoding and conversion; S1 remains the sole authority for accepting or rejecting a complete proposed document state. The gateway must not become a second document-acceptance authority.

#### Required ingress/egress rules

| Boundary | Required behavior |
|---|---|
| SQLite row read | Decode and migrate before returning a document or populating the canonical cache. |
| Embedded editable PDF payload | Restore assets and decode the embedded document, then invoke the same gateway before editor installation. The PDF attachment's transport version is not a substitute for the inner document schema_version. |
| Generic PDF import | Construct/import legacy content only as a boundary representation, then pass it through the gateway before canonical editing. Do not persist a v1 object directly. |
| New document creation | Create directly in the canonical NPP schema; do not create a v1 document and migrate it as an unnecessary intermediate step. |
| Editor state | Hold canonical NPP documents only. The editor must not preserve a legacy schema version from an ingress object. |
| Save/persistence | Accept canonical documents only and write the current NPP schema version. A legacy object must fail the persistence precondition rather than be silently stored as canonical. |
| Cache | Contain canonical documents only. Never cache a decoded-but-not-yet-migrated v1 object. |
| Exported editable PDF | Embed the canonical document schema and its explicit transport-envelope version. A future export must not label an NPP document as v1. |

#### Version and idempotency rules

- Keep three version concepts distinct: (a) inner document schema version, (b) portable PDF/project envelope version, and (c) migration implementation/rule-set identifier. They are not interchangeable.
- The exact integer for the first NPP schema version remains **TBD**; do not assume it is version 2 until the schema contract is approved.
- Dispatch migration only from a recognized source schema to a recognized target schema. Unknown future versions must fail closed; never decode them as v1 by default.
- A successful migration must emit the target schema version and a migration provenance record sufficient to identify the source schema and applied mapping rule.
- The target version is the primary once-only guard: when the gateway receives a document already at the target version, it validates and returns it without reapplying the v1 transform.
- Reprocessing the same v1 input with the same migration rule must produce equivalent canonical output. It must not accumulate scale or offset.
- Persist the canonical result atomically. If conversion or validation fails, leave the original stored payload untouched and return a diagnosable failure. Do not overwrite the only recoverable source with a partial result.
- Migration metadata must not be placed in arbitrary element content fields. Its final storage location (document envelope or dedicated persistence metadata) remains a schema-design decision.

#### Page classification and conversion rules

1. **Known Run 1967 Schema v1:** the inspected renderer uses the fixed effective 595 × 842 page plane and does not size the visible canvas from serialized ExamPage.width/height. For records proven to originate from this compatibility profile, use the effective 595 × 842 plane for page geometry conversion even if serialized width/height differ. Preserve original serialized dimensions in migration provenance/diagnostics; do not reinterpret them as custom physical dimensions.
2. **Default-plane pages:** use the uniform contain-fit formula in §20.9 to map 595 × 842 into exact A4 NPP. Transform page-space element rectangles and separately stored page-scale text font sizes together.
3. **Non-default stored dimensions:** for the known 1967 renderer profile, these are legacy metadata because the renderer ignored them; do not use them as the conversion source plane. If a record cannot be tied to the known renderer/schema compatibility profile, flag it for review rather than assuming the same rule.
4. **Generic imported-PDF pages:** where the source is confirmed to be the 1967 generic-import path, the normalized background and extracted text overlays belong to the same effective 595 × 842 plane and are converted together. Do not reconstruct source PDF dimensions or re-import automatically.
5. **Embedded project pages:** the embedded payload is a transport wrapper around a document. Apply the same inner-schema decoder, page classification, and v1-to-NPP mapping as database documents. Restore asset bytes/paths without scaling or altering their contents.
6. **Nested engine-local data:** do not transform geometry-local coordinates, matrix rows/cells, chemistry semantics, LaTeX, image bytes, IDs, grades, question relationships, or arbitrary numbers in content. Any engine-owned metric proven to be page-scale must receive an explicit engine contract before conversion.
7. **Invalid or ambiguous input:** reject/quarantine malformed payloads, non-finite geometry, unsupported versions, or records whose compatibility profile cannot be established. Preserve the original bytes/map for recovery and diagnostics. Never silently guess a page size or repair invalid values by arbitrary rounding/clamping.

#### Atomic migration lifecycle

Source bytes / database row / PDF attachment
→ Envelope validation
→ Schema-version dispatch
→ Version-specific decode
→ Page-profile classification
→ Deterministic v1-to-NPP mapping
→ Whole-document validation
→ S1 acceptance boundary
→ Canonical NPP document
→ Atomic persistence / canonical cache

This is the intended sequence, not an existing implementation. S1 acceptance remains authoritative; gateway validation is a prerequisite, not a replacement for S1.

#### Contract invariants

- No v1 document enters E1 editing, command/history, persistence, or PDF/print as a live canonical model.
- No canonical NPP document is serialized with a v1 schema version.
- Every ingress route uses the same version dispatch and migration implementation.
- Migration is deterministic, version-guarded, atomic, and non-destructive to the recoverable source.
- Page geometry and page-scale text metrics are transformed together under one page mapping.
- Unknown schemas and ambiguous provenance fail closed; they are not silently treated as v1.
- A migration failure cannot partially update the editor, canonical cache, or persisted record.
- The gateway does not accept document candidates on behalf of S1.

#### Open decisions and evidence still required

1. Approve the exact NPP schema version and final location/shape of migration provenance.
2. Define which source metadata reliably identifies the Run 1967 compatibility profile; the current v1 model has no renderer-build identifier or page-geometry profile field.
3. Specify structured error categories and recovery/quarantine UX for unsupported, malformed, and ambiguous documents.
4. Design fixtures for SQLite ingress, embedded PDF ingress, generic PDF import, idempotent repeat processing, atomic failure, and cache isolation.
5. Define the S1 handoff and acceptance-result contract with the system owner; do not infer that gateway validation itself equals acceptance.
6. Verify all document ingress paths in the full repository before implementation, including backup/restore or any other import route not covered by the inspected paths.
7. Execute visual/geometric equivalence and PDF-output tests only under the agreed test authorization.

**Recommendation:** adopt the single mandatory compatibility-gateway architecture. Keep the gateway in the application boundary, with a version-specific v1 decoder and deterministic page mapper, and make canonical NPP the only runtime/persistence representation. The proposal is ready for contract review but is not implementation authorization.

**Status:** gateway architecture — proposed; exact target schema version, provenance representation, error contract, complete ingress inventory, and validation fixtures — open. G02 remains open. No code, tests, CI, device build, database, or PDF output was changed or executed.


### 20.12 Complete Run 1967 document ingress/egress audit — backup, restore, and bypass inventory

**Review date:** 2026-12-29. **Source baseline:** Run 1967 commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`. Exact-commit source inspection only; no code or tests changed or executed.

#### Confirmed ingress and egress inventory

| Route | Run 1967 source path | Observed behavior | Gateway status |
|---|---|---|---|
| SQLite load | `ExamDatabase.all()` → `ExamDocument.fromMap` | Each row is decoded directly, then the resulting list is assigned to `_documentsCache`. A warm cache is returned without decoding. | **Bypass confirmed.** Must migrate before cache population; cache must contain canonical documents only. |
| SQLite save | `ExamDatabase.save()` → `document.toMap()` | Any supplied model is serialized and inserted with `ConflictAlgorithm.replace`; cache is updated with the same object. No schema-version precondition exists. | **No canonical guard.** Persistence currently accepts v1-shaped models and can persist/cache them unchanged. |
| Backup export | `BackupService.exportBackup()` → `ExamDatabase.all()` → `document.toMap()` | Reads all documents, serializes their inner document JSON, replaces image/PDF-background and optional logo paths with base64 markers, then writes a portable JSON envelope: `format=professional_exam_editor_backup`, `version=1`. | **Indirect bypass.** It inherits the SQLite-load bypass and exports whichever schema version the model carries. Backup envelope version 1 is not the inner document schema version. |
| Backup import/restore | `BackupService.importBackup()` → asset restoration → `ExamDocument.fromMap` → `ExamDatabase.save` | Validates the outer format/version, decodes each document map, writes image/background/logo assets, then directly decodes and saves each document. | **Bypass confirmed.** No shared migration gateway. Asset writes and per-document saves are incremental; a later failure can leave restored assets and earlier imported documents behind. No whole-backup atomicity is implemented. |
| Embedded project PDF export | `_buildEmbeddedProjectPayload()` and `_exportPdf()` | Embeds `_document().toMap()` and assets in `exam_editor_project.json`, with envelope `format=exam-editor-project`, `version=1`. | **Version boundary missing.** Exports the editor model's existing `schemaVersion`; no assertion that it is canonical NPP. Transport version 1 does not identify the inner document schema. |
| Embedded project PDF restore | `_restoreEmbeddedProject()` | Checks the attachment envelope, restores asset bytes to app storage, then directly calls `ExamDocument.fromMap(documentMap)`; caller installs its pages and saves. | **Bypass confirmed.** Must route the inner document through the same gateway as SQLite and backup restore. |
| Generic third-party PDF import | `_importPdf()` | Copies the source PDF to app storage; extracts text and rasterizes page backgrounds into the legacy 595 × 842 plane; constructs `ExamPage`/`ExamElement` objects; caller installs them and invokes editor save. | **Legacy-shaped ingress.** No gateway or explicit schema transition. It must produce a boundary representation and pass through the gateway before canonical editor state/persistence. |
| Legacy Android DB/XML import | `LegacyImportService.pickAndImport()` | Reads the old app's `Tuall` table and SharedPreferences XML; synthesizes new `ExamDocument` objects and calls `ExamDatabase.save()`. It does not deserialize current NOON `ExamDocument` rows. | **Distinct source adapter, still unguarded at persistence.** Convert legacy records into the canonical model directly (or through an explicitly versioned adapter); persistence must reject noncanonical models. |
| New document creation | `ExamHomePage._create()`, `_uploadFile()` | Constructs new `ExamDocument` instances; the model constructor defaults `schemaVersion` to 1. | **Not yet canonical.** New-document creation must target the approved NPP schema directly rather than create v1 then rely on migration. |
| Metadata edit/rename/clone-like construction | `_withMetadata()` | Reconstructs a document and copies `original.schemaVersion`; may preserve or clear pages. | **Version propagation bypass.** Must operate on canonical documents and never perpetuate a legacy schema version. |
| Editor save | `ExamEditorPage._document()` → `ExamDatabase.save()` | Copies `widget.document.schemaVersion` into each edited document. | **Version-preserving bypass.** A v1 ingress remains v1 after editing and can be saved again. |
| PDF/print output | `_exportPdf()` | Rasterizes the current editor page canvas into A4 PDF; optionally prints or writes a PDF file. | **No schema decoder here**, but it consumes editor state. The editor must therefore only receive canonical documents. |

#### Important backup/restore findings

1. **Two independent version fields already exist.** Backup JSON uses outer `version: 1`; embedded PDF project JSON also uses outer `version: 1`; each inner document separately carries `schema_version`. These values must remain distinct in the future contract.
2. **Backup export is not a migration boundary.** It starts from `ExamDatabase.all()`, whose current implementation decodes v1 directly. It then serializes the same schema version. Therefore a backup can faithfully preserve a legacy v1 record without making it canonical.
3. **Backup restore directly admits v1.** It decodes the inner map through `ExamDocument.fromMap` and persists it without conversion or version guard.
4. **Restore is not atomic as a whole.** Asset files are written before each document is saved; documents are saved one by one. If a later record or asset is malformed, earlier writes may already have happened. The gateway/migration design should preserve the original backup and define per-document or whole-import atomicity explicitly; it must not claim the existing implementation is transactional.
5. **Asset bytes are transport payloads, not geometry.** Image/background/logo bytes should be restored without scaling or content mutation. Only page-space geometry and explicitly contracted page-scale metrics are migration candidates.
6. **Original PDF copies and restored assets have independent filesystem lifecycles.** The inspected model does not store a stable original-source-PDF reference on each page. This audit does not infer a reliable association between a database record and its original PDF file.

#### Cross-cutting bypasses and required corrections

- `ExamDocument.fromMap` is a low-level v1-capable decoder, not a safe public ingress API once NPP becomes canonical. Restrict its use to version-specific decoding inside the compatibility gateway.
- `ExamDatabase.all()` must call the gateway before returning or caching records.
- `ExamDatabase.save()` must enforce canonical schema/version and validated document state; it must not accept arbitrary decoded or legacy-shaped objects.
- Both backup restore and embedded-project restore must restore assets, decode the inner document through the same gateway, obtain whole-document validation/S1 acceptance, and only then expose or persist the canonical result.
- Backup export and embedded-project export must serialize canonical documents and write explicit inner schema and outer transport versions.
- Generic PDF import and old Android DB/XML import are source adapters. Neither may write directly to canonical persistence until its output has passed the canonical ingress/validation boundary.
- New-document construction and metadata reconstruction must use the canonical schema version; copying an incoming legacy version is prohibited.
- A single gateway alone does not provide atomicity. Persistence transactions, cache update ordering, and asset cleanup/rollback need explicit design so failed imports do not leave partially visible documents or orphaned assets.

#### Audit conclusion

The 1967 code has **at least four direct/current-schema bypass points** that must converge on the proposed gateway: SQLite row decoding, backup restore, embedded PDF project restore, and generic PDF import before editor installation. In addition, the legacy Android importer and new-document/metadata construction paths feed the same unguarded persistence API and must be adapted to the canonical schema. Backup export and embedded PDF export are egress boundaries that must emit canonical inner documents and distinguish transport-envelope versions.

The gateway proposal in §20.11 is therefore necessary but not sufficient by itself: persistence needs a canonical-only guard; cache population must occur after migration; backup/embedded restore need explicit failure atomicity; and all constructors/adapters must stop defaulting to or propagating Schema v1 after the NPP transition.

**Scope limitation:** the complete tracked Dart source inventory at the pinned commit was enumerated. The application document routes and all identified direct model/persistence call sites were inspected. No runtime database, user backup, external PDF, or real device state was examined. Tests were not run. No code, tests, CI, device build, database, or PDF output was changed or executed.

**Status:** document ingress/egress inventory — source-audited; direct bypasses — confirmed; gateway implementation, persistence guard, atomic restore semantics, and schema/provenance decisions — open. G02 remains open.


### 20.13 Canonical acceptance, atomic persistence, restore, and cache contract — proposed ownership and sequence

**Review date:** 2026-12-29. **Evidence baseline:** Run 1967 commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`; architecture proposal based on the bypass inventory in §20.12. This is a design decision proposal, not implementation authorization.

#### The governing separation

The four responsibilities must remain distinct. No component may silently absorb another component's authority.

| Owner | Owns | Must not own |
|---|---|---|
| LegacyDocumentCompatibilityGateway (Application boundary) | Source/envelope dispatch, version-specific decoding, provenance/profile classification, deterministic v1-to-NPP conversion, canonical structural validation, and production of a complete candidate plus provenance or a structured failure | Final whole-document acceptance, database writes, cache mutation, asset lifecycle finalization |
| S1 Document Core | The sole accept/reject decision for a complete proposed document state, including migrated/imported candidates; returns an explicit acceptance or rejection result | Legacy format decoding, file picking, backup envelope parsing, database transactions, cache management |
| Persistence | Durable storage of an S1-accepted canonical document; transactional writes, version/identity constraints, and durable migration/quarantine records | Interpreting v1 geometry, applying coordinate transforms, independently accepting a candidate |
| Canonical document cache | A derived in-memory view of successfully committed canonical documents, updated only after durable commit | Acting as a source of truth, accepting candidates, containing legacy/unvalidated objects, or being updated optimistically before commit |

The gateway's validation is a technical precondition; it is not S1 acceptance. S1 acceptance is the domain authority; it is not proof that the database commit succeeded. Persistence commit is the durability boundary. Cache publication follows that commit.

#### Required single-document write sequence

1. **Receive source/candidate.** A source adapter supplies source bytes/map and provenance. A normal editor command supplies a proposed canonical document state.
2. **Decode and canonicalize.** For legacy input, the gateway dispatches by the inner schema version, classifies the legacy profile, converts exactly once, and returns a canonical NPP candidate with provenance. For already-canonical input, it verifies the target version and does not transform it again.
3. **Validate complete candidate.** The gateway checks structural and numeric invariants, finite geometry, required fields, supported element payload boundaries, and migration invariants. It returns no partial document.
4. **Request S1 decision.** Submit the complete canonical candidate to S1. Only S1 may accept or reject it. Rejection stops the flow; no durable document row or visible cache entry is created/updated.
5. **Commit through Persistence.** Persistence accepts only a canonical candidate accompanied by the successful S1 acceptance result (or an equivalent unforgeable internal accepted-state handoff). In one database transaction, it writes the document and its migration provenance/version metadata, and any related relational records that must remain consistent.
6. **Publish cache after commit.** Only after the transaction reports success may the canonical cache be replaced/updated. If commit fails, cache remains unchanged and the caller receives a persistence failure.
7. **Return committed result.** The caller receives a result distinguishing S1 rejection, validation/migration failure, persistence failure, and successful durable commit. Do not report a save/import as successful merely because S1 accepted it.

#### Required read and lazy-migration sequence

For a SQLite row, the cache is checked first only if it is already known to contain canonical committed records. On a cache miss:

1. Read the original row without mutating it.
2. Decode/migrate through the gateway.
3. Submit the complete canonical candidate to S1 for acceptance.
4. Persist the accepted canonical row and migration provenance atomically, preserving a recoverable copy/record of the original source until commit succeeds.
5. Add the committed canonical document to the cache only after commit.
6. Return the canonical document.

A row that is malformed, unsupported, or provenance-ambiguous must not enter the cache or editor. Preserve it in a quarantine/recovery path with a reason and source payload. Do not let one invalid row silently disappear from a backup or be interpreted as a valid empty document.

**Read failure policy:** a failed row must be surfaced as a structured per-record failure. A list API must not silently return a partial list as if it were complete. The caller may display usable canonical documents alongside explicit quarantined-record diagnostics, but the result type must make partial availability unmistakable. Whether the UI blocks all document access when any row is quarantined is a product decision; the storage layer must preserve and report the distinction.

#### Backup and embedded-project restore: batch atomicity

**Recommended default: all-or-nothing document import for one backup file or one embedded project.** If any required document fails decoding, migration, S1 acceptance, or durable commit, the import must not publish a partial set of documents as a successful restore. If a future product flow explicitly offers partial recovery, it must be a separately named and user-confirmed mode with a per-record report; it must not be the silent default.

Use a staged restore protocol:

1. Validate the outer transport envelope independently from each inner document schema version.
2. Decode all document payloads through the same gateway; classify and canonicalize each.
3. Stage referenced asset bytes in a temporary, isolated area. Validate size/type/integrity and resolve paths without mutating existing assets or overwriting live files.
4. Submit each complete canonical document to S1. Any rejection aborts the default batch.
5. Begin one database transaction for the document set and related migration/provenance records. Prepare the staged asset references so no committed document points to an unavailable asset.
6. Commit the database transaction; only then publish the resulting canonical documents to the cache and report success.
7. Finalize staged assets and clean temporary data. If asset promotion and database commit cannot be made one atomic primitive, use immutable/content-addressed asset names plus a durable staging/commit journal and startup reconciliation. Orphaned staged assets may be garbage-collected only after proving that no committed document references them.

A SQLite transaction cannot make ordinary filesystem writes atomic with database writes. Therefore do not claim strict cross-resource atomicity. The required guarantee is **logical atomicity and recoverability**: no visible/cache-published document may reference a missing asset; failed imports preserve the original backup/project payload; and interrupted staging/commit is reconciled deterministically without deleting referenced assets.

For backup export, take a consistent snapshot of canonical committed documents and their referenced asset bytes. Serialize only canonical inner document schema versions. The outer backup envelope has its own version and must never be treated as the inner schema version. Export must fail explicitly if the snapshot contains a noncanonical/quarantined record that the selected export mode cannot represent safely.

For embedded PDF export, build the attachment only from a canonical committed/editor state accepted by S1. Include explicit transport-envelope version, inner document schema version, and asset manifest/provenance. Never serialize an unaccepted in-flight editor candidate as though it were durable canonical state.

#### Cache consistency and concurrency rules

- Cache is populated only from canonical records that have completed the acceptance and persistence path.
- A failed write, migration, restore, or delete leaves the previous cache view unchanged.
- After a successful transaction, update the cache from the committed canonical value, not from the pre-commit mutable input object.
- Serialize conflicting writes to the same document identity or use optimistic revision checks; prevent stale editor saves from overwriting a newer committed revision.
- Coordinate concurrent initial reads and writes. The current `_allPending` single-flight read must not race with a save and later publish an obsolete snapshot over a newer cache state.
- Cache invalidation/reload must occur after transaction completion. A cache miss must never trigger direct `ExamDocument.fromMap` outside the gateway.
- Delete must follow the same ordering: durable delete first, then cache removal. A failed database delete must not remove the cached document.
- Cache is disposable. On process restart, rebuild it only from canonical committed storage through the gateway/validation policy.

#### Failure taxonomy and recovery minimum

The public application result should distinguish at least:
- unsupported outer transport version;
- unsupported inner document schema version;
- malformed or truncated source payload;
- unknown/ambiguous legacy compatibility profile;
- invalid/non-finite geometry or invalid canonical structure;
- S1 rejection (with domain rejection details);
- asset staging/validation failure;
- database transaction/commit failure;
- interrupted restore requiring reconciliation;
- stale revision/concurrent modification.

Every failure must retain the original source payload or a durable recovery reference until successful migration/commit is confirmed. A retry must be safe: already-canonical records are not transformed again, and repeated processing of the same source/rule is deterministic.

#### Required invariants and acceptance criteria

1. No legacy or unaccepted document is persisted in the canonical document table or published in the canonical cache.
2. S1 is the only whole-document accept/reject authority.
3. Persistence cannot write without a canonical target version and successful S1 acceptance handoff.
4. Cache changes only after successful durable commit.
5. A failed single-document write leaves the prior durable row and cache unchanged.
6. A failed default backup/project restore leaves no partially published document set; original source remains recoverable.
7. Asset staging never overwrites a live referenced asset; interruption recovery cannot delete referenced bytes.
8. Backup and embedded-PDF transport versions remain independent of inner document schema versions.
9. Migration provenance is committed consistently with the migrated document; a migration cannot be recorded as complete before the canonical document commit.
10. Concurrent save/read/restore operations cannot publish stale cache snapshots or silently overwrite newer document revisions.
11. All read/write/delete/export/import paths use these same ownership and ordering rules.
12. No claim of cross-resource atomicity is made unless the implementation provides and verifies it.

#### Open contract details before implementation

- Define the exact S1 acceptance request/result and how Persistence verifies the accepted-state handoff.
- Decide whether migration provenance and quarantine payloads live in dedicated tables, a versioned document envelope, or both. Do not put provenance in arbitrary element content.
- Define document revision/conflict semantics and transaction boundaries for bulk restore.
- Define the staged-asset journal, crash-recovery procedure, and safe orphan cleanup policy.
- Define how the UI presents quarantined records and whether a partial-read result is allowed in ordinary browsing.
- Approve target NPP schema version and transport-envelope versions independently.
- Design tests for transaction rollback, S1 rejection, asset failure, process interruption/reconciliation, cache publication ordering, concurrent read/write, duplicate retry, and full backup restore.
- Confirm whether a full-backup restore replaces all existing documents or imports/merges by identity; the transaction contract must encode that policy explicitly.

**Recommendation:** adopt this separation and ordering as the governing contract. In particular, S1 acceptance precedes persistence; Persistence commits atomically within its database boundary; cache publication follows commit; and backup/project restore uses staged assets plus one batch transaction and recoverable reconciliation. Do not attempt to make the gateway itself own transactions or S1 acceptance.

**Status:** ownership and sequence — proposed; S1 handoff, revision/conflict policy, provenance/quarantine storage, asset journal, restore merge semantics, and test fixtures — open. No implementation or tests were authorized or performed.


### 20.14 Restore modes, identity collisions, embedded-project import, and stale-editor conflicts

**Review date:** 2026-12-29. **Evidence baseline:** Run 1967 commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`; source-only review. This section resolves the restore/conflict policy left open in §20.13. It is a proposed contract, not implementation authorization.

#### 1967 behavior confirmed from source

| Route | Observed behavior | Consequence |
|---|---|---|
| Backup export | `BackupService.exportBackup()` calls `ExamDatabase.all()` and serializes every returned document, including referenced image/background/logo bytes. The outer envelope is `professional_exam_editor_backup`, version 1. | The exported backup represents the full document collection returned by the database, not a selected subset. |
| Backup import | `BackupService.importBackup()` iterates the backup documents and calls `ExamDatabase.save(ExamDocument.fromMap(map))` for each one. It does not compare IDs/content or ask for a conflict policy. | Import is incremental and non-atomic; matching IDs are silently replaced because `ExamDatabase.save()` uses SQLite `ConflictAlgorithm.replace`. Documents absent from the backup remain untouched. |
| Persistence identity | `exams.id` is the primary key. `save()` replaces a row with the same ID and updates the cache. There is no revision column or expected-revision check. | The current database has identity-based last-write-wins behavior, not conflict detection. |
| Normal new exam creation | The home flow explicitly offers independent creation or overwrite of a matching grade/subject/type record. Overwrite requires a second confirmation and reuses the previous ID and creation date. | This is an explicit product-level overwrite choice; it must not be confused with an import collision rule. |
| Embedded PDF project import | The PDF import flow starts with a newly generated temporary document ID. `_restoreEmbeddedProject()` restores the embedded content/assets, then the caller installs its pages and metadata into the current editor state and saves through that current document identity. The embedded project's original document ID is not adopted. | The current user-facing PDF import flow behaves as creation of a new local document, not replacement of the source document or an existing record with the embedded ID. |
| Generic third-party PDF import | Imported pages are added to the current import editor, whose identity was generated for that import flow. | It also behaves as creation of a new local document. |
| Concurrent/stale editor saves | The editor saves a full document through `ExamDatabase.save()`; neither the editor nor database carries a revision token or checks whether the persisted document changed since the editor opened. | A stale editor can silently replace a newer full-document state. |

**Evidence limits:** this review inspected the pinned source only. It did not inspect a live database, actual backup files, or real user documents, and did not run tests. The code's current behavior is evidence, not a recommendation to preserve that behavior.

#### Recommended restore semantics

Use two explicitly named restore modes. **Merge is the safe default; replace-all is an explicit destructive operation.**

1. **Merge restore (default):** preserve documents already on the device; add backup documents whose IDs do not exist locally. For a matching ID:
   - If the existing and incoming canonical document states are equivalent, treat the incoming record as an idempotent no-op.
   - If they differ, raise an identity collision. Do not silently overwrite either version.
   - Offer explicit resolution: keep the local version; replace it with the backup version after a clear confirmation; or restore the backup version as a separate copy with a newly assigned document ID.
2. **Replace-all restore (explicit):** replace the complete local document collection with the complete validated backup set. Require a clearly worded confirmation that existing local documents not present in the backup will be removed. This mode is appropriate when the user intends an exact collection-level restore, such as restoring onto a device whose current collection should be discarded.
3. Both modes use the all-or-nothing batch protocol in §20.13. The selected mode and its outcome must be visible to the caller. No document or cache state is published as successfully restored until the database transaction commits and asset references are recoverable.
4. A backup that contains duplicate document IDs within itself is invalid for ordinary restore. Do not let iteration order decide which copy wins. Report the duplicate IDs and reject the batch unless a separately designed recovery flow explicitly resolves them.

**Identity-collision comparison:** do not compare raw serialized JSON alone. Restored asset paths are newly allocated and therefore differ even when the underlying asset bytes are identical. Compare canonical document semantics and referenced asset content fingerprints, while excluding storage-location-only differences. The fingerprint contract must be versioned and deterministic. If equivalence cannot be established safely, classify the record as a conflict rather than guessing.

#### Embedded PDF project identity

The default PDF project import operation should continue to mean **import as a new document**, but the implementation contract must make that identity rule explicit:

- Allocate a fresh local document ID for the imported project; never adopt the embedded source ID as the local primary key.
- Preserve the embedded document's user-facing content and metadata (title, subject, grade, language, document type, page content, and sheet settings) subject to validation and the current import flow's explicit product constraints.
- Retain the source document ID as import provenance, not as the new local identity. If the source ID collides with a local ID, this must not cause replacement.
- If a future workflow offers “replace the currently open document with this embedded project,” make it a separate explicit action with confirmation and the same stale-revision guard as an ordinary editor save. It must not be inferred from matching embedded IDs.

This preserves the existing mental model of selecting a PDF to import as a new local item, while preventing an attachment from silently taking ownership of an unrelated local record.

#### Stale-editor and concurrent-write contract

Adopt optimistic concurrency at the Persistence boundary:

- Each committed document has a monotonically increasing local revision (or an equivalent opaque concurrency token) managed by Persistence, not by E1 or by user-editable document content.
- When an editor opens a document, it receives the committed revision it is editing. A save submits the document ID and expected revision.
- Persistence commits only if the stored revision still equals the expected revision; successful commit advances the revision atomically with the document write.
- If the revision differs, return a structured stale-revision conflict and leave the durable row and cache unchanged. Do not silently retry a full-document replacement using the newer revision.
- The application then offers an explicit resolution path: reload the latest version and discard local edits; compare/reconcile changes if a merge capability exists; or save the local work as a separate copy with a new ID. “Overwrite latest” may exist only as a deliberate, confirmed user action that rechecks the current revision at commit time.
- Autosave follows the same rule. It must never bypass conflict detection merely because the save was initiated in the background.
- Bulk restore and explicit replace operations must coordinate with open editors. A restore that changes/removes an open document invalidates its prior revision token, so the next stale editor save is rejected rather than resurrecting or overwriting old content.

A monotonically increasing revision must not be reset to an earlier value when restoring an older backup over an existing identity. For a replacement of an existing ID, Persistence advances the local revision from the current committed value. A newly imported copy starts a new local identity/revision lineage. Backup provenance may retain the source revision for diagnostics, but source revision is not authoritative for the destination database's concurrency token.

#### Architecture decision versus user-experience decision

| Concern | Architectural invariant | Product/UI choice |
|---|---|---|
| Backup restore | Explicit merge or replace-all mode; atomic batch; no silent ID collision overwrite | Which mode is preselected (recommend merge), confirmation wording, summary of added/skipped/conflicting/removed records |
| Same ID, different content | Never resolve by iteration order or last-write-wins; require a declared resolution | Keep local, replace from backup, or restore as a copy |
| Embedded PDF project | Fresh local identity by default; embedded source ID is provenance only | Whether to add a separate “replace current document” action later |
| Stale editor | Revision-checked conditional write; conflict leaves committed state/cache unchanged | Reload, compare/reconcile, save as copy, or explicitly confirmed overwrite |
| Restore while editor is open | Old editor token becomes stale; cannot silently resurrect replaced/deleted state | Notify user immediately or surface conflict on the next save |

#### Required acceptance tests before implementation is considered complete

- Merge adds documents with new IDs and preserves unrelated local records.
- Merge of the same backup twice is idempotent when canonical state and asset fingerprints match.
- Same ID with different content produces a conflict and never silently overwrites.
- Restore-as-copy allocates a new ID and retains source identity as provenance.
- Replace-all removes records absent from the backup only after explicit mode selection and successful batch commit.
- Duplicate IDs inside one backup reject the batch.
- Asset-path differences with identical asset bytes do not create false content conflicts.
- Embedded PDF import creates a fresh local ID even when its embedded ID matches an existing document.
- Explicit replace-current flow, if introduced, requires confirmation and expected-revision validation.
- Two editors opened at revision N: the first successful save advances to N+1; the second save using N is rejected without changing row/cache.
- Restore/replacement/deletion invalidates an open editor's prior revision token.
- Failed batch restore leaves the pre-restore document collection and published cache unchanged.

**Recommendation:** adopt merge as the default backup restore, with a separately confirmed replace-all mode. Treat differing content under the same ID as a conflict, not an overwrite. Treat embedded PDF project import as a new local document with a fresh ID. Add optimistic revision checks to every full-document save, including autosave. These rules preserve local work, make repeat imports predictable, and close the stale-editor data-loss path without conflating architectural guarantees with UI wording.

**Status:** source behavior — confirmed; restore modes, collision rules, PDF identity, and revision policy — recommended and recorded as proposed contract; no code or tests changed or run.


### 20.15 E1 scope correction — geometry ownership versus document migration

**Purpose:** Correct the scope of this E1 development record. The investigations in §§20.9–20.14 exposed cross-component migration and persistence concerns, but their presence here does not make those concerns E1 responsibilities. This section is the controlling scope clarification for those earlier exploratory sections wherever their wording could imply otherwise.

#### 1. Ownership ruling

| Concern | Owner | E1's legitimate contribution |
|---|---|---|
| Canonical page geometry, NPP semantics, page origin/axes, page-space element rectangles, viewport transform | **E1** | Own and specify the geometry contract; provide the page-mapping mathematics needed to preserve geometry. |
| Decode Schema v1, identify source schema/profile, orchestrate version dispatch, run one-time conversion, prevent double migration, and produce canonical document input | **Application compatibility/migration boundary** | Supply the legacy geometry facts and target geometry mapping contract. E1 does not own the gateway or migration lifecycle. |
| Whole-document structural/semantic acceptance or rejection | **S1 Document Core** | Consume only the relevant geometry invariants; E1 must not accept the whole document. |
| Database writes, transactions, backup/restore atomicity, cache consistency, revisions, and persistence conflicts | **Persistence** (with Application orchestration where required) | No ownership. E1 must not define or implement these mechanisms. |
| Backup package and embedded-project transport envelopes; PDF/print serialization and output mapping | **Application transport boundary / S5 PDF & Print**, according to the operation | E1 defines the page geometry that output must preserve, but does not own transport, backup, or PDF serialization. |

#### 2. What E1 must finish for G02

E1's G02 responsibility is limited to a precise, testable geometry contract:

1. Define NPP page dimensions and page-space geometry, including top-left origin and positive X-right / positive Y-down conventions.
2. Define the relationship between page-space geometry and the E1 viewport transform. Zoom, pan, device density, orientation, and available screen size must not mutate canonical geometry.
3. Specify how a legacy 595 × 842 page-space rectangle is mapped to a target NPP page geometry when the compatibility boundary requests that mapping. The mapping must state its source plane, target page dimensions, uniform/non-uniform scaling policy, alignment/offset, and treatment of page-space text metrics that E1's geometry contract explicitly owns.
4. Explicitly identify coordinate spaces that are **not** page-space geometry and must not be transformed by the page mapping (for example geometry-engine local canvases, matrix cell coordinates, chemistry semantics, asset bytes, and arbitrary element payload values).
5. Define numeric invariants: finite binary64 geometry, no editing/persistence rounding, and rounding only at output boundaries that require raster pixels.
6. State the inputs, outputs, and invariants of the geometry mapping so Application can invoke it without transferring migration ownership to E1.

E1 does **not** need to implement schema decoding, document-wide migration, provenance storage, migration idempotency, quarantine, backup restoration, database transactions, cache updates, conflict resolution, or S1 acceptance in order to complete its own G02 work.

#### 3. Corrected interpretation of §§20.9–20.14

- **§20.9:** Retain as supporting evidence for the legacy-to-NPP *page geometry mapping*. The proposed mapping is a geometry proposal to be validated against E1's contract; it is not an E1-owned migration implementation.
- **§20.10:** Retain only as source/test evidence about legacy page profiles and cases that the geometry mapping must account for. The complete migration test plan belongs to Application and the relevant system owners.
- **§20.11:** The LegacyDocumentCompatibilityGateway proposal belongs to the Application boundary. It is not an E1 component, E1 deliverable, or E1 closure dependency except that it consumes the geometry mapping contract E1 supplies.
- **§20.12:** The ingress/egress, backup, restore, and bypass inventory is a cross-component audit. It is not an E1 implementation checklist. Its findings must be assigned to the actual owning components in their development records.
- **§20.13:** S1 acceptance, Persistence transactions, cache consistency, and atomic restore contracts belong to S1/Persistence/Application. They are not E1 contracts.
- **§20.14:** Backup merge/replace semantics, identity collisions, embedded-project identity, and stale-editor concurrency belong to Application/Persistence and product-level interaction decisions. They are not E1 contracts.

These sections are preserved as investigation evidence so their findings are not lost. Their presence in this file must not be read as a transfer of ownership to E1. They should be moved or summarized in the relevant owner records when those records are maintained; do not duplicate their full content across E1 documentation.

#### 4. Corrected G02 closure boundary

G02 may close from the E1 perspective when the E1-owned geometry contract and mapping specification above are complete and supported by appropriate geometry-level evidence. It must **not** remain open merely because the Application migration gateway, S1 acceptance integration, Persistence transaction/restore work, backup UX, or cache/concurrency implementation has not yet been completed.

Conversely, E1 must not claim that the product-wide v1-to-NPP migration is complete just because its geometry mapping is specified or tested. Product-wide migration has its own Application/S1/Persistence acceptance criteria and must be tracked by those owners.

The earlier wording in §20.6 that made the entire versioned migration design a prerequisite for G02 closure is narrowed accordingly: G02 requires E1's page-mapping contract and geometry validation, not the design or implementation of the whole migration pipeline. Cross-component integration remains a separate dependency and release-readiness concern.

**Status after this correction:** E1 owns the geometry contract and its mapping specification only. Application owns migration orchestration. S1 owns whole-document acceptance. Persistence owns durable state and consistency. §§20.9–20.14 remain supporting audit material, not E1 scope. No source code, tests, CI, APK, device state, or PDF output was changed or executed by this documentation update.


### 20.16 G02 E1 closure boundary — criteria separated from product migration

This section makes the G02 closure rule operational and resolves any remaining ambiguity between the earlier exploratory migration work and E1's actual deliverable.

**E1 deliverable:** a framework-independent page-geometry contract and its mapping interface. It defines the meaning of page dimensions and element rectangles in NPP, page origin/axes, finite numeric domain, the NPP-to-viewport forward/inverse transform, and the explicit page-space mapping information that the Application compatibility boundary may call when converting a known legacy page profile.

**Not an E1 deliverable:** a schema-version dispatcher, document migration service, backup or embedded-project importer, provenance database, quarantine workflow, S1 acceptance implementation, persistence transaction, cache/revision mechanism, or PDF/print serializer.

**Legacy mapping status:** the uniform contain-fit mapping in §20.9 is a candidate derived from the observed Run 1967 rendering/export behavior for the known effective 595 × 842 plane. E1 may specify and validate the geometric mapping contract and its invariants. Application decides when to invoke it as part of a versioned migration. The formula must not be applied to an unknown profile, and it does not reconstruct source-PDF dimensions lost during legacy normalization. Non-default serialized page dimensions remain a compatibility-classification question for Application; E1 must not infer that they represent rendered custom page sizes.

**G02 completion evidence is scoped to geometry:** geometry-level unit and transform tests, fractional round trips, inverse-transform behavior within documented tolerances, page-size independence from viewport, and proof that view operations do not rewrite canonical values. PDF output equivalence, importer edge cases, migration idempotency, batch atomicity, backup conflict behavior, and persistence recovery remain separate integration/system acceptance evidence.

**Controlling status:** G02 is an E1 geometry requirement. Product-wide v1-to-NPP migration is a separate cross-component workstream. Neither may be used as a substitute for the other's completion evidence.


### 20.17 G02 — NPP page geometry and page-to-viewport transform contract

**Review date:** 2026-12-29. **Evidence baseline:** Run 1967 commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`, plus the current E1 scope decisions in §§20.15–20.16. **Review mode:** source and contract design only; no production code or tests changed or executed.

#### A. Canonical page-space model

For every page in a new-schema document, E1 defines one canonical page-local coordinate space:

- **Unit:** NPP, where 1 NPP = 1/72 international inch.
- **Origin:** the page's top-left corner.
- **Axes:** +X points right; +Y points down.
- **Page dimensions:** finite, strictly positive `widthNpp` and `heightNpp`.
- **Point:** a pair `(xNpp, yNpp)` measured from the page origin.
- **Rectangle:** `(xNpp, yNpp, widthNpp, heightNpp)`; its top-left is `(xNpp, yNpp)`, right = `xNpp + widthNpp`, and bottom = `yNpp + heightNpp`. Width and height must be finite and non-negative at the geometry primitive boundary; element-specific rules may require strictly positive extents.
- **Ownership:** every element rectangle is expressed in the coordinate space of exactly one page. It is not stored in screen, widget, canvas-pixel, or PDF coordinates.

Page dimensions describe the document's physical page geometry. They are not inferred from the current device, available viewport, zoom factor, or export resolution. A landscape page is represented by its own width and height; it is not represented by stretching portrait geometry.

E1 geometry primitives must be framework-independent. Flutter `Offset`, `Rect`, `Size`, `Matrix4`, and PDF-library types may be adapters at the Presentation or S5 boundaries, but they are not canonical domain types.

#### B. Separate coordinate spaces

The contract distinguishes these spaces explicitly:

| Space | Unit and meaning | Owner / permitted use |
|---|---|---|
| Page space | NPP; persistent page and element geometry | E1 canonical geometry |
| Viewport space | Flutter-independent logical display units (logical pixels in the Flutter adapter); origin at the viewport's top-left, +X right, +Y down | Presentation adapter; temporary rendering and pointer coordinates |
| Physical raster space | integer device/output pixels | Rendering/export boundary only; device pixel ratio and raster rounding apply here |
| PDF output space | units and page box defined by S5's selected PDF format | S5 only; never feeds back into page geometry |
| Element-local space | a specialist element's own internal coordinate system, such as geometry canvas coordinates or matrix cell layout | owning specialist engine; not page space |

A viewport coordinate is not a persisted document coordinate. A physical raster pixel is not a viewport logical unit. PDF output coordinates are not NPP merely because both may use a 1/72-inch convention.

#### C. Forward and inverse page-to-viewport mapping

E1 defines a 2D affine mapping from page space to viewport space. For the G02 baseline page camera (fit, zoom, and pan; with page-view rotation fixed at zero), the transform is a uniform scale plus translation. The general rotated form below is retained only as mathematical background and is not part of the current G02 capability:

```
vx = s * ( cos(theta) * x - sin(theta) * y) + tx
vy = s * ( sin(theta) * x + cos(theta) * y) + ty
```

where:
- `(x, y)` is an NPP page-space point;
- `(vx, vy)` is a viewport-space point;
- `s` is a finite, strictly positive viewport scale;
- `theta` is fixed at zero for the current G02 baseline; non-zero page-view rotation is excluded from this contract;
- `(tx, ty)` is the viewport translation after fit/centering and camera pan.

The transform is a view value, not document data. The forward operation is used to render page geometry. The inverse operation maps pointer/touch positions back to page space for hit testing and editing. For the above transform:

```
x = ( cos(theta) * (vx - tx) + sin(theta) * (vy - ty)) / s
y = (-sin(theta) * (vx - tx) + cos(theta) * (vy - ty)) / s
```

The implementation may store a general affine matrix for composition, but the page camera must not introduce skew, reflection, or non-uniform scaling. Such transforms distort the page and are not valid substitutes for changing page dimensions/orientation. Perspective transforms are outside G02.

The transform must be invertible. Non-finite coefficients, zero/negative scale, singular matrices, or a transform whose inverse is numerically unusable must be rejected rather than silently approximated. The numerical acceptance threshold for near-singular transforms is an implementation-level, documented tolerance; it must not be an unexplained global rounding constant.

#### D. Fit, zoom, pan, resize, and device density

- **Fit:** choose the largest positive uniform scale that fits the oriented page inside the available content viewport, subject to any explicit UI maximum. Center the transformed page in that viewport. Insets and safe areas are applied when calculating the available viewport, not by changing page geometry.
- **Zoom:** compose a camera scale around the gesture's focal viewport point. The page point under the focal point remains stationary during the zoom, except where the UI intentionally applies a constrained/bounded interaction.
- **Pan:** changes only viewport translation. It never changes page or element coordinates.
- **Viewport resize/orientation change:** recompute fit/centering and the view transform from the new viewport dimensions. Do not rewrite page dimensions or element rectangles.
- **Device pixel ratio:** excluded from page-to-viewport geometry. It is applied only when converting viewport output to physical raster pixels.
- **Page switching:** each page has its own dimensions and page-space geometry. Recompute or select the appropriate view transform for the selected page; do not assume all pages share 595 × 842 or a single reusable fit matrix.
- **Clipping:** the viewport may clip the rendered page to its visible bounds. Clipping is not geometry mutation.

A user gesture that edits an element follows the inverse mapping to obtain a page-space candidate. The editing command then applies the element's own movement/resize constraints and submits the candidate geometry through the owning application/document flow. The camera transform itself must never be serialized.

#### E. Numerical invariants and round-trip behavior

All canonical page dimensions, points, and rectangle values are finite binary64 values. Geometry calculations retain fractional values; no integer rounding, decimal formatting, quantization, or viewport-dependent snapping is written back during ordinary editing, command processing, persistence, or restoration.

The following invariants apply:

1. Forward then inverse mapping returns the original page point within a documented absolute-plus-relative floating-point tolerance for the tested scale/rotation/translation range.
2. Inverse then forward mapping returns the original viewport point within the corresponding tolerance.
3. Transform composition and inversion reject non-finite or non-invertible inputs.
4. Changing only viewport size, fit, zoom, pan, orientation of the display, or device pixel ratio leaves canonical page dimensions and element rectangles byte-for-byte/value-for-value unchanged.
5. Rasterization may map to integer pixels only at the raster boundary, using a specified rounding policy. The rounded raster result must not replace the source NPP geometry.
6. Geometric comparisons use operation-specific tolerances. Hit-testing boundary inclusion, snapping, and visual handle tolerances are separate interaction policies; they must not redefine stored rectangle coordinates.

The page-geometry primitive does not silently clamp an element rectangle to page bounds. Rendering may clip it; explicit move/resize commands may enforce product constraints. Whether a complete document is acceptable when an element lies outside the page is a document-validation/S1 policy, not an implicit side effect of coordinate conversion.

#### F. Legacy page mapping interface — E1 boundary only

The legacy compatibility boundary may call an E1 mapping operation only after Application has identified a supported legacy geometry profile. The E1 operation receives explicit source-plane dimensions, target NPP page dimensions, and a declared fit/alignment policy; it returns a deterministic page-space mapping (uniform scale and X/Y offset) plus the mapped page-space rectangle values or an equivalent transform descriptor.

The E1 mapping operation:
- does not inspect schema versions, decode JSON, identify backup/PDF routes, classify unknown records, persist provenance, or decide whether migration is required;
- does not assume every Schema v1 record has a known profile;
- does not reinterpret unknown or non-default legacy page dimensions;
- does not parse arbitrary `content` payloads or transform element-local geometry, matrix cells, chemistry semantics, LaTeX, asset bytes, IDs, grades, or relationships;
- exposes the uniform geometry scale so the relevant owning engine can transform its own scale-dependent semantic properties (for example, E2 owns text font metrics); E1 does not become the owner of typography or specialist payloads.

The contain-fit formula in §20.9 remains a candidate for the specifically evidenced legacy effective 595 × 842 plane. Its use still requires geometry-level validation; it is not a universal Schema v1 rule. Application selects the profile and orchestrates conversion. E1 supplies only the geometric mapping operation and its invariants.

#### G. Evidence required before G02 can close

The E1-owned evidence set is limited to geometry-level tests and review:

- NPP page dimensions and rectangle validation, including fractional and invalid values;
- forward/inverse point round trips over representative positive scales and translations (with `theta = 0`);
- fit/center calculations for portrait and landscape pages and multiple viewport sizes;
- zoom-at-focal-point and pan invariants;
- page switching when page dimensions differ;
- proof that viewport resize, device density, zoom, and pan do not mutate canonical page geometry;
- legacy mapping tests for the explicitly supported 595 × 842 profile, including exact target dimensions, fractional output, and excluded/unknown profiles;
- boundary tests distinguishing geometric clipping, element placement constraints, and document acceptance.

These tests have not been authored or executed in this review. No production implementation is claimed. The Flutter code in Run 1967 is evidence of current behavior only: zoom mode computes a fit scale from fixed 595 × 842 constants, centers with a translation matrix, and delegates interaction to `InteractiveViewer`; normal mode computes a width-based scale. It does not establish a reusable NPP transform contract, inverse mapping for editing, or support for per-page dimensions. See `exam_editor_page.dart` around the zoom `LayoutBuilder` and normal-view scale calculation.

**Status:** This section defines the proposed E1 geometry contract at design level. G02 remains open until the contract is reviewed/accepted and the scoped geometry evidence is produced. This review does not authorize production code changes, migration implementation, or changes to PDF/print behavior.


### 20.18 G02 design review — transform composition, coordinate frames, and page-specific fit

**Review date:** 2026-12-29. **Scope:** E1-owned geometry contract only. **Evidence:** §20.17 and the Run 1967 implementation at commit 217a9cb4169d6d64522e8ecfdbcd16417408a039. No code or tests changed or executed.

This review does not expand E1 into migration, PDF/print, persistence, or specialist-engine ownership. It tightens the geometry contract where an abstract affine formula could otherwise leave implementation-critical ambiguity.

#### A. One effective transform, even if implemented in stages

The page-to-viewport transform in §20.17 is the **effective composite mapping**, not a requirement that every renderer store one matrix object. An implementation may distribute work across a base page-to-logical-unit conversion, page-fit layout, and interactive camera transform, provided their ordered composition is mathematically equivalent to one well-defined invertible mapping.

The contract must make the following factors explicit:

1. viewport-derived mapping from NPP page dimensions to logical viewport dimensions; no fixed NPP-to-logical-pixel conversion constant is defined;
2. page orientation and any supported view rotation;
3. uniform page-fit scale and centering offset;
4. interactive zoom and pan;
5. viewport-local origin/offset.

The composite forward mapping is the only mapping used to reason about rendered page positions. The inverse must undo the same factors in reverse order. No interaction handler may invert only the interactive camera while forgetting a scale or offset already applied by the page layout.

This distinction matters in Run 1967: the _buildPaperCanvas(scale) method applies scale to the canvas dimensions and element positions, while zoom mode separately applies a TransformationController matrix through InteractiveViewer. The current implementation therefore distributes the effective transform across layout and camera state. That is not inherently wrong, but any future inverse mapping must account for both stages. The current code is evidence of this composition pattern, not proof that the proposed NPP transform has been implemented.

#### B. Coordinate-frame contract

Every transform input and output must identify its frame:

- **Page-local:** NPP, origin at the page top-left.
- **Canvas-local:** the local coordinate frame of the rendered page child; it may be an implementation adapter and must not become persisted geometry.
- **Viewport-local:** logical display units relative to the actual interactive viewport's top-left.
- **Global/screen:** framework or operating-system coordinates; these must first be converted to the matching viewport-local frame before applying the page inverse.

Safe-area insets, page-tab height, toolbars, surrounding padding, and viewport placement affect the viewport's origin or available size. They are not page-space offsets. The contract must not apply an inset twice: either the viewport is defined after the relevant inset/layout allocation, or the origin offset is represented in the mapping, but the two approaches must not be mixed.

A pointer position is valid for inverse mapping only after it has been converted to the same viewport-local frame used by the forward transform. Mixing global pointer coordinates with a viewport-local matrix is invalid even if the numerical values appear plausible.

#### C. Composition and focal-point zoom

The effective mapping must define a single composition order. In conceptual form:

viewportPoint = viewportOrigin + pan + zoomAbout(focalPoint, fitAndUnitMap(pagePoint))

This is descriptive, not a mandated API or matrix storage format. The implementation must specify the equivalent matrix multiplication order and verify it with tests.

For zoom about a viewport focal point f, the page point currently under f must remain under f after the zoom, before any separately documented boundary constraint. This must be tested using the **full effective transform**, including page-fit scale and all origins/offsets. Merely testing the interactive zoom matrix in isolation is insufficient.

If panning or zooming is constrained by viewport/page bounds, the constraint may change the final camera translation or scale. It must never change canonical page geometry. The contract should distinguish this deliberate camera constraint from a failed inverse transform.

#### D. Page-specific fit and page switching

The page-fit transform is derived from the selected page's own NPP width and height, the current viewport's available content size, and the selected view orientation. A cached fit transform is reusable only when all of those inputs are unchanged.

Run 1967's _selectPage reuses one _zoomFitTransform under a code comment that all pages share the same paper geometry. The new contract explicitly rejects that assumption: pages with different dimensions require a newly derived fit transform (or a cache entry keyed by page geometry and viewport inputs). Page switching must not briefly render a differently sized page under a stale transform.

The fit rule must also state whether the page border/shadow is included in the fitted bounds. The canonical page rectangle remains the declared NPP dimensions; decorative border, shadow, and surrounding UI are presentation extents and must not silently enlarge the document page.

#### E. Clarifications to the geometry evidence

Before G02 closure, tests must cover the following composite cases, not only isolated matrix arithmetic:

- forward and inverse mapping when viewport-derived fit scale, centering, zoom, and pan are all non-identity, using the full effective transform;
- pointer conversion from global to viewport-local coordinates, including non-zero viewport origin/insets;
- zoom around a focal point after page-fit scaling;
- viewport resize and orientation changes followed by inverse hit mapping;
- switching between pages with different portrait/landscape dimensions while zoom mode is active;
- proof that stale fit transforms are not reused when page geometry or viewport inputs change;
- clipping and decorative extents do not alter page bounds or mapped element geometry.

#### F. Review outcome and status

The §20.17 affine equations are mathematically suitable as the effective page-to-viewport mapping for the stated similarity-transform camera. The design was incomplete in three implementation-sensitive areas: transform factor composition, explicit coordinate-frame conversion, and page-specific fit invalidation. §20.18 resolves those contract ambiguities.

**G02 remains open.** This review neither accepts the contract as final nor claims implementation/test evidence. The next E1-only review should check the revised contract as a whole for internal consistency, especially the unit-conversion convention and the exact supported rotation/camera policy. No migration, PDF/print, persistence, or other-engine work is authorized or included.


### 20.19 G02 decisions — viewport scale convention and page rotation policy

**Review date:** 2026-12-29. **Scope:** E1 page geometry and page-to-viewport mapping only. This section resolves the two open design choices identified in §20.18. It does not authorize production implementation or work owned by other components.

#### A. NPP-to-viewport scale: viewport-derived, not a fixed unit conversion

There is no fixed numeric equivalence between one NPP and one Flutter logical pixel. NPP remains a physical document-geometry unit (1/72 international inch); viewport coordinates remain logical display units. The mapping scale is derived from the page dimensions and the available viewport, not from an assumed physical size of a logical pixel.

For an unrotated page with dimensions Wnpp × Hnpp and an available viewport Vw × Vh, the unconstrained fit scale is:

sFit = min(Vw / Wnpp, Vh / Hnpp)

The resulting page extent is (sFit × Wnpp, sFit × Hnpp), centered in the available viewport. Any explicit UI maximum scale may further constrain the chosen fit scale, but must not cause non-uniform scaling. Subsequent interactive zoom is a separate camera multiplier composed with this fit scale.

This convention means:
- device pixel ratio is not part of the page-to-viewport transform;
- physical raster dimensions are obtained later at the rendering boundary;
- changing device density alone does not change canonical NPP geometry;
- the viewport scale may differ between devices and viewport sizes without changing document values;
- there is no intermediate fixed NPP-to-logical-pixel conversion factor to apply twice.

The phrase "base unit conversion" in §20.18 is superseded by this clarification: there is no independent fixed conversion constant. The fit scale itself maps NPP values to viewport logical units; any later zoom is composed into that mapping.

#### B. Page orientation and view rotation

G02's baseline page camera uses **zero page-view rotation** (theta = 0). Portrait and landscape are represented by each page's own canonical width and height. A device/viewport orientation change causes the available viewport to change and the fit transform to be recomputed; it does not rotate the page's canonical coordinate axes or rewrite its geometry.

An arbitrary or interactive page-view rotation is not part of the current G02 contract. It may be introduced only through a separately specified E1 capability with explicit forward/inverse behavior, focal-point rules, fit-bounds calculation, and test evidence. It must not be inferred from device orientation or implemented as a hidden transform.

Accordingly, the baseline effective mapping is a uniform scale plus translation:

vx = s × x + tx
vy = s × y + ty

where s is positive and finite, and translation includes page centering and camera pan in the declared viewport-local frame. The inverse subtracts the same translation and divides by the same scale. Zoom is composed into s (or an equivalent ordered camera composition) while preserving the focal-point invariant defined in §20.18.

#### C. Resulting G02 contract status

These decisions close the two design ambiguities identified in §20.18:
1. NPP-to-viewport mapping is performed by a viewport-derived uniform fit scale, with no fixed NPP/logical-pixel equivalence.
2. The baseline camera has no page-view rotation; page orientation is represented by page dimensions, while viewport orientation changes trigger refit only.

The remaining G02 work is a consistency review of §§20.17–20.19 and the specification of concrete geometry-level test cases/tolerances. **G02 remains open** until its complete E1-owned contract and evidence criteria are internally consistent. No migration, PDF/print, persistence, S1 acceptance, or specialist-engine responsibility is added here.


### 20.20 G02 final consistency review — §§20.17–20.19

**Review date:** 2026-12-29. **Scope:** E1-owned page geometry and page-to-viewport contract only. **Review basis:** complete text of §§20.17–20.19, including the decisions in §20.19. No production code was changed and no tests were run.

#### A. Findings and corrections

1. **Rotation policy was inconsistent across sections.** §20.19 explicitly excludes page-view rotation from the current G02 baseline, while earlier wording in §§20.17–20.18 still treated optional rotation as part of the supported camera and required rotation-specific evidence. Those earlier statements are narrowed: G02 uses `theta = 0`; portrait and landscape are represented by each page's own dimensions. Non-zero page-view rotation is a separately specified future E1 capability, not a G02 requirement. The general affine equations remain mathematically descriptive, but their non-zero-rotation branch is not an acceptance target for this contract.
2. **The unit-conversion wording needed a controlling clarification.** There is no fixed NPP-to-logical-pixel conversion. The viewport-derived fit scale directly maps page-space NPP values to viewport-local logical units. Any interactive zoom is composed after fit and must preserve the focal-point invariant; it is not a second physical-unit conversion.
3. **Fit, zoom, and pan must be assessed as one effective mapping.** For the baseline camera, the effective mapping is `v = s·p + t`, where `s` is positive and finite, and `t` incorporates centering and camera translation. Zooming around a focal point generally changes both the effective scale and translation; merely multiplying the scale while leaving translation unchanged does not satisfy the focal-point invariant. The implementation may use staged transforms, but forward and inverse operations must use the exact same composition in reverse order.
4. **Page orientation and viewport orientation are distinct.** A page's portrait/landscape geometry comes from its own canonical dimensions. Device or viewport orientation changes only the available viewport and causes fit/centering to be recomputed. It does not rotate the page or its coordinate axes.
5. **The page-fit inputs must be valid.** Fit calculation requires finite, strictly positive page dimensions and finite, strictly positive available viewport dimensions. Invalid inputs must be rejected or handled by an explicitly documented non-geometry UI state; they must not yield zero, negative, infinite, or NaN scales. An optional UI maximum scale may cap the fit scale uniformly, but cannot introduce non-uniform scaling.

#### B. Consolidated baseline equations

For page dimensions `Wnpp × Hnpp` and available viewport dimensions `Vw × Vh`, with all four values finite and strictly positive:

```
sFit = min(Vw / Wnpp, Vh / Hnpp)
sBase = min(sFit, sUiMax)   // only when an explicit finite positive UI maximum exists
txFit = (Vw - sBase * Wnpp) / 2
tyFit = (Vh - sBase * Hnpp) / 2
```

Without an explicit UI maximum, `sBase = sFit`. The baseline fit mapping is:

```
vx = sBase * x + txFit
vy = sBase * y + tyFit
```

Interactive zoom and pan compose a camera transform with this fit mapping. The final effective mapping remains a uniform scale plus translation. For any zoom focal point `f`, the page point that mapped to `f` before the zoom must still map to `f` after the zoom, unless an explicitly documented camera-bound constraint intervenes. The inverse must invert the complete effective mapping, not only the interactive camera stage.

#### C. Evidence scope after correction

The G02 geometry evidence must cover:
- finite/positive page and viewport dimensions, including invalid-input rejection;
- fit scale and centering for portrait and landscape page dimensions across different viewport aspect ratios;
- full-transform forward/inverse round trips with fractional page coordinates, non-identity fit, zoom, centering, and pan, using operation-specific absolute-plus-relative tolerances;
- focal-point preservation under zoom using the full effective transform;
- pan, viewport resize, viewport orientation change, and page switching without mutation of canonical NPP geometry;
- per-page fit invalidation when page dimensions or viewport inputs change;
- explicit exclusion of non-zero page-view rotation from G02;
- the separately scoped legacy 595 × 842 geometry mapping tests already defined in §20.17.F–G.

No test evidence is claimed by this review. These are design-level acceptance requirements, not executed results.

#### D. Final consistency outcome and status

After the corrections above, §§20.17–20.19 are consistent on the current G02 baseline: NPP is canonical page geometry; the page-to-viewport scale is viewport-derived rather than a fixed unit conversion; the baseline camera has zero page-view rotation; and fit, zoom, pan, and coordinate-frame offsets form one invertible effective mapping. Earlier references to optional rotation and a separate fixed base-unit conversion are superseded by this section and the corresponding clarifications in §§20.17–20.19.

**G02 remains open.** The design-level contract is now internally consistent, but closure still requires the scoped geometry tests and their evidence to be authored and executed, plus review of the resulting implementation against this contract. This review does not claim implementation, test, device, PDF, or print evidence. It does not transfer migration, S1, Persistence, S5, or specialist-engine responsibilities to E1 and does not authorize code changes.


### 20.21 G02 geometry test-case specification — design-level acceptance matrix

**Review date:** 2026-12-29. **Scope:** E1 geometry contract from §§20.17–20.20. **Purpose:** translate the approved design decisions into concrete, implementation-independent test cases and proposed numerical acceptance criteria. This section specifies tests; it does not claim that test code exists or that any test has been executed.

#### A. Test fixture conventions

Use deterministic fixtures with explicit values rather than relying only on device-derived dimensions:

- Page A: `W = 595.275590551 NPP`, `H = 841.889763780 NPP` (portrait A4).
- Page B: `W = 841.889763780 NPP`, `H = 595.275590551 NPP` (landscape A4).
- Page C: a deliberately non-A4 page, for example `W = 700.25 NPP`, `H = 900.75 NPP`.
- Viewport fixtures: `360 × 640`, `800 × 600`, and `1200 × 900` logical units, plus a viewport with non-zero global origin/insets.
- Element fixture: fractional rectangle values, for example `(x=17.125, y=29.375, width=111.625, height=43.875) NPP`.
- Camera fixtures: fit-only; fit plus zoom; fit plus zoom and pan; and equivalent staged/composite transform representations. All supported baseline camera cases use zero page-view rotation.

The exact fixtures may be expanded in implementation, but the test suite must retain deterministic cases that cover portrait, landscape, non-A4 dimensions, fractional coordinates, and differing viewport aspect ratios.

#### B. Proposed operation-specific numerical acceptance

Do not introduce one global epsilon. For the deterministic binary64 test ranges above, use the following initial acceptance proposals and revisit them only if measured implementation behavior and a documented numerical analysis justify a change:

| Operation | Proposed comparison |
|---|---|
| Page/rectangle value preservation through view-only operations | Exact value equality; no arithmetic write-back is permitted |
| Fit scale and fit translation against independently calculated expected values | Absolute error ≤ `1e-12` in the corresponding logical-scale/translation units, with relative error ≤ `1e-12` |
| Page-space forward/inverse round trip | `absError ≤ 1e-9 NPP + 1e-12 × abs(expectedNPP)` per coordinate |
| Viewport-space inverse/forward round trip | `absError ≤ 1e-9 logical units + 1e-12 × abs(expectedViewport)` per coordinate |
| Focal-point preservation after zoom | ≤ `1e-8` logical units per coordinate for the defined deterministic camera range |
| Legacy 595 × 842 mapping arithmetic | Compare against independently calculated double-precision expected values using the page-space round-trip tolerance; do not round mapped results |

These are proposed test tolerances, not a universal geometry epsilon or snapping/hit-testing policy. They apply only to the specified deterministic numeric ranges and operation. Tests must include representative small and large scales and fractional values; if the supported range is later widened, tolerance suitability must be reassessed.

#### C. Required test cases

| ID | Test case | Setup/action | Required assertion |
|---|---|---|---|
| G02-T01 | Valid page dimensions | Construct portrait, landscape, and non-A4 pages with finite positive dimensions | Accepted unchanged; dimensions remain NPP values |
| G02-T02 | Invalid page dimensions | Try zero, negative, NaN, +∞, and −∞ width/height | Rejected explicitly; no invalid page geometry is emitted |
| G02-T03 | Rectangle numeric validity | Try finite fractional rectangle; then NaN/∞ in each field; try negative extents | Valid finite values preserved; non-finite values rejected; negative extents rejected at the geometry primitive boundary |
| G02-T04 | Zero rectangle extents | Test zero width and/or height | Primitive behavior matches §20.17.A (non-negative extents allowed); element-specific positive-extent constraints are applied by the relevant element rule, not silently by the generic primitive |
| G02-T05 | Fit scale, wide viewport | Fit Page A into 800 × 600 | Scale equals `min(800/W, 600/H)`; resulting page is centered; no non-uniform scaling |
| G02-T06 | Fit scale, tall viewport | Fit Page B into 360 × 640 | Same formula and centering invariant; landscape page remains landscape |
| G02-T07 | Fit across page profiles | Fit Pages A, B, and C into each deterministic viewport | Each fit derives from that page's own dimensions; no fixed 595 × 842 assumption |
| G02-T08 | UI maximum scale | Apply a finite positive UI maximum below the unconstrained fit scale, then above it | Scale is capped only when the maximum is lower; width/height use the same scale |
| G02-T09 | Invalid viewport | Try zero, negative, NaN, and infinite viewport dimensions | No zero/negative/non-finite scale or transform is produced; explicit invalid-layout behavior is returned |
| G02-T10 | Fit centering | Use viewports with different aspect ratios | Centering offsets match the unused horizontal/vertical space divided by two |
| G02-T11 | Forward/inverse round trip | Map fractional page points through fit-only and invert | Each point returns within the page-space tolerance |
| G02-T12 | Composite transform round trip | Apply fit, zoom, centering, and pan; map then invert points near all page corners and interior fractional points | Full effective transform and its inverse round-trip within the defined tolerances |
| G02-T13 | Inverse/forward viewport round trip | Start with viewport-local points inside and outside the visible page rectangle | Mathematical round trip succeeds for valid invertible transform; visibility/clipping does not alter coordinate conversion |
| G02-T14 | Focal-point zoom | Record page point under focal point, change zoom, recompute translation | The same page point remains under the focal point within the focal tolerance, absent an explicitly activated camera bound |
| G02-T15 | Pan invariance | Pan by fractional viewport deltas | Rendered mapping shifts by those deltas; canonical page and element values remain exactly unchanged |
| G02-T16 | Viewport resize | Change viewport dimensions after fit and after zoom | Fit is recomputed according to the documented resize policy; canonical geometry remains exactly unchanged; inverse mapping uses the new effective transform |
| G02-T17 | Viewport orientation change | Change available viewport from tall to wide and back | Refit occurs; page dimensions and page axes do not rotate or change |
| G02-T18 | Page switch with different dimensions | Switch between Page A, Page B, and Page C while zoom mode is active | Each selected page receives a valid fit/camera state derived from its dimensions; no stale transform is reused |
| G02-T19 | Fit cache invalidation | Keep viewport fixed and change page dimensions; then keep page fixed and change viewport dimensions | Cached fit is invalidated or keyed by every relevant input; resulting transform matches fresh calculation |
| G02-T20 | Coordinate-frame conversion | Give viewport a non-zero global origin/inset and a global pointer coordinate | Convert pointer to viewport-local exactly once before inverse mapping; resulting page point matches the expected one |
| G02-T21 | Insets and safe areas | Change safe-area/toolbars/padding allocation while keeping page geometry fixed | Available viewport origin/size changes; no inset is double-applied and no page-space value changes |
| G02-T22 | Non-invertible transform rejection | Try zero/negative scale, non-finite coefficients, singular matrix, and numerically unusable inverse | Transform is rejected explicitly; no fallback silently approximates it |
| G02-T23 | No distortion | Exercise fit, zoom, and pan across portrait/landscape pages | X and Y use the same positive scale; no skew, reflection, perspective, or non-uniform scaling is introduced |
| G02-T24 | Raster boundary separation | Convert a fractional viewport result to raster output at multiple DPR values | Integer rounding occurs only at raster boundary; canonical NPP values and viewport logical values remain unchanged |
| G02-T25 | Legacy known-profile mapping | Map only the evidenced 595 × 842 legacy plane to the exact A4 NPP target using the approved uniform contain-fit mapping | Scale/offset and fractional mapped rectangles match independent calculations; no rounding or anisotropic scale |
| G02-T26 | Legacy unknown-profile exclusion | Supply unknown source dimensions/profile to the E1 mapping operation | E1 does not guess, reinterpret, or apply the known 595 × 842 mapping; caller receives an explicit unsupported/invalid-profile outcome |
| G02-T27 | Page-boundary and clipping separation | Place a finite rectangle partly or wholly outside page bounds | Geometry mapping preserves its values; rendering may clip; generic E1 geometry does not silently clamp and does not decide whole-document acceptance |

#### D. Test-suite organization and ownership

- **Pure geometry tests:** G02-T01–T04, T11–T12, T22–T23, and T25–T26. These should exercise framework-independent geometry and transform operations without Flutter widgets or PDF libraries.
- **Viewport/camera adapter tests:** G02-T05–T10, T13–T21, and T24. These verify the presentation adapter's use of the E1 contract, including coordinate-frame conversion and view-only invariance. They must not turn Flutter types into canonical geometry types.
- **Boundary separation tests:** G02-T27 and the explicit legacy profile exclusion in T26. These verify that E1 geometry does not absorb S1 acceptance or Application migration classification.
- A test may be split into unit/widget-level cases as appropriate, but its acceptance assertion must remain traceable to the ID above. Do not count a test as evidence merely because a similarly named test exists; inspect its actual assertions and run result.

#### E. G02 evidence recording and closure gate

For each test ID, the eventual evidence record must state: implementation/test file and test name; whether the test is authored; exact command and environment used; executed result; and any failure or exclusion. Keep authored-test evidence separate from executed-test evidence. A passing pure geometry suite does not prove viewport adapter behavior, and neither proves device rendering or PDF/print output.

G02 may be closed from E1's perspective only when:
1. every applicable test above is implemented and executed, or an explicit reasoned exclusion is recorded for a genuinely non-applicable case;
2. failures are resolved rather than waived by weakening tolerances without analysis;
3. the implementation's actual behavior matches §§20.17–20.20;
4. pure geometry and viewport/camera adapter evidence are both present;
5. no migration, S1 acceptance, Persistence, S5/PDF, or specialist-engine work is misrepresented as E1 evidence.

**Current status:** test cases and proposed tolerances are specified at design level only. No test code has been authored or executed in this review. G02 remains open. No production code, test files, CI, device build, PDF output, or other component was changed or run.

### 20.22 G02 critical review of the 27 geometry test cases

**Review date:** 2026-12-29. **Scope:** critical review of §20.21 against the E1-owned contract in §§20.17–20.20. **Type:** design review only. No code or test files were changed, and no tests were authored or executed.

#### A. Overall assessment

The 27 cases cover the principal geometry and viewport behaviors and have a sound separation between pure geometry, viewport/camera adaptation, and external ownership boundaries. They are not yet a fully deterministic executable acceptance suite: several camera lifecycle policies are underspecified, and a few assertions reach beyond the defined E1 contract.

The following corrections are controlling clarifications for §20.21.

#### B. Required clarifications and corrections

1. **T08 — maximum fit scale:** retain the rule `sBase = min(sFit, sUiMax)` only when `sUiMax` is finite and strictly positive. Centering must be recomputed from the capped scale, not retained from the uncapped fit. Invalid maximum-scale input must be rejected or treated as absent through an explicit API rule; it must never create a non-finite or non-positive transform.

2. **T14 — focal zoom and camera bounds:** G02 does not define camera bounds or automatic pan clamping. Remove the undefined “unless a camera bound intervenes” exception from this baseline test. T14 must assert focal-point preservation for every valid zoom operation in the supported range. If bounded panning is later required, it needs a separate explicit policy and test contract; it must not silently weaken T14.

3. **T16 — viewport resize policy:** adopt a deterministic baseline: a viewport size/origin change invalidates the active camera and recomputes fit for the current page, resetting interactive zoom to 1 and pan to zero. This avoids carrying stale camera offsets into a differently sized viewport. Canonical page and element geometry remains exactly unchanged. Preserving zoom across resize may be introduced later as a separately specified interaction policy, not assumed by G02.

4. **T17 — viewport orientation:** this is a viewport resize case, not page rotation. Apply the T16 reset-to-fit policy; page axes and dimensions remain unchanged.

5. **T18 — page switching:** adopt reset-to-fit for the newly selected page, with interactive zoom 1 and pan zero. Do not preserve a previous page's camera state in the G02 baseline. Every page's fit is derived from its own dimensions and the current available viewport. Per-page camera restoration, if later desired, is a separate feature with explicit cache identity and invalidation rules.

6. **T19 — fit cache:** the result must be equivalent to a fresh calculation. Any cache key must include at least page identity, page width and height, available viewport width and height, and any active fit maximum. A change to any of these invalidates the prior fit. Camera reset rules from T16/T18 apply independently of cache implementation.

7. **T20–T21 — coordinate frames and insets:** make the coordinate-frame contract explicit: global pointer coordinates are converted to viewport-local coordinates exactly once, using the actual viewport origin after insets/layout allocation. T21 must verify that insets are incorporated either in the viewport origin/extent or in the caller's conversion, never both. These cases must not assume that a safe-area inset is itself part of page geometry.

8. **T22 — numerical invertibility:** do not prescribe an arbitrary determinant epsilon. The implementation must reject non-finite coefficients and non-positive/zero scale, and must establish that the inverse is numerically usable across the declared supported scale range. Tests should include the supported lower and upper scale limits and values immediately outside them. The implementation must document its supported range and demonstrate finite forward/inverse results with the specified round-trip tolerances. If no supported range has been declared, T22 cannot be considered fully specified.

9. **T24 — raster boundary:** narrow the E1 assertion. E1 must prove that conversion to raster coordinates does not mutate canonical NPP geometry or viewport-logical coordinates. Do not assert a particular integer rounding rule or test PDF/raster output behavior here; the rasterization/output owner must define and test its own rounding and pixel-allocation policy. DPR remains outside the canonical page-to-viewport transform.

10. **T25 — legacy mapping:** independently calculate and assert the mapping scale, horizontal/vertical offsets, target page dimensions, and mapped fractional rectangle. For the known 595 × 842 profile, verify the uniform contain-fit equations and confirm that no rounding or anisotropic scaling occurs. The known-profile applicability decision remains with Application; this test exercises only the E1 mapping operation once valid inputs are supplied.

11. **T27 — page boundaries:** preserve out-of-page geometry in the generic geometry mapping operation. Clipping is a rendering concern; whole-document acceptance is S1's concern. Include a rectangle crossing each of the four page edges and one fully outside the page, without requiring E1 to clamp or reject it.

#### C. Additional coverage required

Add the following cases to §20.21:

| ID | Test case | Setup/action | Required assertion |
|---|---|---|---|
| G02-T28 | Transform composition order | Construct fit, zoom, and pan stages with non-identity values; compare staged forward mapping with the documented effective mapping and compare the inverse in reverse composition order | Staged and effective mappings agree within the defined tolerance; inverse uses the exact reverse composition and does not apply viewport translation twice |
| G02-T29 | Derived-value overflow and underflow | Use finite page/viewport/point inputs near the declared supported numeric limits, including combinations that could overflow during multiplication, division, or translation | Every derived scale, extent, translation, mapped point, and inverse result is checked for finiteness and usability; invalid derived results are rejected explicitly rather than emitted as valid geometry |

T28 closes a gap between the requirement that staged transforms form one mathematical mapping and the existing round-trip tests. T29 closes the gap between validating finite inputs and validating the computed outputs: finite inputs alone do not guarantee finite intermediate or final values.

#### D. Review of overlap and ownership

- T05–T10 are complementary: they cover fit selection, per-page dimensions, maximum scale, invalid viewport, and centering. T05/T10 may share fixtures but must retain distinct assertions.
- T11–T13 are not duplicates: they cover page-point round trips, complete composite transforms, and viewport-point round trips/visibility separation.
- T15–T18 cover distinct state transitions: pan, resize, viewport orientation change, and page switching. T17 should reuse the T16 reset policy rather than invent a second policy.
- T19 is a cache correctness test, not a substitute for T16/T18 lifecycle tests.
- T20 and T21 overlap in their concern for offsets but test different failure modes: global-to-local conversion exactly once, and inset allocation without double application.
- T22 and T29 are complementary: T22 covers inverse stability and supported scale limits; T29 covers finite derived arithmetic across operations.
- T24 must not claim PDF or raster-output correctness. It tests only non-mutation and separation at the E1 boundary.
- T25/T26 test the E1 mapping operation and its unsupported-profile boundary; Application remains responsible for deciding whether a legacy record qualifies for that mapping.
- T27 must not become a document acceptance or clipping-policy test.

#### E. Revised closure readiness

The matrix now contains 29 design-level cases, but implementation must first declare the supported camera scale range required by T22/T29. The resize and page-switch baseline policies are reset-to-fit; focal zoom has no implicit bounds exception; raster rounding policy is outside E1's acceptance scope.

The numerical tolerances in §20.21 remain provisional and range-limited. They must be validated against the declared supported scale range and actual implementation arithmetic; they must not be relaxed merely to make a test pass.

**Status:** this review improves the design-level test specification only. No test code has been authored or executed, no implementation behavior has been verified, and G02 remains open. No migration gateway, S1, Persistence, S5/PDF, or specialist-engine responsibility is transferred to E1.

### 20.23 Run 1967 source audit — existing zoom and page-camera behavior

**Review date:** 2026-12-29. **Baseline:** commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`. **Source:** `lib/features/editor/exam_editor_page.dart`. **Type:** read-only source inspection; no code or tests were changed or executed.

#### A. Findings from the actual implementation

1. **Focal-point zoom / G02-T14:** the zoom mode uses Flutter `InteractiveViewer` with `minScale: 1.0`, `maxScale: 4.0`, `constrained: false`, and `boundaryMargin: EdgeInsets.zero`. This confirms that interactive zoom and pan are implemented, but it does **not** prove unconditional focal-point preservation: the zero boundary margin constrains the permitted transformed child position, so boundary constraints can affect the final transform near viewport edges. The old implementation therefore does not satisfy the newly specified unbounded T14 contract by source evidence alone. Preserve this as an identified behavior difference; do not claim T14 passes without an explicit implementation decision and tests.

2. **Viewport resize / G02-T16:** the zoom-mode `LayoutBuilder` compares the current `Size(constraints.maxWidth, constraints.maxHeight)` with `_zoomViewportSize`. When the size changes, it recomputes fit scale and centering, then assigns the newly calculated fit transform to `_zoomController`. This resets the interactive zoom and pan to the fit state on a detected viewport-size change. The detection is size-based; a viewport-origin change with identical width and height is not independently detected by this condition. Therefore the former T16 wording “size/origin change” is broader than the observed 1967 implementation and must remain a target contract, not be represented as existing behavior.

3. **Page switching / G02-T18:** `_selectPage` assigns the saved `_zoomFitTransform` to `_zoomController` when zoom mode is active and a fit transform is available. It does not preserve a separate camera state per page; it resets to the shared fit transform. The code comment explicitly assumes every exam page has the same geometry. The transform is not recalculated from the newly selected page's dimensions in this branch. This matches the “no per-page camera memory” aspect of T18, but fails the new requirement that each page's fit be derived from its own dimensions when page sizes differ.

4. **Camera bounds and pan enablement:** `_syncZoomPanState` enables panning only when the current maximum scale exceeds 1.02. The `InteractiveViewer` has zero boundary margin and a maximum scale of 4.0. These are existing interaction constraints, not a proof that the G02 camera contract has declared and validated a complete supported numerical scale range.

#### B. Impact on the G02 design specification

- T14 must explicitly record the difference between the old bounded `InteractiveViewer` behavior and the proposed focal-preservation contract. The old behavior must not be described as already compliant.
- T16's reset-to-fit policy is substantially present for viewport **size** changes, but origin-only changes are not demonstrated by the current size comparison.
- T18's reset-to-shared-fit behavior is present, but it relies on the obsolete same-page-geometry assumption and therefore does not establish correct per-page fit for heterogeneous page dimensions.
- These findings do not require E1 to preserve every legacy implementation detail. They identify what can be reused and what must be generalized or deliberately replaced to meet the approved NPP geometry contract.

#### C. Evidence boundary and status

This was source inspection only. No runtime gesture experiment, widget test, device test, or numerical transform test was performed. The Flutter framework's internal gesture/transform behavior was not independently tested here. Accordingly, no T14/T16/T18 test is marked passed.

**Status:** existing 1967 functionality is confirmed in source, with the limitations above. G02 remains open. No production code, test code, CI, device build, PDF output, or other component was changed or run.



### 20.24 Existing zoom-mode UI and reuse boundary — Run 1967

**Baseline:** Run 1967 commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`. **Source:** `lib/features/editor/exam_editor_page.dart`. **Review type:** read-only source inspection; no production code or tests changed or executed.

#### A. Existing user-facing zoom flow

- The normal editor toolbar already contains a zoom entry control: `_tool(Icons.zoom_in, null, _enterZoomMode)`. It is an existing UI affordance, not a missing E1 feature.
- `_enterZoomMode()` switches to immersive system UI, resets the current transformation state, and initializes zoom-mode centering.
- Zoom mode renders the existing paper canvas inside `InteractiveViewer`; it does not introduce a separate page/document model.
- The existing viewer declares `minScale: 1.0`, `maxScale: 4.0`, `constrained: false`, and `boundaryMargin: EdgeInsets.zero`. Pan is enabled by the existing `_syncZoomPanState()` when the current scale exceeds its threshold.
- The zoom-mode layout already provides an exit control wired to `_exitZoomMode()`.

#### B. E1 reuse decision

Do not register any of the following as new feature gaps: adding a zoom button, introducing a zoom mode, adding basic pinch/scale interaction, adding basic pan interaction, or adding an exit control. These are present in Run 1967 and should be retained/reused where compatible with the canonical geometry contract.

The remaining G02 work is a geometry and lifecycle correctness task, not a UI replacement: derive fit from the active page's own NPP dimensions; make viewport-to-page and inverse transforms explicit; define and test focal-point behavior under the supported camera constraints; detect the relevant viewport changes; and ensure page switching computes the new page's fit instead of reusing a fit transform based on the old same-size-page assumption.

#### C. Evidence boundary

This finding establishes source-level existence and wiring of the zoom controls and viewer. It does not establish runtime usability, gesture correctness, accessibility, device behavior, or passing G02 tests. The current `InteractiveViewer` configuration and camera lifecycle remain subject to the G02 acceptance matrix. No new zoom UI is required by this review, and no code or tests were modified or run.


### 20.25 Run 1967 zoom transform calculation — reuse and geometry gaps

**Baseline:** commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`; source `lib/features/editor/exam_editor_page.dart`. **Review type:** read-only source inspection. No code or tests were changed or executed.

#### A. Existing fit calculation and transform

- The zoom-mode layout uses a fixed legacy page plane of 595 × 842, reserves 12 logical units on each side of the viewport, and computes `fitScale = min(1.0, availableWidth / 595, availableHeight / 842)`.
- It centers the scaled page using `centerX = (viewportWidth - 595 × fitScale) / 2` and the corresponding Y expression, then installs a translation matrix in the `TransformationController`. The child canvas itself is built at 595 × fitScale by 842 × fitScale; the initial matrix is translation-only because the fit scale is already applied to the child dimensions.
- `InteractiveViewer` then applies interactive scale over that fitted child, with relative `minScale = 1.0` and `maxScale = 4.0`. Thus the source establishes an interaction multiplier range of 1×–4× relative to the fitted canvas, not a fixed NPP-to-logical-pixel conversion. Any future contract must state clearly whether its supported camera range is relative to fit or an absolute page-to-viewport scale.
- The source uses Flutter's `InteractiveViewer` gesture/transform implementation. The application code does not manually calculate focal-point zoom or expose a separately authored inverse pointer transform. Source inspection therefore confirms the framework widget is responsible for gesture transformation, but does not by itself prove the exact focal-point result under all boundary conditions.

#### B. What can be reused

- Reuse the fit-and-center concept: calculate a uniform fit from the active page's dimensions and the actual viewport, then center it.
- Reuse the existing zoom-mode entry/exit flow, transformation controller, pinch scaling, and pan interaction where compatible with the explicit E1 camera contract.
- Keep the distinction between fit scale and interactive zoom multiplier. Do not bake device pixel ratio into page geometry or the canonical page-to-viewport transform.

#### C. What must be generalized or specified

- Replace the hard-coded 595 × 842 inputs with the active page's canonical NPP width and height. Preserve uniform scaling and centering; do not assume every page has identical dimensions.
- The current `fitScale` is capped at 1.0. That cap is a legacy UI choice, not a unit conversion. Decide explicitly whether the new E1 fit policy retains a maximum-fit cap or permits enlargement when the viewport is larger than the page; do not silently conflate the cap with the camera's supported interaction range.
- The current centering translation is based on the LayoutBuilder's width and height, while SafeArea and surrounding layout determine the viewport region. A viewport-origin-only change with unchanged constraints size is not independently detected by the current `_zoomViewportSize != viewportSize` condition.
- `boundaryMargin: EdgeInsets.zero` constrains the transformed child at viewport boundaries. It is not equivalent to unconstrained focal-point preservation. The G02 contract must choose and test its intended boundary behavior rather than claiming the old configuration already satisfies it.
- Page selection reuses the cached fit translation and assumes same-size pages. The new implementation must derive fit and centering from the newly selected page's dimensions and current viewport.

#### D. Numeric range and evidence boundary

The source declares `InteractiveViewer` relative interaction limits of 1.0 and 4.0, but this alone is not a complete G02 numerical contract: it does not specify the supported range of canonical NPP page dimensions, viewport dimensions, derived fit scales, translations, or inverse-transform conditioning. T22/T29 therefore still require an E1-owned supported numeric domain and explicit finite/usability checks. Do not adopt 1×–4× as the entire numeric validity range without separating interaction multiplier from page fit.

This is source-level evidence only. No Flutter runtime gesture behavior, inverse mapping, device layout, or test result was independently verified. G02 remains open. No production code, tests, CI, APK, or PDF behavior was changed or run.


### 20.26 G02 fit-scale policy decision — remove the legacy 1.0 cap

**Decision:** The new E1/NPP baseline fit calculation SHALL NOT impose the Run 1967 upper cap of `fitScale ≤ 1.0`. It SHALL calculate the largest positive uniform scale that fits the active page inside the usable viewport:

```text
sFit = min(Vw / Wnpp, Vh / Hnpp)
```

The page SHALL then be centered in that viewport. This decision replaces the legacy formula's `min(1.0, ...)` term for the new geometry contract.

#### A. Rationale

- NPP is a canonical page-geometry unit, while Flutter logical pixels are viewport units. The contract defines no fixed 1:1 equivalence between them.
- Therefore, `1.0` is not a physically or dimensionally meaningful upper bound for the fit scale. Keeping it would prevent the page from using available viewport space on a sufficiently large viewport for a legacy UI preference, not for a geometry invariant.
- Fit-to-viewport should mean the largest uniform scale that fits the page, whether that scale is below, equal to, or above 1.0.
- Uniform scaling preserves the page aspect ratio. The fit operation must not distort canonical page geometry or mutate stored NPP coordinates.

#### B. Keep fit scale separate from interactive zoom

- `sFit` is derived from the active page's NPP dimensions and the usable viewport dimensions.
- The user's interactive zoom is a separate multiplier `z`, initially 1.0 after fit/reset.
- The effective page-to-viewport scale is `sEffective = sFit × z` for the zero-rotation baseline.
- The existing Run 1967 relative interaction range of 1×–4× is evidence of current UI behavior, not automatically the final G02 numeric domain. Retaining or changing that multiplier range is a separate camera-policy decision and must be reconciled with T22/T29.
- Any future maximum fit or accessibility/UI cap must be stated as an explicit presentation policy, not as an NPP-to-logical-pixel unit conversion or a canonical geometry rule.

#### C. Required test-specification consequences

- T05/T06/T07 must include valid viewports for which `sFit < 1`, `sFit = 1`, and `sFit > 1`; the expected result is the direct fit formula in all three cases.
- T08 must not apply a hidden `min(1.0, sFit)` cap. If a separately approved UI maximum is later introduced, test it as a distinct policy after the base fit calculation and verify recentering.
- T19 cache inputs and expected values must use the uncapped fit result.
- T22/T29 still require an explicitly supported numeric domain and finite/usable derived-value checks. Removing the 1.0 cap does not mean accepting arbitrarily large or tiny values; invalid or numerically unusable inputs/results must be rejected under the declared domain rather than silently clamped to 1.0.
- The fit calculation remains based on the usable viewport after layout insets; it must not include device pixel ratio.

#### D. Scope and evidence status

This is an E1 design decision for the new NPP fit contract. It does not claim that Run 1967 behaved this way: 1967 explicitly caps fit scale at 1.0, and that remains a legacy behavior to be intentionally replaced when implementing the new contract. Existing zoom entry/exit and interactive controls remain reusable subject to the rest of G02.

No production code or test code was changed or executed. No runtime or device behavior was verified. G02 remains open; this decision resolves only the fit-scale cap policy and does not close T22/T29 or the full G02 gate.


### 20.27 G02 supported numeric domain — fit, camera zoom, and transform validity

**Decision status:** E1 design-level numeric contract for the NPP page-to-viewport baseline. This section is controlling for T08, T22, and T29 where earlier wording conflicts with it. It does not claim runtime or test verification.

#### A. Canonical page and viewport inputs

1. Page width and height SHALL each be finite, strictly positive binary64 values in NPP.
2. Usable viewport width and height SHALL each be finite, strictly positive binary64 values in viewport logical units, after layout/insets have been accounted for exactly once.
3. This baseline imposes no arbitrary fixed upper or lower physical page-size limit and no fixed viewport-size limit. A page or viewport is supported only when the required fit and transform calculations produce finite, positive, numerically usable results under the rules below.
4. Zero, negative, NaN, and infinite page or viewport dimensions are invalid. Do not silently substitute defaults, clamp dimensions, or mutate canonical page geometry.

#### B. Fit scale and effective scale

The uncapped fit scale is:

```text
sFit = min(viewportWidth / pageWidthNpp,
           viewportHeight / pageHeightNpp)
```

- `sFit` SHALL be finite and strictly positive. There is no `sFit ≤ 1.0` restriction and no implicit fit-scale cap in the G02 baseline.
- The interactive zoom multiplier `z` SHALL be in the closed interval `[1.0, 4.0]` for this baseline. This adopts the existing Run 1967 `InteractiveViewer` relative interaction range as the initial product interaction policy, while keeping it distinct from fit scale. Values below 1.0 or above 4.0 are unsupported and must not be accepted as valid camera state.
- The effective uniform scale is `sEffective = sFit × z`. It SHALL be finite and strictly positive. Its reciprocal SHALL also be finite, because inverse mapping divides by the effective scale.
- The interval `[1.0, 4.0]` constrains only the interactive multiplier, not the absolute `sEffective`. For example, `sFit` may be greater than 1.0 or less than 1.0 while `z` remains within its supported interval.
- No extra UI maximum-fit cap is part of the G02 baseline. T08 is therefore an uncapped-fit test; a future presentation-specific maximum would require a separately approved policy and must not silently change this contract.

#### C. Translation, pan, and inverse validity

- Centering translations and pan translations SHALL be finite binary64 values. Every composed transform coefficient and every mapped point used by the operation SHALL be checked for finiteness before being exposed as valid output.
- The baseline transform is uniform scale plus translation, with no rotation, skew, reflection, non-uniform scale, or perspective.
- The inverse SHALL be formed only when the effective scale is finite, positive, and has a finite reciprocal; inverse coefficients and inverse-mapped points must also remain finite.
- Do not introduce an arbitrary determinant epsilon. For the uniform-scale baseline, validate the actual scale/reciprocal and all derived coefficients/results instead of using a generic determinant threshold.
- Pan has no implicit page-bound clamp in this baseline. A pan update is valid only if its translation and resulting forward/inverse calculations remain finite and usable. A separate bounded-pan policy is outside this G02 baseline.
- Underflow to zero, overflow to infinity, NaN, or a non-finite intermediate/final result makes the operation invalid. Reject explicitly; do not silently saturate, round, or substitute a nearby value.

#### D. Required amendments to the acceptance matrix

- **T05–T07:** include valid fixtures yielding `sFit < 1`, `sFit = 1`, and `sFit > 1`; all must match the uncapped formula.
- **T08:** verify that the baseline does not apply an additional UI fit cap. The earlier optional `sUiMax` behavior is not part of the G02 baseline and must not be treated as required implementation.
- **T09:** retain rejection of zero, negative, NaN, and infinite viewport dimensions; apply the same validity rule to page dimensions.
- **T14:** test focal-point preservation for supported `z` values in `[1.0, 4.0]`, without an implicit boundary exception.
- **T22:** test zoom multiplier at 1.0 and 4.0 as accepted boundaries; test finite values immediately below 1.0 and above 4.0 as rejected camera states. Also test effective scale and reciprocal validity, non-finite coefficients, and singular/invalid transforms. Do not use an arbitrary determinant epsilon.
- **T29:** cover finite inputs whose division, multiplication, centering, pan composition, forward mapping, or inverse mapping underflows/overflows or becomes non-finite. Include valid near-boundary cases and invalid cases immediately outside the declared zoom interval or representable/usable derived-result domain.
- Existing operation-specific round-trip tolerances in §20.21 remain provisional and range-limited. They must be demonstrated across the supported domain; this section does not authorize loosening them.

#### E. Scope and status

This domain is deliberately expressed through semantic limits and derived-operation validity rather than arbitrary maximum page dimensions or viewport sizes. The only fixed camera interaction interval adopted here is the existing relative zoom multiplier `z ∈ [1.0, 4.0]`. The fit scale remains viewport-derived and uncapped.

No production code or test code was changed or executed. No Flutter runtime, device, or gesture behavior was verified. G02 remains open until the implementation and executable tests demonstrate this contract, including numeric boundary and round-trip evidence.


### 20.28 G02 transform equations — explicit fit, focal zoom, pan, and inverse composition

**Review basis:** §§20.17–20.22 and 20.26–20.27, including the uncapped fit decision and supported interactive multiplier interval. **Type:** E1 mathematical contract clarification; no implementation or runtime evidence is claimed.

#### A. Coordinate and state definitions

All camera calculations in this section use viewport-local logical coordinates after layout/insets have been accounted for exactly once.

- Page point: `p = (x, y)`, in NPP.
- Page dimensions: `W, H`, finite and strictly positive NPP.
- Usable viewport dimensions: `Vw, Vh`, finite and strictly positive logical units.
- Fit scale: `sFit = min(Vw/W, Vh/H)`, finite and strictly positive.
- Fit centering translation: `tFit = ((Vw - sFit·W)/2, (Vh - sFit·H)/2)`.
- Interactive zoom state: `z ∈ [1, 4]`, measured relative to fit; initial value after fit/reset is 1.
- Effective scale: `s = sFit·z`.
- Effective translation: `t = (tx, ty)`, in viewport-local logical units.
- Viewport-local pan displacement: `q`, in logical units. Pan is an additive viewport-space translation, not an NPP displacement.

The fit-only state is `z=1`, `t=tFit`, so `v=sFit·p+tFit`.

#### B. Effective forward and inverse mappings

At every stable camera state, the one authoritative effective mapping is:

```text
v = s * p + t
vx = s * x + tx
vy = s * y + ty
```

The inverse is:

```text
p = (v - t) / s
x = (vx - tx) / s
y = (vy - ty) / s
```

The inverse must use the same effective `s` and `t` as the forward mapping. It must not invert only a camera-stage transform while omitting fit scale or fit translation. The implementation may store stages separately, but their composition must be equivalent to these equations.

#### C. Zoom about a viewport focal point

Let the current valid effective state be `v = sOld·p + tOld`. For a requested new relative-to-fit zoom state `zNew` in `[1, 4]`:

```text
sNew = sFit * zNew
k = sNew / sOld
tNew = f + k * (tOld - f)
```

where `f` is the focal point in viewport-local logical coordinates. This is equivalent to preserving the page point currently under `f`:

```text
pF = (f - tOld) / sOld
sNew * pF + tNew = f
```

The update uses the actual accepted `zNew`, not the requested value if it is outside the supported interval. A request outside `[1, 4]` must be rejected or explicitly constrained by the interaction adapter before this E1 operation is called; it must not be stored as a valid camera state. At the accepted endpoints, the focal invariant still applies to the actual transition. If the accepted zoom state does not change, the zoom operation is a no-op.

#### D. Pan and ordered composition

After a valid zoom update, a viewport-space pan displacement `q` updates translation as:

```text
tAfterPan = tAfterZoom + q
```

Thus the final effective mapping is:

```text
v = (sFit * z) * p
    + f + (sNew / sOld) * (tOld - f) + q
```

For a fit-originated zoom operation, `sOld=sFit` and `tOld=tFit`; the formula reduces to:

```text
tAfterZoom = f + z * (tFit - f)
tFinal = tAfterZoom + q
```

The order is therefore: page-to-viewport fit, focal-point zoom about a viewport-local focal point, then viewport-space pan. A renderer may represent the stages differently, but must produce the same effective mapping. Do not add viewport origin/insets again after coordinates have already been converted to viewport-local space.

#### E. Numerical validity and failure behavior

At each update, validate the inputs and every derived quantity required by the operation: `sFit`, `sOld`, `sNew`, `k`, reciprocal scales, fit translation, focal point, pan displacement, updated translation, composed coefficients, and forward/inverse mapped points. All must be finite; scales and reciprocals must be strictly positive. Any underflow to zero, overflow, NaN, or numerically unusable result rejects the operation without partially updating camera state.

Compute candidate state first and publish it atomically only after all checks pass. A failed zoom or pan must leave the previous valid camera state unchanged. This is an E1 camera-state integrity rule; it does not prescribe a persistence transaction.

The operation-specific tolerances in §20.21 remain the acceptance criteria for the defined test ranges. A finite result is not automatically accurate enough: round-trip and focal-preservation tests must also pass. No arbitrary determinant epsilon is introduced for this uniform-scale transform.

#### F. Acceptance-matrix consequences and consistency findings

- **T12/T13/T28:** use the exact forward and inverse equations above and verify staged composition against the effective mapping.
- **T14:** compute the page point under the focal point using the old effective transform, then prove it maps back to the same focal point under the new effective transform.
- **T15:** pan adds a viewport-local displacement to the effective translation; it does not alter NPP page or element geometry.
- **T20/T21:** global-to-viewport-local conversion and inset allocation occur once, before applying these equations.
- **T22/T29:** test finite and usable derived values, including `k`, `sNew`, reciprocal scale, and translation underflow/overflow. Candidate-state rejection must leave the previous valid camera state intact.
- **T08:** §20.27 supersedes the earlier optional fit-maximum wording in §§20.21–20.22. The G02 baseline fit is uncapped; no `sUiMax` is applied.
- **T14 and T22:** §20.27 supersedes the older vague camera-range wording. The relative zoom state is `z ∈ [1,4]`; no implicit page-bound pan clamp exists in this baseline.

**Consistency result:** The equations are algebraically consistent for the zero-rotation, uniform-scale-plus-translation baseline. The inverse exactly reverses the effective mapping; focal zoom preserves the point under the focal location; pan is a separate viewport-space translation; and fit, zoom, and pan compose without a fixed NPP-to-logical-pixel conversion.

**Status:** design-level equations only. No code was changed, no tests were authored or executed, and no Flutter runtime or device behavior was verified. G02 remains open pending implementation and executable evidence for T01–T29.


### 20.29 G02 equation review — state invariants and numerical acceptance boundary

**Scope:** critical review of §20.28 against §§20.21–20.22 and 20.27. Design review only.

#### A. State invariant made explicit

For a stable page and viewport, the camera state SHALL maintain:

```text
sOld = sFit * zOld
zOld ∈ [1, 4]
tOld = effective viewport-local translation
```

The zoom update in §20.28.C therefore uses:

```text
sNew = sFit * zNew
k = zNew / zOld
tNew = f + k * (tOld - f)
```

The two expressions for `k` are equivalent when the state invariant holds. The ratio `zNew/zOld` makes the relative-to-fit state explicit and avoids accidentally treating the absolute NPP-to-viewport scale as the user's zoom multiplier.

The focal-point assertion applies to the zoom update before a separate pan displacement is added. A non-zero subsequent pan intentionally moves the page point away from the focal coordinate by that pan displacement; it is not a failure of focal zoom.

#### B. Composition review

The forward mapping `v=s·p+t` and inverse `p=(v-t)/s` are exact algebraic inverses for finite non-zero `s`, subject to binary64 rounding. The focal update is derived by solving `sNew·pF+tNew=f` for `tNew`, and the pan update is an additive viewport-space translation. Thus the specified order and equations are mutually consistent.

The following are mandatory implementation invariants:
- fit, focal zoom, and pan produce one effective `(s,t)` pair;
- inverse mapping uses that exact effective pair;
- viewport/global origin conversion occurs once, outside the page-local mapping;
- page geometry is never rewritten by camera operations;
- candidate camera state is committed only after every derived value is valid.

#### C. Numerical acceptance boundary

The contract intentionally avoids arbitrary maximum page or viewport dimensions. Its numeric domain is operationally defined: accept an operation only if all required input and derived binary64 values are finite; page/viewport dimensions and effective scales are strictly positive; required scale reciprocals are finite; and the operation's forward/inverse and focal-preservation assertions meet the applicable §20.21 tolerances for the declared test range.

This is sufficient to reject zero-underflow, overflow, NaN, infinite reciprocal, and failed round trips without inventing a universal determinant epsilon. It does **not** claim that every finite positive binary64 input is supported. T29 must include values near the representable/derived-operation boundaries and demonstrate explicit rejection when any condition fails. If the implementation cannot meet the specified tolerance for a finite candidate, that candidate is outside the supported operational domain and must be rejected rather than accepted with a relaxed tolerance.

The §20.21 tolerances remain validated only for their declared deterministic test ranges. A wider numeric domain requires additional evidence before it can be called supported.

#### D. Review outcome

- No algebraic contradiction remains among fit, zoom, pan, and inverse equations in §20.28.
- The relative zoom state is unambiguously `z ∈ [1,4]`; the absolute effective scale remains `sFit·z`.
- Focal preservation is tested before a separate pan update.
- Numerical support is defined by finite/positive/reciprocal and operation-specific tolerance checks, not by a fabricated universal page-size cap.
- G02 is **not closed**. The equations are ready to guide implementation, but executable tests must still prove the supported numeric boundary, composition, focal preservation, and inverse tolerances.

No production code or tests were changed or executed in this review.


### 20.30 G02 executable-test specification review — T14, T22, T28, T29 and test ownership

**Review date:** 2026-12-29. **Basis:** §§20.21–20.22 and 20.26–20.29, plus inspection of the existing test layout on `development/e1`. This is a test-design and ownership decision only; no test source or production source was created or changed.

#### A. T14 — focal-point zoom acceptance

T14 SHALL be a deterministic transform-level test, not a gesture-recognition test.

For each test transition:
1. Start from a valid camera state `(sOld, tOld)` with `sOld=sFit·zOld` and `zOld ∈ [1,4]`.
2. Select a viewport-local focal point `f`; include the viewport center, an off-center interior point, and points near each viewport corner while remaining within finite supported coordinates.
3. Calculate `pF=(f-tOld)/sOld` using the complete old effective transform.
4. Apply a new valid `zNew ∈ [1,4]` and calculate `sNew=sFit·zNew`, `k=zNew/zOld`, `tNew=f+k(tOld-f)`.
5. Assert `sNew·pF+tNew=f` within the §20.21 focal tolerance (≤1e-8 logical units per coordinate for the declared deterministic range).
6. Cover zoom-in, zoom-out, same-level no-op, transitions involving both endpoints 1 and 4, and transitions between non-endpoint values.
7. Test pan separately after zoom: assert the resulting viewport point shifts by exactly the supplied pan displacement within the applicable numeric tolerance. Do not assert focal preservation after a deliberately non-zero pan.

T14 does not test Flutter gesture event delivery, pinch recognition, touch slop, or device behavior. Those belong to later Presentation integration/widget/device verification and cannot replace the mathematical test.

#### B. T22 — exact zoom interval boundary acceptance

The accepted interactive multiplier interval is closed: `1.0 ≤ z ≤ 4.0`.

The executable cases SHALL include:
- exact `z=1.0` accepted;
- exact `z=4.0` accepted;
- nearest representable finite value below 1.0 rejected;
- nearest representable finite value above 4.0 rejected;
- NaN and positive/negative infinity rejected;
- zero and negative values rejected;
- valid transitions between endpoints preserve the focal invariant;
- invalid requests do not mutate the last valid camera state.

Where the Dart SDK provides a reliable adjacent-representable-value operation, use it to construct the immediately adjacent values. Otherwise use explicitly documented representable literals and assert that they are strictly on the intended side of the boundary; do not call an arbitrary decimal epsilon “immediately adjacent”.

T22 also verifies `sFit`, `sEffective`, and required reciprocals are finite and positive for each accepted fixture. The zoom interval alone does not guarantee that the absolute effective scale is numerically usable.

#### C. T28 — composition order and inverse acceptance

T28 SHALL compare the following three independently calculated forms for the same deterministic inputs:

1. **Staged forward:** page point → fit scale/centering → focal zoom → pan.
2. **Effective forward:** one application of `v=s·p+t` using the final effective state.
3. **Inverse:** start with the viewport point produced by either forward path and apply `p=(v-t)/s` using the final effective state.

Assertions:
- staged and effective forward results agree within the applicable viewport tolerance;
- inverse recovers the original fractional page point within the §20.21 page-space round-trip tolerance;
- no stage applies viewport origin or inset translation twice;
- fit, zoom, and pan composition is not reordered (in particular, pan is a viewport-space translation added after the focal zoom update);
- include non-identity fit, `zOld ≠ zNew`, off-center focal point, non-zero pan, and fractional page coordinates.

The test must calculate expected values independently enough to avoid calling the same production composition helper on both sides and merely comparing a function with itself.

#### D. T29 — numeric-domain characterization and acceptance gate

A material limitation remains: §§20.21 and 20.27 do not yet state evidence-backed finite lower/upper bounds for page dimensions, viewport dimensions, or page-point coordinates. “Finite and positive” alone is not a sufficient accuracy guarantee, while a round-trip tolerance is a test assertion, not something a runtime can generally inspect against an unknown true point.

Therefore T29 is split into two explicit obligations:

**T29-A — deterministic invalid-derived-result tests**
- Construct finite inputs whose intermediate division, multiplication, centering, zoom ratio, translation, pan, forward mapping, or inverse mapping produces zero by underflow, infinity by overflow, NaN, or a non-finite reciprocal.
- Assert the candidate operation is rejected and the previous camera state remains unchanged.
- Cover invalid derived values in fit, zoom, pan, forward, and inverse paths separately so the failing operation is identifiable.

**T29-B — supported-range characterization**
- Characterize small, nominal, and large finite page dimensions, viewport dimensions, translations, and fractional page coordinates.
- Measure fit error, focal preservation, and forward/inverse round-trip error against independent expected values.
- Record the largest contiguous operational ranges for which the §20.21 tolerances are demonstrably met, including the tested boundary and the first failing value outside it.
- Do not claim every finite positive binary64 input is supported.
- Do not invent a magic epsilon or silently loosen tolerances to make a case pass.

**Closure blocker:** T29-B cannot become a final pass/fail test until the evidence-backed operational numeric ranges are documented and accepted in the E1 contract. If this characterization shows that explicit input-domain bounds are necessary, amend §20.27 with those measured bounds before closing G02. A runtime rejection rule must be based on concrete detectable invalidity/guard conditions, not on pretending the runtime can compare an unknown true answer with a test tolerance.

#### E. Test-file ownership and proposed placement

Inspection confirms the existing suite has:
- `test/models/exam_document_test.dart` for model serialization/restoration;
- `test/exam_document_test.dart` for document/PDF-related behavior;
- `test/widget_test.dart` for broad Flutter widget/editor behavior.

These existing files are not the right home for the core G02 transform contract. The recommended separation is:

| Test responsibility | Proposed focused test file | Owner |
|---|---|---|
| Page/rectangle validity, fit math, forward/inverse, legacy page mapping, numeric primitives | `test/engines/page_canvas/page_geometry_test.dart` | E1 pure geometry |
| Fit/zoom/pan camera composition, focal zoom, page/viewport changes, pointer-frame conversion and cache behavior | `test/presentation/page_canvas/page_view_transform_test.dart` | Presentation adapter, against E1 contract |
| Existing serialized page/document round-trip only | Existing `test/models/exam_document_test.dart` | Document model / serialization |
| Existing editor gesture wiring and visual behavior | Existing `test/widget_test.dart` or a new focused editor widget test | Presentation integration |

The two proposed new paths are recommendations, not claims that these directories or production modules already exist. Before authoring tests, inspect the actual post-architecture source layout and place files alongside the corresponding production package conventions. Do not create speculative production architecture folders merely to match these test paths.

E1 owns the pure page geometry and its test contract. Presentation owns the camera/viewport adapter and widget integration tests. Application, S1, Persistence, and S5 tests are not G02 closure evidence. Existing serialization tests must not be repurposed as geometry-transform tests.

#### F. Final readiness decision

- T14: sufficiently specified for executable pure-transform tests.
- T22: sufficiently specified for exact interval and invalid-state tests, subject to using truly adjacent representable values.
- T28: sufficiently specified for staged/effective/inverse equivalence tests.
- T29-A: sufficiently specified for deterministic invalid-derived-result tests.
- T29-B: **not yet final**; evidence-backed supported numeric ranges must be characterized before a complete numeric-domain pass/fail claim is possible.
- Test ownership is separated; exact paths remain subject to inspection of the production architecture layout before file creation.

**Decision:** G02 is not yet ready for the full test-authoring step because T29-B has an unresolved numeric-domain evidence gate. The next engineering action is a bounded numerical characterization design for T29-B, not writing tests prematurely. No tests were authored or executed and no production code was changed.


### 20.31 G02 T29-B preliminary numerical characterization — bounded test envelope, not a runtime cap

**Purpose:** resolve the design ambiguity left in §20.30 without inventing universal page-size limits or claiming that finite binary64 inputs are all supported. This is a preliminary IEEE-754 binary64 numerical experiment and test-envelope proposal. It is not execution evidence from Dart/Flutter, not a production implementation result, and not a G02 closure result.

#### A. Critical distinction: test envelope versus product acceptance domain

T29-B SHALL establish a reproducible bounded test envelope in which the specified error tolerances are demonstrated. It SHALL NOT turn that envelope into an arbitrary hard-coded product limit.

- The test envelope is a deliberately broad range used to exercise realistic and stress-scale geometry.
- The runtime must reject concretely invalid derived states (non-finite values, zero/negative scale or dimensions, unusable reciprocal, or other explicitly specified invalid arithmetic).
- The runtime is not expected to know the exact mathematical answer for an arbitrary user input and compare its own error to a test tolerance. Tolerances are test evidence, not a generic runtime oracle.
- Passing the envelope does not prove support for every finite positive binary64 input or values outside the envelope.
- If later product requirements need larger pages/viewports or larger out-of-page coordinates, extend the envelope and rerun the characterization rather than silently assuming coverage.

This refines §20.30: the purpose of T29-B is to validate a declared and repeatable numerical test envelope, not to discover a universal maximum that can be enforced by runtime code.

#### B. Preliminary test envelope

Use the following proposed deterministic stress envelope:

| Quantity | Proposed characterization range |
|---|---:|
| Page width and height, independently | 1 to 100,000 NPP |
| Viewport width and height, independently | 100 to 10,000 logical units |
| Page-space test point X | -W to 2W |
| Page-space test point Y | -H to 2H |
| Focal point | Within the viewport |
| Pan displacement X/Y | -1 to +1 viewport dimension on each axis |
| Previous and requested zoom multipliers | 1.0 to 4.0 inclusive |

Page width/height and viewport width/height SHALL vary independently, so the matrix includes extreme aspect ratios and both very small and very large fit scales. Page-space points extend one page dimension beyond either side of the page to exercise off-page geometry without treating clipping as a geometry mutation. Focal points remain viewport-local. Pan is deliberately bounded to one viewport dimension per axis for this characterization; this is a test envelope, not a pan clamp policy.

The theoretical fit-scale interval implied by these independent bounds is:

- minimum: 100 / 100,000 = 0.001;
- maximum: 10,000 / 1 = 10,000.

With z in [1,4], the corresponding theoretical effective-scale interval is [0.001, 40,000], and the reciprocal interval is [0.000025, 1,000]. Every tested derived value must still be checked for finiteness and positivity.

#### C. Preliminary binary64 experiment

A seeded 100,000-case experiment was performed using Python binary64 arithmetic, with seed 20261229. Each case independently sampled page dimensions and viewport dimensions logarithmically across the ranges in section B; sampled page-space points in [-W,2W] × [-H,2H]; sampled viewport-local focal points; sampled pan within ±one viewport dimension; and sampled zOld/zNew within [1,4].

The camera-state path was constructed correctly:
1. Start from fit state.
2. Create the prior zoom state by zooming from 1.0 to zOld around a prior focal point f0.
3. Apply the requested zoom from zOld to zNew around a second focal point f.
4. Apply pan as a separate viewport-space translation.
5. Compare staged mapping with the equivalent final effective mapping and run the inverse using that same final effective state.

Observed results for this seeded sample:
- 100,000 cases; no page-space round-trip tolerance failures.
- Worst observed page-space round-trip error / applicable §20.21 tolerance: approximately 0.5513.
- Maximum observed focal-preservation residual: approximately 9.1e-12 viewport logical units, below the proposed 1e-8 limit.
- Worst observed staged-versus-effective composition error / comparison tolerance: approximately 0.0043.
- Observed fit scales in the sample: approximately 0.001018 to 4,913.14; the full theoretical interval from the envelope remains 0.001 to 10,000.

These are sample observations, not exhaustive proofs or Dart test results. The fixed seed and sampling method must be carried into a reproducible Dart test or equivalent independent test harness. Include deterministic endpoint fixtures in addition to randomized cases; random sampling alone can miss exact boundary and cancellation cases.

#### D. Required deterministic boundary and adversarial cases

The executable T29-B suite SHALL add deterministic fixtures around:
- page dimensions at 1 and 100,000 NPP, independently on each axis;
- viewport dimensions at 100 and 10,000 logical units, independently on each axis;
- combinations producing fit scales at or near 0.001 and 10,000;
- zoom pairs (1,1), (1,4), (4,1), and (4,4);
- page points at -W, 0, W, and 2W, and corresponding Y values;
- focal points at viewport center and each corner;
- pan at zero and each signed viewport-dimension boundary;
- values just inside and outside any representability/derived-result boundary identified by T29-A.

For each accepted case, assert:
- every input and required intermediate/result is finite;
- page and viewport dimensions and effective scale are positive;
- the reciprocal of effective scale is finite and positive;
- focal preservation before pan meets the §20.21 focal tolerance;
- staged/effective composition agrees within a declared viewport-space tolerance;
- inverse round-trip meets the §20.21 page-space tolerance;
- view/camera operations do not mutate canonical page geometry.

For invalid cases, assert explicit rejection and atomic preservation of the last valid camera state. Do not convert a failed calculation into a clamped, rounded, saturated, or substituted geometry value.

#### E. Important correction to T28 test construction

A staged T28 test cannot start from the fit translation while simultaneously using an arbitrary zOld and k=zNew/zOld. That would compare different camera states and create a false failure.

For zOld other than 1, first construct the old camera translation tOld from a known prior fit-to-zOld zoom around a prior focal point f0. Then apply the requested zoom around f using:
- sOld = sFit·zOld;
- k = zNew/zOld;
- tNew = f + k·(tOld-f).

The staged path must follow the same history: fit → prior zoom around f0 → requested zoom around f → pan. The effective path must use the resulting final (sNew,tFinal) pair. This is now a mandatory T28 fixture rule. A simpler fit → zoom test may use zOld=1 only.

#### F. Decision and remaining evidence

- The preliminary experiment supports the proposed envelope as a useful starting test range; it does not establish runtime limits or guarantee all inputs in the envelope.
- T29-B is now sufficiently specified for implementation of the deterministic fixtures and seeded randomized characterization.
- T29-A remains responsible for invalid-derived-value rejection and atomicity.
- T22 remains responsible for exact [1,4] zoom interval boundary acceptance/rejection.
- T14 remains responsible for focal-point preservation.
- T28 must use the corrected prior-camera-state construction in section E.
- The experiment was not run in Dart/Flutter and no repository test was authored or executed. The numerical values above are preliminary design evidence only.
- G02 remains open until the production geometry/viewport implementation is tested against the contract and the applicable tests are executed successfully.

**Next step:** inspect the actual post-architecture production source layout and identify the correct E1 geometry and Presentation camera seams, then implement the already specified tests against those real seams. Do not create speculative architecture folders solely to match proposed test paths.



### 20.32 — Inspection of the actual production layout: E1 geometry and Presentation camera seams

**Inspection date:** 2026-12-29. **Branch inspected:** `development/e1`. **Inspected tree commit:** `6b664b0f93c5b3666b9aba3c690d1f238825f7bb`. **Scope:** read-only source/test layout inspection to replace speculative test paths with evidence from the current repository. No production code or test source was changed.

#### A. Actual source organization

The inspected `lib/` tree is still organized as a small, mostly feature/data/model/widgets Flutter application. Relevant existing files include:

- `lib/features/editor/exam_editor_page.dart` — the editor screen, page selection, zoom-mode state, viewport layout, and page canvas construction are currently concentrated here.
- `lib/models/exam_document.dart` — document/page/element model types and map serialization.
- `lib/widgets/exam_paper_template.dart`, `lib/widgets/purple_exam_template_painter.dart`, and `lib/widgets/exam_grade_grid.dart` — paper presentation and fixed template geometry.
- `lib/data/` — persistence/storage/import services.

There are currently no production source directories named `lib/engines/page_canvas/`, `lib/presentation/page_canvas/`, or equivalent E1/Presentation modules in the inspected tree. The current tree does not yet embody the target architecture as separate implementation packages. Therefore, the proposed future paths from §20.30 must not be treated as existing locations or as instructions to create folders prematurely.

#### B. Where page/document geometry currently lives

The present geometry representation is embedded in the legacy document model:

- `ExamPage` and `ExamElement` are declared in `lib/models/exam_document.dart`.
- Element `x`, `y`, `width`, and `height` are numeric model fields (stored as doubles); page dimensions are also model fields with legacy defaults.
- Serialization/deserialization preserves these numeric values; this is a persistence/model representation, not a standalone NPP geometry contract.
- The rendering path in `ExamEditorPage._buildPaperCanvas` sizes the paper as `595 * scale` by `842 * scale`, and positions element widgets using `element.x * scale`, `element.y * scale`, `element.width * scale`, and `element.height * scale`.
- The fixed purple template painter separately declares a 595 × 842 coordinate space and scales its canvas to the supplied paint size.

**Finding:** there is no isolated production E1 page-geometry module or explicit NPP type/contract in this branch yet. Existing model coordinates and painter coordinates are legacy 595 × 842 page-space values. They must not be relabeled as NPP or treated as proof that the approved NPP contract has already been implemented. The future E1 geometry seam should own page dimensions, page-space rectangle semantics, validation, and pure mapping primitives; model serialization should be adapted to that seam rather than becoming the geometry authority by accident.

#### C. Where camera and viewport behavior currently lives

The current zoom implementation is directly inside `_ExamEditorPageState` in `lib/features/editor/exam_editor_page.dart`:

- State fields include `_zoomMode`, `_zoomCanPan`, `_zoomFitTransform`, `_zoomViewportSize`, `_zoomCenteredPageIndex`, and a Flutter `TransformationController`.
- A `LayoutBuilder` measures the zoom viewport and calculates the fit scale using fixed page dimensions 595 × 842, 12 logical-unit insets on each side, and a legacy upper cap of 1.0.
- A translation matrix centers the already-scaled paper canvas; the child canvas is sized using the calculated fit scale.
- Flutter `InteractiveViewer` owns interactive scale/pan behavior, with `minScale: 1.0`, `maxScale: 4.0`, and `boundaryMargin: EdgeInsets.zero`.
- A viewport-size change triggers a recenter/refit path. Selecting another page while zoom mode is active resets the controller to the cached fit transform, rather than retaining a per-page camera state.
- The current code does not expose a standalone camera/viewport transform adapter or an explicit page-to-viewport forward/inverse mapping API.

**Finding:** the current camera behavior is a Presentation concern, but it is not separated from the editor screen. The future Presentation seam should own viewport measurement, fit/camera state, transform composition, focal zoom, pan, page-switch/resize policy, and conversion between viewport-local coordinates and the E1 page-space API. E1 must not own Flutter widgets, `TransformationController`, `LayoutBuilder`, or device insets.

#### D. Test layout actually present

The inspected `test/` tree contains broad root-level tests and a `test/models/` subdirectory. Relevant existing files:

- `test/models/exam_document_test.dart` — serialization/restoration behavior for the existing document model.
- `test/widget_test.dart` — editor and paper-template widget behavior.
- `test/exam_document_test.dart` — other document/PDF-oriented tests.

There are no existing `test/engines/page_canvas/` or `test/presentation/page_canvas/` directories in the inspected tree. The present tests do not establish the proposed pure E1 geometry contract or a separately testable camera adapter.

#### E. Correct test placement decision

Do not create either proposed test directory merely to satisfy the earlier specification. First establish the corresponding production seams as part of the approved architecture implementation. Once those production modules exist, place focused tests alongside the repository's adopted feature/module test convention:

1. **E1 pure geometry tests:** next to the actual E1 geometry module, covering NPP page/rectangle validation, fit-independent page geometry, forward/inverse mapping primitives where owned by E1, and numeric validity.
2. **Presentation camera tests:** next to the actual Presentation camera/viewport adapter, covering fit, focal zoom, pan, composition, resize/orientation policy, page switching, and viewport-local pointer conversion.
3. **Model tests:** keep `test/models/exam_document_test.dart` for serialization compatibility and model mapping; do not overload it with camera mathematics.
4. **Widget/integration tests:** retain `test/widget_test.dart` or create a focused widget test according to the eventual module convention for actual Flutter interaction wiring.

The exact filenames remain deliberately undecided until the production module names and test convention are established. This avoids building a second, temporary structure that would immediately need moving.

#### F. G02 implications and status

- The actual repository has not yet implemented the approved NPP geometry authority as an isolated E1 module.
- The existing 595 × 842 model/rendering space is legacy behavior and remains evidence for compatibility, not the new canonical geometry contract.
- The zoom implementation currently resides in the editor screen and delegates gesture transforms to Flutter's `InteractiveViewer`; the equations in §§20.28–20.31 are a target contract, not a description of current production behavior.
- The earlier observation that page selection resets to the cached fit transform is confirmed by the actual `_selectPage` implementation. Per-page camera retention is not currently implemented.
- The existing zoom fit cap at 1.0 remains in the legacy implementation; §20.26's uncapped fit rule applies to the new G02 contract, not to a claim that the old code already satisfies it.
- G02 remains **open**. No G02 tests were authored or executed, and no production code was changed.

**Next engineering decision:** use the target architecture implementation to create the real E1 geometry and Presentation camera seams, then write the already specified tests against those modules. Do not write transform tests against `ExamEditorPage` private state or Flutter's `InteractiveViewer` as a substitute for testing the pure contracts.



### 20.33 — Authoritative E1 / Presentation boundary for page geometry and camera transforms

**Inspection date:** 2026-12-29. **Architecture authority inspected:** `docs/architecture/NOON_MASTER_ARCHITECTURE_V5_INDEPENDENT_SOURCE.md` at `fix/v5-master-architecture-review`, blob `cabce9176060b4799c65f2238844fc544d2251cb`. **Functional authority inspected:** `docs/architecture/PHASE-2_ENGINES_AND_SHARED_SYSTEMS_FUNCTIONAL_AUDIT_REGISTER.md` at `phase-2-engine-map`, blob `9b03b6507059254298ce3b4666e7192ed2a541d5`. This is a boundary decision record, not an implementation change.

#### A. Reconciliation of the two authorities

V5 assigns workspace coordinate transformations to E1 and explicitly excludes them from the Responsive & Adaptive Layout Framework. V5 also requires a strict distinction between viewport dimensions and document/page dimensions. The functional audit describes E1 as owning page-space interaction frames, workspace transforms, viewport camera behavior, focal zoom, centering, bounds, pointer conversion and interaction geometry.

These statements are compatible when ownership is split by responsibility rather than by the word “viewport”:

- **E1 owns the workspace spatial model and its mathematics**, including page-space geometry, camera semantics, transform composition, forward/inverse mapping, focal zoom, pan, fit/centering calculations, workspace bounds, and page-space hit-test geometry.
- **Presentation owns framework-facing viewport acquisition and UI integration**, including reading Flutter layout constraints/insets, hosting the editor screen, pointer/event capture, rendering, and adapting UI lifecycle events into technology-neutral E1 inputs.
- **Presentation must not independently reimplement E1 transform mathematics** or keep a second competing camera model.
- **The Responsive & Adaptive Layout Framework** owns application UI layout adaptation and breakpoint policies, not page-space/workspace transformations.
- The Flutter `TransformationController` is an adapter/runtime mechanism, not the authoritative camera contract. Its matrix must be derived from, or synchronized with, the E1-defined camera/transform state.

This resolves the earlier over-broad suggestion that the camera should live entirely in Presentation. That suggestion is superseded by this section.

#### B. E1-owned concepts and contracts

The E1 geometry/workspace module should define technology-neutral concepts equivalent to:

1. **Page geometry:** canonical page dimensions in NPP and validation of finite positive dimensions.
2. **Page-space primitives:** points, vectors and rectangles with explicit page-local semantics (top-left origin; +X right; +Y down under the approved G02 baseline).
3. **Workspace camera state:** the authoritative mathematical state needed to describe the page-to-viewport mapping, including effective scale and translation; it must not contain Flutter classes or device APIs.
4. **Transform operations:** fit/center, forward mapping, inverse mapping, focal zoom, pan, and validation of all intermediate and resulting values.
5. **Workspace policy inputs/outputs:** explicit viewport size and any relevant workspace bounds supplied as technology-neutral numeric values; E1 computes the spatial result without reading MediaQuery, SafeArea, LayoutBuilder or platform insets.
6. **Hit-test coordinate conversion:** mapping pointer positions already expressed in the agreed viewport-local frame back into page space, before E1 spatial hit-testing.

E1 must not own Flutter `Size`, `Offset`, `Matrix4`, `TransformationController`, `LayoutBuilder`, `MediaQuery`, widget lifecycle, or platform inset acquisition. Use E1-owned numeric/value types at the boundary and translate in Presentation.

#### C. Presentation-owned adapter and lifecycle

Presentation should:

- Measure the actual editor viewport after applicable UI regions/insets have been accounted for.
- Convert framework measurements and pointer positions into the E1 contract's technology-neutral viewport-local values.
- Request fit, zoom, pan and inverse mapping operations through E1.
- Hold or coordinate the current immutable E1 camera state as UI presentation state, without redefining its semantics.
- Translate the authoritative E1 transform into Flutter rendering/gesture adapter state.
- Handle widget rebuilds, viewport changes, orientation/layout changes and lifecycle callbacks, then submit the new measured viewport to E1.
- Keep page identity and camera-retention/reset policy explicit; no implicit behavior should be introduced by incidental widget reconstruction.

The exact runtime holder class and file path remain implementation choices. They must be selected when the target source structure is established, not guessed now.

#### D. Responsibility matrix

| Concern | Owner | Boundary |
|---|---|---|
| Canonical NPP page dimensions and page-local coordinates | E1 | No screen or Flutter dependency |
| Page point/rectangle semantics and numeric validation | E1 | Pure, deterministic geometry |
| Page-to-viewport transform equations and inverse | E1 | Technology-neutral values |
| Fit, center, focal zoom and pan mathematics | E1 | E1 camera/transform contract |
| Camera state semantics and invariants | E1 | Presentation may hold current state but cannot redefine it |
| Viewport measurement and Flutter insets | Presentation | Supplies measured viewport values to E1 |
| Pointer/event capture and framework coordinate normalization | Presentation | Converts to the declared E1 viewport-local frame |
| Flutter matrix/controller and widget lifecycle | Presentation | Adapter only; no competing transform authority |
| Responsive breakpoints and application UI adaptation | Responsive & Adaptive Layout Framework | Must not redefine page/workspace geometry |
| Element semantic constraints and specialized content behavior | Owning engine (E2–E7 as applicable) | E1 supplies spatial orchestration, not foreign semantics |
| Final document acceptance and permanent persistence | S1 / Persistence via Application boundaries | E1 does not bypass these authorities |

#### E. Test ownership follows the same boundary

- **E1 unit tests:** NPP geometry validation; page-space primitives; fit/center math; forward/inverse mapping; focal zoom; pan; camera invariants; invalid numeric/intermediate rejection; hit-test coordinate math. These tests must not require Flutter test bindings.
- **Presentation adapter tests:** viewport measurement conversion; inset/origin normalization; pointer coordinate normalization; translation of E1 camera state to Flutter matrix; lifecycle/re-measurement behavior; widget interaction wiring.
- **Cross-boundary/widget tests:** verify that the measured viewport and pointer positions passed by Presentation produce the E1-defined mapping, and that rendering/interaction use the same transform without drift.
- **Model serialization tests:** remain separate and verify legacy import/mapping and persistence representation; they do not establish E1 transform correctness.

This means the earlier T14/T22/T28/T29 mathematical tests belong to the E1 pure geometry/workspace module, not to Presentation. Presentation receives separate adapter tests for its framework-specific responsibilities.

#### F. G02 scope clarification

G02 is an E1-owned geometry/workspace contract. Its closure must prove E1's canonical NPP geometry, camera/transform semantics, numeric behavior and pure mapping mathematics. Presentation integration tests are required for overall feature acceptance, but Flutter widget/controller behavior is not a prerequisite for declaring the E1-owned pure contract implemented and unit-tested. Conversely, passing pure E1 tests alone does not establish integrated editor acceptance.

**Decision:** adopt the E1-mathematics / Presentation-adapter split above as the working implementation boundary, consistent with V5 and the functional audit. It supersedes the earlier statement that the camera itself belongs wholly to Presentation. No source code or tests were changed in this round.

### 20.34 — E1 geometry and workspace API boundary (contract design)

**Date:** 2026-12-29. **Basis:** approved G02 decisions and §§20.28–20.33 in this record; V5 §4.1 (E1 ownership); functional audit §4 (E1 L1–L3 capabilities). **Scope:** technology-neutral API design only. No source-code, test, branch-structure or runtime implementation was changed in this round.

#### A. Design objective

Define the smallest coherent E1-owned surface needed to express page geometry and workspace mapping without binding the engine to Flutter or prematurely freezing class names and file paths.

The API is a domain/workspace capability, not a document repository, widget API, general layout framework or replacement for the existing legacy model. Concrete names below are illustrative contract vocabulary; final language-level names and placement are deferred until the target module is established.

#### B. Core value concepts

| Concept | Meaning and invariants | Coordinate/unit frame |
|---|---|---|
| **PageSize** | Width and height; both finite and strictly positive. | NPP |
| **PagePoint** | A location in one page's local coordinate frame. | NPP; top-left origin, +X right, +Y down |
| **PageVector** | A displacement/direction in page space; not a location. | NPP |
| **PageRect** | A page-space rectangle represented by position and positive finite extent; its edge/containment convention must be consistent and explicitly tested. | NPP |
| **ViewportSize** | Width and height of the usable editor viewport supplied by Presentation; both finite and strictly positive. | Logical viewport units, represented as plain numeric values |
| **ViewportPoint** | A point normalized by Presentation into the agreed viewport-local frame. | Logical viewport units |
| **ViewportVector** | A viewport-local displacement, such as a pan delta. | Logical viewport units |
| **CameraState** | Immutable mathematical state sufficient to reproduce the page-to-viewport mapping: fit scale, zoom factor and viewport-space translation (or an equivalent unambiguous representation). | Technology-neutral numeric values |

These are semantic value types, not aliases that allow page and viewport coordinates to be mixed accidentally. NPP remains the canonical unit for new page geometry. Viewport values are transient inputs/outputs and must never be persisted as page geometry.

A camera state is transient workspace state, not canonical document content. It must not mutate page dimensions, element positions, element sizes or serialized document data.

#### C. Minimum E1 operations

The public E1 geometry/workspace surface should provide these capabilities:

1. **Validate page geometry** — accept only finite, positive page dimensions and valid page-space primitives; report invalid input explicitly.
2. **Create fit/center camera state** — calculate the uncapped fit scale from a valid PageSize and supplied ViewportSize, then center the page according to the agreed viewport frame and insets policy. Presentation supplies the already-normalized usable viewport; E1 does not read platform insets.
3. **Map page to viewport** — transform a PagePoint into a ViewportPoint using the authoritative CameraState.
4. **Map viewport to page** — apply the exact inverse mapping to a ViewportPoint and return a PagePoint; reject invalid or non-invertible state rather than fabricating coordinates.
5. **Zoom to a target zoom factor around a focal point** — preserve the page point under the supplied ViewportPoint while changing the zoom factor within the approved [1, 4] interval; validate all derived values and preserve the prior valid state on rejection.
6. **Pan by a viewport displacement** — update only the camera translation; reject non-finite or unrepresentable results atomically.
7. **Perform basic page-space spatial predicates** — provide the primitive rectangle/point operations required for generic hit-test geometry. E1 owns spatial interpretation and interaction routing; the semantic geometry of specialized content remains with its owning engine.

The transform baseline remains uniform scale plus translation. Rotation, skew, arbitrary affine editing, multi-touch gesture recognition and advanced workspace effects are not implied by G02 and must not be smuggled into this minimum surface.

#### D. Transform semantics

For a valid camera state with effective scale s and viewport translation t, the canonical mapping is:

- Forward: v = s · p + t
- Inverse: p = (v − t) / s

Here p is a PagePoint expressed in NPP and v is a ViewportPoint expressed in viewport logical units. The coordinate frames must be explicit at the API boundary.

The effective scale is derived from the fit scale and the current zoom factor. Fit scale is determined by the usable viewport and page dimensions; zoom factor is constrained to [1, 4]. Focal zoom updates translation so the same page point remains under the focal viewport point. Pan adds a viewport-space displacement to translation. The approved G02 numerical tolerances, finite-value checks, atomic rejection rules and T14/T22/T28/T29 requirements remain controlling; this section does not replace them.

No extra coordinate-origin or inset offset may be silently applied inside both E1 and Presentation. Presentation normalizes the viewport-local frame once; E1 performs the page/workspace mapping once.

#### E. Responsibility at the Presentation boundary

**Presentation supplies to E1:**
- The measured usable viewport width and height after UI regions/insets have been accounted for.
- Pointer/focal positions normalized into the agreed viewport-local coordinate frame.
- Pan deltas expressed in that same frame.
- The current E1 camera state and requested user intent (fit, zoom target, pan), as appropriate.

**E1 returns to Presentation:**
- Validated immutable camera/transform state or an explicit rejection outcome.
- Forward/inverse coordinate mapping results.
- Spatial predicate / hit-test geometry results within E1's generic spatial scope.

Presentation then adapts the returned state to Flutter rendering and gesture mechanisms. Flutter Size, Offset, Matrix4, TransformationController, LayoutBuilder, MediaQuery, widget lifecycle and platform inset acquisition must not leak into E1's inward-facing types or contracts. Presentation must not maintain a second authoritative transform or independently reimplement fit, focal zoom, pan or inverse-mapping mathematics.

#### F. Explicit exclusions and neighboring ownership

- **E1:** page/workspace geometry, coordinate frames, mapping mathematics, camera semantics, generic spatial predicates and interaction geometry.
- **Presentation:** viewport measurement, coordinate normalization from framework events, rendering, gesture/event capture, lifecycle and Flutter adapter state.
- **Responsive & Adaptive Layout Framework:** application UI breakpoints and layout adaptation; it does not redefine page geometry or camera transformations.
- **E2–E7:** semantic rules and specialized content models; E1 may spatially host and interact with them but does not take over their semantics.
- **Page Flow:** automatic content pagination, fragmentation and reflow; not an E1 camera operation.
- **Document Core / Command & History / Persistence:** document admission, canonical mutation lifecycle and durability. Camera changes and transient selection state do not bypass or become substitutes for these authorities.
- **PDF & Print:** output composition and fidelity; E1's viewport transform is not an output-coordinate contract.

#### G. Contract outcome and validation requirements

Operations that can reject invalid input or derived numeric results must expose a technology-neutral, explicit outcome consistent with V5's cross-layer result/error rules. The API must preserve the distinction between invalid domain input, invalid camera state, unsupported operation (if any), and a calculation that cannot be represented safely. It must not silently clamp, round, saturate or substitute page geometry. A rejected camera operation leaves the previous valid camera state unchanged.

Minimum executable E1 verification, once implementation is authorized:
- Page/value construction and finite/positive dimension validation.
- Forward/inverse mapping and round-trip at representative and boundary values.
- Fit/center with viewport smaller than, equal to and larger than page dimensions; verify no legacy 1.0 upper cap.
- Zoom interval endpoints and immediately adjacent representable values; focal invariance.
- Pan direction and composition with zoom.
- Invalid inputs and invalid derived results, including atomic state preservation.
- Proof that camera operations do not mutate canonical page geometry.
- Basic page-space spatial predicates and hit-test coordinate correctness under zoom/pan.
- Deterministic adversarial fixtures plus seeded numeric characterization from the existing T29 specification.

These are required test topics, not a claim that tests have been authored or executed. Existing §20.30 T14/T22/T28/T29 specifications remain in force.

#### H. Deliberately unresolved implementation choices

The following are not frozen by this design: exact Dart class/enum names; whether the API is exposed as value methods or a small stateless service; concrete result/error type names; source directory and file paths; dependency-injection wiring; serialization format for any future persisted page geometry; and the detailed hit-test z-order/overlap policy. Resolve each from the actual target architecture and owning contracts when implementation begins. Do not create speculative folders or generic abstractions merely to match this section.

**Disposition:** E1 geometry/workspace API concepts and ownership boundary are defined at contract-design level. G02 is **not closed**: production implementation and executable verification remain outstanding. No code or tests were changed or run.

### 20.35 — Consumer contract review and E1 API boundary corrections

**Date:** 2026-12-29. **Authorities inspected:** V5 at `fix/v5-master-architecture-review`, blob `cabce9176060b4799c65f2238844fc544d2251cb`; functional audit at `phase-2-engine-map`, blob `9b03b6507059254298ce3b4666e7192ed2a541d5`; current E1 development record §§20.33–20.34. **Scope:** cross-engine/system consumer review and contract-boundary clarification only. No source code or tests were changed or run.

#### A. Overall finding

The §20.34 API is a valid **geometry and camera core**, but it is not yet a complete E1 Level 1 interface. The audit's E1 scope also includes workspace bounds, hit testing, selection interaction, interaction routing, transient move/resize orchestration, multi-page isolation, and submission of accepted changes through the shared change/document authority. These capabilities must be represented as adjacent E1 interaction contracts or later API slices; they must not be silently assumed to be covered by point transforms and rectangle predicates alone.

The review does not justify adding a broad E1 facade or making all peer engines depend on camera services. It justifies a small number of explicit boundary additions and a consumer crosswalk.

#### B. Consumer crosswalk

| Consumer | What it needs from / around E1 | What remains outside E1 |
|---|---|---|
| **E2 Text** | Page-space placement and spatial mapping for text content; conversion of pointer locations into page coordinates before text-specific interaction is invoked. | Text source, shaping, metrics, caret, text selection and text editing. E1 must not interpret text semantics or implement text hit-testing rules. |
| **E3 Mathematics & Matrix** | Page-space placement, generic spatial bounds and coordinate mapping for hosted math content. | Expression/matrix semantics, math-specific editing, validation and layout meaning. |
| **E4 Geometry** | General workspace/page coordinate frame and transforms in which geometry is hosted. | Geometric construction, geometric meaning, constraints and geometry-specific predicates. E1 must not duplicate E4 geometry algorithms. |
| **E5 Chemistry** | Page-space placement and generic spatial interaction frame for hosted chemical content. | Chemical notation, formula/equation semantics and chemistry-specific layout rules. |
| **E6 Assets** | Spatial placement/bounds of asset-backed content when hosted in the page scene. | Asset identity, references, payload, loading, lifecycle and durable asset storage. |
| **E7 Exam & Question** | Page-space placement and visual interaction geometry for question content; preserve stable identities when spatial operations target hosted elements. | Question identity, grouping, numbering, marks, grade association, segmentation and question continuity. |
| **Document Core** | May consume the resulting candidate/document change through the prescribed application workflow; E1 can provide spatial validation data where requested by the owning contract. | Sole final authority for accepting/rejecting the complete candidate. E1 must not expose an acceptance shortcut or claim a candidate is committed. |
| **Command & History** | Receives a completed interaction's proposed change/intent through Application coordination, so it can become a governed document command and history operation. | Command identity, execution/history lifecycle, undo/redo commitment and accepted-history guarantees. A pointer gesture or E1 preview is not a committed command. |
| **Persistence** | No direct camera dependency. It stores accepted canonical document state through its own contracts. | Durable storage, revisioning, backups and recovery. Camera, selection and viewport state are not document geometry and are not implicitly persisted. |
| **Page Flow** | Shares the page coordinate semantics and can consume page-space geometry/bounds where needed to construct or present a distribution result. | Content distribution, overflow, continuation, reflow and pagination decisions. E1 must not calculate or own pagination. |
| **PDF & Print** | No dependency on E1 camera state. It may consume canonical page-space geometry and accepted layout/document data through the applicable document/output contracts. | Final output coordinate mapping, PDF generation, print layout and fidelity. Editor viewport transforms or screenshots are never the output source of truth. |
| **Presentation** | Supplies normalized viewport measurements and pointer inputs; renders E1's authoritative spatial/camera results and hosts transient interaction feedback. | Flutter event capture, widgets, lifecycle, platform insets and framework adapters. It must not maintain competing transform mathematics. |
| **Application / Composition Root** | Application coordinates cross-engine operations and protected document workflows; Composition Root wires concrete collaborators to inward-defined contracts. | Neither becomes owner of E1's spatial mathematics; Composition Root is wiring, not a runtime domain coordinator. |

Peer engines may consume E1-owned coordinate semantics through explicit contracts where required, but this review does **not** mandate direct imports of E1 implementation classes by every engine. The eventual dependency mechanism must preserve V5 inward dependency direction and avoid turning E1 into a central service through which all content semantics must pass.

#### C. Required clarifications to the §20.34 API

1. **Add WorkspaceBounds as a distinct concept.** It describes the valid/navigation extent of the editor workspace and is not the same as PageSize, ViewportSize or pagination output. E1 owns workspace bounds and camera-navigation constraints. The exact policy (finite page-only bounds, multi-page union, margins or other permitted extent) remains to be decided against the approved E1 level and multi-page requirements; do not assume a single-page rectangle is the final workspace model.
2. **Separate geometric hit testing from semantic target resolution.** E1 maps a viewport pointer to page space and evaluates generic spatial candidates. The final target may require stable identity, visual ordering and interaction ownership information. E1 may coordinate the generic spatial/z-order resolution defined by its contract, but must hand the target to the owning engine for text/math/geometry/chemistry/question semantics.
3. **Represent transient selection and interaction state separately from document state.** Selection, hover, active handles, gesture progress and preview transforms are workspace/presentation interaction state. They must not mutate accepted document content merely by changing.
4. **Represent move/resize as preview plus proposal, not direct mutation.** E1 may calculate generic spatial transform proposals and preview geometry. The owning element engine supplies or validates element-specific constraints; Application and the change/document authority govern the accepted mutation. Cancel discards the preview. Commit intent does not itself mean Document Core accepted the candidate or Command & History committed history.
5. **Make multi-page identity explicit.** A PagePoint is local to a particular page. Any cross-page scene lookup or viewport mapping must carry the page identity or a page-qualified reference; coordinates from two pages must never be treated as interchangeable merely because their numeric values match.
6. **Keep camera bounds separate from document bounds.** Camera navigation constraints may use workspace bounds, but must not clamp, resize or otherwise rewrite canonical page or element geometry.
7. **Preserve detailed outcomes.** Invalid inputs, invalid derived numeric state, unavailable target, cancelled interaction, rejected domain constraint and later document-acceptance/persistence outcomes are not interchangeable. E1 reports only the outcome it owns; later workflow stages report their own actual results.

#### D. Contract boundary by interaction stage

The correct responsibility flow for a spatial edit is:

1. Presentation captures the pointer/gesture and normalizes its coordinates.
2. E1 maps the pointer into page space, performs generic spatial resolution, and coordinates the relevant interaction mode.
3. The owning content engine supplies/validates its semantic constraints where the operation concerns specialized content.
4. E1 may calculate a transient preview and a technology-neutral proposed spatial change; it does not mutate the accepted document.
5. Application coordinates the protected change workflow and Command & History operation as required.
6. Relevant engines validate the candidate; Document Core alone decides whole-document acceptance.
7. Command & History records the accepted operation according to its contract; Persistence handles durability when required.
8. Presentation reflects the actual accepted/rejected and persistence status.

This follows V5's document-change flow. It is not a mandate to route camera-only actions (fit, zoom and pan) through document commands: camera and selection state remain transient workspace state unless a separately approved product requirement says otherwise.

#### E. Disposition

- **Retain §20.34** as the E1 geometry/camera core; its NPP and transform ownership are consistent with V5.
- **Extend the E1 contract design** with WorkspaceBounds, page-qualified spatial targeting, transient selection/interaction state, and preview/proposal semantics.
- **Do not add** persistence methods, document acceptance methods, PDF transform methods, text/geometry semantic APIs, or a universal cross-engine interaction service to E1.
- **Keep exact type names and dependency wiring open** until the actual target modules and owning contracts are established.
- **G02 remains open** until the E1 geometry implementation and its executable acceptance tests are completed. This crosswalk is design evidence only, not implementation or integration evidence.

**Disposition:** Consumer review completed for the named engines, shared systems and Presentation/Application boundaries. The §20.34 core is retained with the above bounded additions required before its contract can be treated as a complete E1 Level 1 interface. No code or tests were changed or run.

### 20.36 — WorkspaceBounds and camera-navigation policy

**Date:** 2026-12-29. **Authorities inspected:** V5 §§4.1, 11.2 and the document/page identity and canonical-versus-derived-state rules; functional audit §4 (E1 Level 1 multi-page presentation and Level 2 camera bounds / multi-page scene management); current E1 contract design §§20.34–20.35. **Scope:** workspace extent, multi-page spatial identity and camera-navigation constraints. Documentation/design only; no source code or tests were changed or run.

#### A. Findings and authority boundaries

1. V5 assigns E1 ownership of page/workspace concepts, coordinate systems, workspace transformations and spatial interpretation. It excludes automatic content pagination. Page Flow owns pagination, fragmentation and reflow.
2. Page identity must be stable and explicit. V5 §11.2 records that the reviewed legacy `ExamPage` has no independent stable ID and requires future page identity to be explicit and backward-compatible.
3. V5's canonical/derived-state rules distinguish stable Page identity/order and accepted user-chosen page geometry/placement (canonical) from pagination, fragmentation and reflow (derived). E1 must therefore not infer or own page order from the visual layout algorithm, and must not make temporary layout output into canonical page geometry.
4. The functional audit requires multi-page presentation, page identity and page-local coordinate isolation at Level 1; larger-scene management and camera bounds are Level 2 capabilities. It does not prescribe a single arrangement, fixed gap, finite global canvas, or hard-edge pan behavior.

#### B. Three different spatial concepts

| Concept | Meaning | Owner / rule |
|---|---|---|
| **WorkspaceBounds** | The spatial extent occupied by the currently composed editor workspace, represented from page-qualified placements and any explicitly included workspace regions. It may be a union/envelope for broad queries, but must retain page-level components and identity. | E1 owns the spatial representation and generic bounds calculations. It does not own pagination or decide canonical page order. |
| **CameraNavigationBounds** | Optional constraints on the camera's permitted translation/visible region while navigating the workspace. | E1 owns camera constraint mathematics and application of an explicitly supplied policy. This is not document geometry and must never resize, clamp or rewrite pages/elements. |
| **ViewportSize / Viewport frame** | The usable visible editor area and its normalized local coordinate frame. | Presentation measures and normalizes it; E1 consumes the technology-neutral dimensions and performs camera mathematics. |

The three must not be aliases for one another. In particular, the workspace may be larger than the current viewport; the viewport may show only part of the workspace; and navigation constraints may intentionally permit some visible space beyond the workspace.

#### C. Multi-page workspace model

1. **Page-local coordinates remain authoritative.** A `PagePoint` or `PageRect` is meaningful only with a stable `PageId`. A page-qualified spatial reference is required for cross-page lookup, hit testing and viewport mapping. Numerically equal coordinates on different pages are not the same location.
2. **Page placement is explicit input.** The composed workspace receives page identities and page placements/offsets from the canonical document/workspace arrangement contract. E1 may calculate the resulting spatial extent; it must not invent page ordering, pagination, continuation or reflow.
3. **Bounds preserve components.** A single union rectangle can accelerate broad-phase queries, but it cannot replace the individual page bounds, page identities or gaps between pages. Hit testing must not treat the empty gap between two pages as belonging to either page.
4. **Gaps and surrounding workspace are not fixed here.** The contract supports explicit page placements and therefore can represent zero or non-zero gaps, different arrangements, and explicitly permitted workspace regions. Product-level default gap, orientation/arrangement, margins and whether the workspace is finite or extensible remain configuration/product decisions, not hidden constants in E1.
5. **No infinite-canvas assumption.** E1's minimum contract supports a finite composed extent derived from the current page placements. It does not require an infinite canvas. Nor does it prohibit a future explicitly authorized extensible workspace; such a capability must define its own extent and navigation policy without changing page-local geometry.
6. **Page Flow separation.** Page Flow may provide derived pagination/layout results for presentation, but E1 only consumes a supplied arrangement when asked to present it. Derived reflow output must not silently overwrite canonical Page identity/order or accepted page geometry.

#### D. Camera-navigation policy

The minimum safe contract separates camera mathematics from the policy that constrains it:

- A camera can always be represented and mapped independently of whether a navigation bound is active.
- **No hard clamp is implicit.** With no explicit navigation policy, pan/zoom mapping remains mathematically valid and E1 does not silently clamp translation to the workspace envelope. This preserves focal zoom and allows deliberate surrounding whitespace.
- When a policy is supplied, E1 applies it to camera state only. The policy must state the permitted visible region / translation range and how it is derived; it cannot alter canonical workspace or page geometry.
- The policy must account for viewport size and effective zoom, not merely clamp the camera origin to the workspace rectangle. The constraint must preserve a usable view of the workspace and avoid making page content unreachable.
- Overscroll, elastic resistance, temporary boundary excursion and settling behavior are interaction/presentation choices not established by the current sources. They remain open; they must not be smuggled into the pure geometry contract.
- Any active bound may limit the focal-point preservation guarantee at an edge. This is consistent with §20.30 T14, which already qualifies focal invariance when an explicitly activated camera bound applies.
- Level 1 requires correct multi-page identity/isolation and valid camera mapping. Level 2's Camera Bounds acceptance requires a separately specified navigation policy and tests for page reachability, edge cases and viewport-size/zoom changes. The audit does not justify freezing a specific margin, overscroll amount or clamp mode now.

#### E. Minimum technology-neutral contract additions

| Contract concept | Minimum requirement |
|---|---|
| `PageId` | Stable identity, backward-compatible conversion for legacy pages; its canonical ownership remains with the document identity authority, not invented by E1 at render time. |
| `PagePlacement` | Page-qualified workspace placement supplied by the applicable canonical/derived arrangement source; distinguish page-local geometry from workspace offset. |
| `PageQualifiedPoint` / `PageQualifiedRect` | Pair a page-local primitive with its PageId. Conversion to/from workspace coordinates requires the matching page placement. |
| `WorkspaceBounds` | Preserve per-page bounds and expose a derived aggregate extent for broad spatial queries. Empty inter-page gaps remain empty. |
| `CameraNavigationPolicy` | Optional, explicit policy input; absence means no implicit hard clamp. Policy data is separate from CameraState and canonical document state. |
| `CameraNavigationBounds` | Derived constraint result in workspace/viewport terms, calculated for the current viewport and effective camera scale; it constrains camera translation only. |
| Navigation outcome | Distinguish unconstrained update, constrained update and invalid/unrepresentable request. Rejection leaves the prior valid camera state unchanged. |

This is a conceptual contract boundary, not a freeze of Dart type names, file paths, serialization formats, default page arrangement, gap values, margin values or overscroll behavior.

#### F. Required verification when implementation is authorized

- Two or more pages with distinct PageIds and identical local coordinates remain distinct through mapping and hit testing.
- Page-local ↔ workspace ↔ viewport mappings use the matching page placement and round-trip within the applicable G02 tolerances.
- Aggregate WorkspaceBounds contains all page bounds while retaining individual page bounds; a gap between pages is not hit-testable as page content.
- Different page sizes and explicit non-zero gaps do not cause coordinate aliasing or stale transforms.
- Page order/identity remain stable across viewport resize and presentation reconstruction; viewport changes do not mutate canonical page geometry.
- No-policy pan is not silently clamped; camera-only movement does not mutate document state.
- When a policy is active, test viewport-size and zoom-dependent constraints, reachability of every page, edge behavior, and the T14 focal-point exception at an active bound.
- Invalid policy/bounds or non-finite derived camera state is rejected atomically.
- Derived Page Flow arrangement is consumed as presentation input and is not written back as canonical page order/geometry by E1.

These are specified verification obligations, not authored or executed tests.

#### G. Disposition

- **WorkspaceBounds is distinct from CameraNavigationBounds and ViewportSize.**
- Multi-page spatial identity is page-qualified; the aggregate workspace envelope never replaces per-page identity/bounds.
- E1 owns spatial calculations and camera constraint mechanics; Page Flow owns pagination/reflow; Presentation owns viewport measurement and framework integration.
- No hard camera clamp is assumed by default. Camera constraints require an explicit policy; overscroll and default margins remain open product/interaction decisions.
- G02 remains open. This section adds design-level clarification only; it does not claim implementation, test execution, device acceptance or technical closure.

