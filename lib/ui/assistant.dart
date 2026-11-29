import 'package:flutter/material.dart';

import 'breaks.dart';
import 'common.dart';
import 'group_form.dart';
import 'groups_page.dart';
import 'schedule_page.dart';
import 'settings_page.dart';
import 'shell.dart';
import 'student_form.dart';
import 'theme.dart';

/// Where an answer can take the teacher.
enum Go { schedule, students, payments, classes, settings, week, newStudent, newClass, holiday }

class Answer {
  const Answer(this.question, this.words, this.steps, this.go);

  final String question;

  /// Words people may use when asking, written plainly (see [normalize]).
  final List<String> words;
  final List<String> steps;
  final Go go;
}

const answers = [
  Answer(
    'أضيف طالب جديد إزاي؟',
    ['طالب جديد', 'اضيف طالب', 'ضيف طالب', 'سجل طالب', 'تسجيل طالب', 'ادخل طالب'],
    [
      'افتح تبويب الطلاب ودوس "طالب جديد" تحت.',
      'اكتب اسمه، واختار الحصة اللي بياخدها، ورقمه لو عايز.',
      'دوس حفظ. باقي البيانات تكمّلها بعدين من صفحته.',
    ],
    Go.newStudent,
  ),
  Answer(
    'أعدّل اسم طالب أو رقمه أو بياناته؟',
    ['تعديل', 'اعدل', 'عدل', 'اغير اسم', 'غير اسم', 'رقم', 'بيانات', 'المرحله', 'ملاحظات', 'موبايل', 'تليفون'],
    [
      'افتح تبويب الطلاب ودوس على الطالب.',
      'انزل لجزء "البيانات".',
      'دوس ✏️ جنب المعلومة اللي عايز تغيّرها، وبعدين حفظ.',
    ],
    Go.students,
  ),
  Answer(
    'أضيف رقم ولي الأمر؟',
    ['ولي الامر', 'رقم الاب', 'رقم الام', 'رقم الاهل', 'رقم ابوه', 'رقم امه', 'ابوه', 'امه'],
    [
      'افتح صفحة الطالب من تبويب الطلاب.',
      'في "البيانات" دوس ✏️ جنب "رقم ولي الأمر".',
      'تذكير الفلوس على واتساب بيروح لولي الأمر لو رقمه مكتوب.',
    ],
    Go.students,
  ),
  Answer(
    'أمسح طالب أو طالب ساب الدروس؟',
    ['امسح طالب', 'احذف طالب', 'حذف طالب', 'مسح طالب', 'ساب', 'مشي', 'بطل', 'سابق', 'ارشيف'],
    [
      'افتح صفحة الطالب وانزل لآخرها.',
      '"نقله للسابقين" بيخبيه ويحفظ حسابه، وتقدر ترجّعه بعدين من فلتر "السابقين".',
      '"حذف الطالب" بيمسحه هو ومدفوعاته نهائيًا.',
    ],
    Go.students,
  ),
  Answer(
    'أضيف حصة أو مجموعة جديدة؟',
    ['حصه جديده', 'مجموعه جديده', 'اضيف حصه', 'ضيف حصه', 'اضيف مجموعه', 'مراجعه', 'فردي'],
    [
      'في تبويب الجدول دوس "حصة جديدة" تحت.',
      'اختار فردي أو مجموعة أو مراجعة، واكتب الاسم والسعر.',
      'ضيف مواعيدها في الأسبوع والطلاب اللي فيها، وبعدين حفظ.',
    ],
    Go.newClass,
  ),
  Answer(
    'أغيّر معاد حصة ثابتة أو سعرها أو طلابها؟',
    ['معاد', 'ميعاد', 'مواعيد', 'الساعه كام', 'اغير السعر', 'سعر الحصه', 'غليت', 'زود السعر', 'المواعيد الثابته'],
    [
      'في تبويب الجدول انزل ودوس "المواعيد الثابتة".',
      'دوس على الحصة، وغيّر المعاد أو السعر أو الطلاب، وبعدين حفظ.',
      'لو غيّرت السعر، الشهور اللي فاتت بتفضل بالسعر القديم.',
    ],
    Go.classes,
  ),
  Answer(
    'الحصة بالشهر ولا بالحصة؟',
    ['شهري', 'بالشهر', 'بالحصه', 'بالساعه', 'نظام الدفع', 'ساعتين'],
    [
      'افتح "المواعيد الثابتة" من الجدول ودوس على الحصة.',
      'اختار "شهري" أو "بالحصة".',
      'بالحصة: السعر للساعة، والحصة اللي ساعتين بتتحسب بالضعف.',
    ],
    Go.classes,
  ),
  Answer(
    'حصة النهارده اتلغت؟',
    ['اتلغت', 'الغي', 'الغاء', 'ملغيه', 'مش هعمل', 'مش هقدر'],
    ['في تبويب الجدول، على كارت الحصة دوس ⋮.', 'اختار "إلغاء حصة اليوم ده بس". الحصة دي مش هتتحسب على حد.'],
    Go.schedule,
  ),
  Answer(
    'أنقل حصة ليوم تاني أو أعمل حصة تعويض؟',
    ['انقل', 'نقل', 'تعويض', 'يوم تاني', 'اغير اليوم', 'زياده', 'حصه زياده', 'اجلت', 'اقدم'],
    [
      'في تبويب الجدول، على كارت الحصة دوس ⋮.',
      '"نقل الحصة ليوم أو معاد تاني" بتنقلها مرة واحدة بس.',
      '"إضافة حصة زيادة (تعويض)" بتضيف حصة جديدة في اليوم اللي تختاره.',
    ],
    Go.schedule,
  ),
  Answer(
    'أسجّل غياب أو حضور؟',
    ['غياب', 'غاب', 'حضر', 'حضور', 'ما جاش', 'مجاش', 'مش جاي', 'اتغيب'],
    [
      'بعد ما الحصة تبدأ، افتح الجدول.',
      'جنب كل طالب في الحصة زرار "حضر". دوس عليه لو الطالب غاب، والحصة دي مش هتتحسب عليه.',
      'لحصة فاتت: من صفحة الطالب في جزء "الحضور" دوس على الحصة وغيّرها.',
    ],
    Go.schedule,
  ),
  Answer(
    'أسجّل إن طالب دفع؟',
    ['سجل دفع', 'دفع', 'دفعه', 'استلمت', 'قبضت', 'خدت فلوس', 'ادانى', 'اداني', 'دافع'],
    [
      'افتح تبويب الدفع ودوس على الطالب، واختار "تسجيل دفع".',
      'اكتب المبلغ، أو دوس "كل اللي عليه"، وبعدين حفظ.',
      'لما يخلّص كل اللي عليه، عدّ الحصص بيبدأ من جديد.',
    ],
    Go.payments,
  ),
  Answer(
    'أمسح دفعة اتسجلت غلط؟',
    ['دفعه غلط', 'امسح دفعه', 'حذف دفعه', 'غلطت في المبلغ', 'سجلت غلط'],
    ['افتح صفحة الطالب وانزل لـ"سجل المدفوعات".', 'دوس علامة السلة جنب الدفعة الغلط، وبعدين سجّلها صح.'],
    Go.students,
  ),
  Answer(
    'أعرف مين عليه فلوس؟',
    ['عليه فلوس', 'عليهم فلوس', 'متاخر', 'مدفعش', 'ما دفعش', 'الباقي', 'مين عليه', 'فلوس'],
    [
      'افتح تبويب الدفع: فوق المبلغ الباقي على الكل، وتحت جدول بمين عليه كام.',
      'أو في تبويب الطلاب اختار فلتر "عليهم فلوس".',
    ],
    Go.payments,
  ),
  Answer(
    'أفكّر ولي الأمر بالفلوس على واتساب؟',
    ['واتساب', 'واتس', 'افكر', 'فكر', 'ابعت', 'رساله', 'تذكير بالفلوس'],
    [
      'افتح تبويب الدفع ودوس على الطالب.',
      'اختار "تذكير بالمبلغ على واتساب"، والرسالة بتتكتب لوحدها بالمبلغ.',
      'بتروح لرقم ولي الأمر لو مكتوب، وإلا لرقم الطالب.',
    ],
    Go.payments,
  ),
  Answer(
    'الإخوات يدفعوا مع بعض بسعر واحد؟',
    ['اخوات', 'اخوه', 'اخواته', 'عيله', 'العيله', 'مع بعض', 'سعر العيله'],
    [
      'افتح صفحة أي واحد فيهم، وفي "البيانات" دوس ✏️ جنب "الإخوات".',
      'اكتب اسم العيلة (نفس الاسم للكل) وسعر الحصة اللي بياخدوها مع بعض.',
      'كده حسابهم واحد، وأي دفعة من أي واحد بتتحسب للكل.',
    ],
    Go.students,
  ),
  Answer(
    'أعمل سعر خاص لطالب؟',
    ['سعر خاص', 'خصم', 'ارخص', 'نص السعر', 'سعر مختلف'],
    ['افتح صفحة الطالب، وفي "البيانات" دوس ✏️ جنب "السعر".', 'اكتب سعره في كل حصة، وسيبها فاضية لو بيدفع العادي.'],
    Go.students,
  ),
  Answer(
    'أوقّف الحصص في الإجازة؟',
    ['اجازه', 'وقف', 'اوقف', 'عيد', 'امتحانات', 'رمضان', 'مسافر', 'سافر', 'سفر'],
    [
      'افتح "المواعيد الثابتة" من الجدول، ودوس علامة الشمسية 🏖️ فوق.',
      'اختار إجازة لفترة محددة، أو وقّف الحصص لحد ما ترجّعها.',
      'في الإجازة مفيش حصص ولا حساب ولا تذكيرات.',
    ],
    Go.holiday,
  ),
  Answer(
    'السنة خلصت، أعمل إيه؟',
    ['السنه خلصت', 'اخر السنه', 'نهايه السنه', 'انهي الحصص', 'سنه جديده', 'الحصه خلصت'],
    [
      'افتح "المواعيد الثابتة" ودوس علامة الشمسية 🏖️.',
      'دوس "السنة خلصت: إنهاء كل الحصص". الحسابات بتفضل محفوظة.',
      'ولحصة واحدة بس: افتحها ومن ⋮ اختار "الحصة خلصت".',
    ],
    Go.holiday,
  ),
  Answer(
    'أشوف الأسبوع كله والأوقات الفاضية؟',
    ['الاسبوع', 'جدول الاسبوع', 'بكره', 'الايام', 'فاضي', 'فاضيه', 'وقت فاضي', 'مواعيد فاضيه', 'بالساعات'],
    [
      'في تبويب الجدول دوس "الأسبوع كله".',
      'اختار "بالساعات": هتشوف كل الحصص في الأسبوع بمواعيدها، وتحت الأوقات الفاضية في كل يوم.',
      'دوس على أي مكان فاضي عشان تضيف حصة زيادة أو حصة ثابتة جديدة في الوقت ده.',
    ],
    Go.week,
  ),
  Answer(
    'أشوف حضور طالب وحسابه؟',
    ['حضر كام', 'كام حصه', 'حضوره', 'حسابه', 'الحساب', 'العد', 'يعد'],
    [
      'افتح تبويب الطلاب ودوس على الطالب.',
      'فوق حسابه: حضر كام، اتدفع كام، ولسه كام، من بعد آخر مرة خلّص فيها.',
      'وتحت "الحضور" شهر بشهر.',
    ],
    Go.students,
  ),
  Answer(
    'أشوف دخلي؟',
    ['دخل', 'الدخل', 'كسبت', 'جمعت', 'الشهر ده', 'تقرير'],
    ['افتح تبويب الدفع وانزل لـ"الدخل في آخر ٦ شهور".', 'وتحته آخر المدفوعات.'],
    Go.payments,
  ),
  Answer(
    'أظبط التذكير قبل الحصة؟',
    ['تذكير', 'اشعار', 'اشعارات', 'تنبيه', 'منبه', 'يفكرني', 'قبلها'],
    [
      'من علامة ⚙️ في الجدول افتح الإعدادات.',
      'اختار تذكير قبل الحصة بكام دقيقة، وتنبيه النهاية، وتذكير الفلوس.',
      'ولحصة واحدة: من ⋮ على كارتها تقفل أو تفتح تذكيرها.',
    ],
    Go.settings,
  ),
  Answer(
    'أغيّر لون التطبيق أو الوضع الليلي أو اسمي؟',
    ['لون', 'الوان', 'ليلي', 'غامق', 'شكل', 'اسمي', 'ثيم'],
    ['من علامة ⚙️ في الجدول افتح الإعدادات.', 'في "شكل التطبيق" اختار اللون والوضع واكتب اسمك.'],
    Go.settings,
  ),
  Answer(
    'الإعدادات فين؟',
    ['اعدادات', 'الاعدادات', 'الضبط', 'ظبط'],
    [
      'في تبويب الجدول، دوس علامة ⚙️ فوق.',
      'فيها التذكيرات وشكل التطبيق والعملة، وتحت "المزيد" النسخة الاحتياطية ووضع العرض والويدجت والتحديثات.',
    ],
    Go.settings,
  ),
  Answer(
    'أغيّر العملة؟',
    ['عمله', 'ريال', 'جنيه', 'دولار'],
    ['من علامة ⚙️ في الجدول افتح الإعدادات، واختار العملة.'],
    Go.settings,
  ),
  Answer(
    'أعمل نسخة احتياطية أو أنقل لموبايل جديد؟',
    [
      'نسخه احتياطيه',
      'احتياطي',
      'باك اب',
      'موبايل جديد',
      'موبايلي الجديد',
      'تليفون جديد',
      'انقل البيانات',
      'استرجاع',
      'ضاعت',
    ],
    [
      'من ⚙️ افتح الإعدادات، وتحت "المزيد" دوس "حفظ نسخة احتياطية" وابعتها لنفسك.',
      'على الموبايل الجديد: نزّل التطبيق، ومن نفس المكان دوس "استرجاع من نسخة".',
    ],
    Go.settings,
  ),
  Answer(
    'أوري التطبيق لحد من غير ما يشوف طلابي؟',
    ['اوري', 'افرج', 'وضع العرض', 'تجريبي', 'حد يشوف', 'مدرس تاني'],
    ['من ⚙️ افتح الإعدادات، وتحت "المزيد" شغّل "اعرض بيانات تجريبية".', 'لما تخلص دوس "خروج" تحت. بياناتك ما بتتغيرش.'],
    Go.settings,
  ),
  Answer(
    'أحط الحصة الجاية على شاشة الموبايل؟',
    ['ويدجت', 'الشاشه الرئيسيه', 'الشاشه'],
    ['من ⚙️ افتح الإعدادات، وتحت "المزيد" دوس "أضف الويدجت للشاشة".'],
    Go.settings,
  ),
  Answer(
    'أحدّث التطبيق؟',
    ['تحديث', 'احدث', 'نسخه جديده', 'اخر نسخه'],
    ['من ⚙️ افتح الإعدادات، وتحت "المزيد" دوس "شوف آخر نسخة".'],
    Go.settings,
  ),
];

/// Arabic written loosely: no marks, one kind of alef, ة as ه, ى as ي.
String normalize(String s) => s
    .replaceAll(RegExp('[ً-ْـ]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .replaceAll(RegExp(r'[^ء-يa-z0-9 ]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

const _filler = {
  'ازاي',
  'ازاى',
  'اعمل',
  'عايز',
  'عاوز',
  'محتاج',
  'ممكن',
  'هل',
  'في',
  'من',
  'علي',
  'ده',
  'دي',
  'ايه',
  'انا',
  'لو',
  'ال',
};

/// The answers that best fit [query], best first.
List<Answer> findAnswers(String query) {
  final q = normalize(query);
  if (q.isEmpty) return [];
  final tokens = q.split(' ').where((w) => w.length > 1 && !_filler.contains(w)).toList();
  final scored = <(Answer, double)>[];
  for (final a in answers) {
    var score = 0.0;
    for (final w in a.words) {
      if (q.contains(w)) score += 2 + w.split(' ').length;
    }
    final title = normalize(a.question);
    for (final t in tokens) {
      final stem = t.startsWith('ال') && t.length > 4 ? t.substring(2) : t;
      if (title.contains(stem)) score += 1;
    }
    if (score > 0) scored.add((a, score));
  }
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  // Leave out answers that fit much worse than the best one.
  return [
    for (final s in scored.take(3))
      if (s.$2 * 2 >= scored.first.$2) s.$1,
  ];
}

Future<void> openAssistant(BuildContext context) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AssistantPage()));

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final _q = TextEditingController();
  String _asked = '';

  void _ask(String text) {
    _q.text = text;
    setState(() => _asked = text.trim());
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final found = findAnswers(_asked);
    return Scaffold(
      appBar: AppBar(title: const Text('اسأل')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const TabHint('اكتب عايز تعمل إيه بكلامك، وأنا أقولك تعمله منين.'),
          TextField(
            controller: _q,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onSubmitted: _ask,
            decoration: InputDecoration(
              hintText: 'مثلًا: أسجّل دفع إزاي؟',
              prefixIcon: const Icon(Icons.chat_bubble_outline),
              suffixIcon: IconButton(tooltip: 'اسأل', icon: const Icon(Icons.send), onPressed: () => _ask(_q.text)),
            ),
          ),
          const SizedBox(height: 16),
          if (_asked.isNotEmpty && found.isEmpty)
            Panel(
              child: Text(
                'مش فاهم قصدك. جرّب تكتبها بكلمة تانية، أو اختار من الأسئلة اللي تحت.',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
          for (final a in found) ...[_AnswerCard(answer: a), const SizedBox(height: 12)],
          if (found.isEmpty) ...[
            const SizedBox(height: 8),
            const SectionTitle('أسئلة كتير بتتسأل'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final a in answers) ActionChip(label: Text(a.question), onPressed: () => _ask(a.question)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.answer});

  final Answer answer;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(answer.question, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final (i, s) in answer.steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 11,
                    backgroundColor: AppColors.primarySoft,
                    child: Text(
                      '١٢٣٤٥'[i],
                      style: TextStyle(fontSize: 12, color: AppColors.onPrimarySoft, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s, style: const TextStyle(height: 1.5))),
                ],
              ),
            ),
          const SizedBox(height: 4),
          FilledButton.tonalIcon(
            onPressed: () => go(context, answer.go),
            icon: const Icon(Icons.arrow_forward),
            label: const Text('ودّيني هناك'),
          ),
        ],
      ),
    );
  }
}

/// Opens the place an answer talks about, from the main tabs.
Future<void> go(BuildContext context, Go to) async {
  final nav = Navigator.of(context);
  nav.popUntil((r) => r.isFirst);
  final ctx = nav.context;
  void tab(int i) => shellTab.value = i;
  switch (to) {
    case Go.schedule:
      tab(0);
    case Go.students:
      tab(1);
    case Go.payments:
      tab(2);
    case Go.classes:
      tab(0);
      await nav.push(MaterialPageRoute(builder: (_) => const GroupsPage()));
    case Go.settings:
      await nav.push(MaterialPageRoute(builder: (_) => const SettingsPage()));
    case Go.week:
      tab(0);
      await nav.push(MaterialPageRoute(builder: (_) => const WeekPage()));
    case Go.newStudent:
      tab(1);
      await openStudentForm(ctx);
    case Go.newClass:
      tab(0);
      await openGroupForm(ctx);
    case Go.holiday:
      tab(0);
      nav.push(MaterialPageRoute(builder: (_) => const GroupsPage()));
      await showBreakSheet(ctx);
  }
}
