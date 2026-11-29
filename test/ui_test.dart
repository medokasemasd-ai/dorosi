import 'package:dorosi/data.dart';
import 'package:dorosi/main.dart';
import 'package:dorosi/models.dart';
import 'package:dorosi/store.dart';
import 'package:dorosi/ui/group_form.dart';
import 'package:dorosi/ui/lesson_checks.dart';
import 'package:dorosi/ui/settings_page.dart';
import 'package:dorosi/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppStore> _open(WidgetTester t) async {
  t.view.physicalSize = const Size(900, 2000);
  t.view.devicePixelRatio = 2.5;
  addTearDown(t.view.reset);
  final store = AppStore(MemoryStorage());
  store.data = AppData(
    students: [Student(id: 's1', name: 'أحمد', joinedAt: DateTime(2026, 1, 1))],
  );
  store.loaded = true;
  await t.pumpWidget(DorosiApp(store: store));
  await t.pumpAndSettle();
  return store;
}

/// Scrolls the settings page until [text] shows, then taps it.
Future<void> _tapInSettings(WidgetTester t, String text) async {
  final list = find.descendant(of: find.byType(SettingsPage), matching: find.byType(Scrollable)).first;
  await t.scrollUntilVisible(find.text(text), 200, scrollable: list);
  await t.pumpAndSettle();
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('currency can be changed to riyal and dollar', (t) async {
    final store = await _open(t);
    await t.tap(find.byTooltip('الإعدادات'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.textContaining('دولار'),
      200,
      scrollable: find.descendant(of: find.byType(SettingsPage), matching: find.byType(Scrollable)).first,
    );
    await t.ensureVisible(find.textContaining('دولار'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('دولار'));
    await t.pumpAndSettle();
    expect(store.data.settings.currency, r'$');
    await t.tap(find.textContaining('ريال'));
    await t.pumpAndSettle();
    expect(store.data.settings.currency, 'ر.س');
  });

  testWidgets('a student can be renamed from their page and deleted', (t) async {
    final store = await _open(t);
    await t.tap(find.text('الطلاب'));
    await t.pumpAndSettle();
    await t.tap(find.text('أحمد'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byTooltip('تعديل الاسم'), 200, scrollable: find.byType(Scrollable).last);
    await t.tap(find.byTooltip('تعديل الاسم'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, 'أحمد علي');
    await t.tap(find.text('حفظ'));
    await t.pumpAndSettle();
    expect(store.data.students.single.name, 'أحمد علي');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('أحمد علي'), findsOneWidget);

    await t.tap(find.text('أحمد علي'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('حذف الطالب'), 200, scrollable: find.byType(Scrollable).last);
    await t.ensureVisible(find.text('حذف الطالب'));
    await t.pumpAndSettle();
    await t.tap(find.text('حذف الطالب'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'حذف'));
    await t.pumpAndSettle();
    expect(store.data.students, isEmpty);
  });

  testWidgets('student page shows the month lessons week by week', (t) async {
    final store = await _open(t);
    final now = DateTime.now();
    store.data.groups.add(
      Group(
        id: 'g',
        name: 'أحمد رياضيات',
        kind: GroupKind.individual,
        prices: [PriceChange(fromMonth: '0000-00', amount: 300)],
        slots: [
          WeeklySlot(weekday: DateTime.saturday, startMin: 17 * 60, durationMin: 60),
          WeeklySlot(weekday: DateTime.tuesday, startMin: 17 * 60, durationMin: 60),
        ],
        studentIds: ['s1'],
        createdAt: DateTime(now.year, now.month),
      ),
    );
    await store.saveGroup(store.data.groups.single);
    await t.tap(find.text('الطلاب'));
    await t.pumpAndSettle();
    await t.tap(find.text('أحمد'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('الحضور'), 200, scrollable: find.byType(Scrollable).last);
    await t.ensureVisible(find.text('الحضور'));
    await t.pumpAndSettle();
    expect(find.textContaining('أسبوع'), findsWidgets);
  });

  testWidgets('payments tab lists who owes in lessons', (t) async {
    final store = await _open(t);
    final now = DateTime.now();
    store.data.students.single.joinedAt = DateTime(now.year, now.month, now.day - 6);
    store.data.groups.add(
      Group(
        id: 'g',
        name: 'رياضيات',
        payType: PayType.perLesson,
        prices: [PriceChange(fromMonth: '0000-00', amount: 100)],
        slots: [for (var w = 1; w <= 7; w++) WeeklySlot(weekday: w, startMin: 0, durationMin: 60)],
        studentIds: ['s1'],
        createdAt: DateTime(now.year, now.month - 1),
      ),
    );
    store.data.payments.add(Payment(id: 'p', studentId: 's1', month: monthKey(now), amount: 300));
    await store.saveGroup(store.data.groups.single);
    await t.tap(find.text('الدفع'));
    await t.pumpAndSettle();
    expect(find.text('أحمد'), findsOneWidget);
    // Seven lessons taken (six days ago up to today), three paid: four left, 400.
    expect(find.text('٤٠٠'), findsWidgets);
    expect(find.text('٤'), findsWidgets);
    await t.tap(find.text('أحمد'));
    await t.pumpAndSettle();
    expect(find.text('تسجيل دفع'), findsOneWidget);
  });

  testWidgets('colour and dark mode can be changed from settings', (t) async {
    final store = await _open(t);
    await t.tap(find.byTooltip('الإعدادات'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('accent-2')));
    await t.pumpAndSettle();
    await t.tap(find.text('ليلي'));
    await t.pumpAndSettle();
    expect(store.data.settings.themeColor, 2);
    expect(store.data.settings.themeMode, 2);
    expect(AppColors.dark, isTrue);
    expect(Theme.of(t.element(find.text('ليلي'))).brightness, Brightness.dark);
    await t.enterText(find.widgetWithText(TextField, 'اسمك (للترحيب في الجدول)'), 'أستاذ محمد');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.textContaining('يا أستاذ محمد'), findsOneWidget);
  });

  testWidgets('showcase mode hides the real students and saves nothing', (t) async {
    final store = await _open(t);
    var reminders = 0;
    store.onChanged = (_) => reminders++;
    await t.tap(find.byTooltip('الإعدادات'));
    await t.pumpAndSettle();
    await _tapInSettings(t, 'المزيد');
    await _tapInSettings(t, 'اعرض بيانات تجريبية');
    expect(store.showcase, isTrue);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('وضع العرض: دي بيانات تجريبية'), findsOneWidget);
    await t.tap(find.text('الطلاب'));
    await t.pumpAndSettle();
    expect(find.text('أحمد'), findsNothing);
    expect(find.text('سارة إبراهيم'), findsOneWidget);
    expect(store.exportJson(), contains('"أحمد"'));
    await t.tap(find.text('خروج'));
    await t.pumpAndSettle();
    expect(store.showcase, isFalse);
    expect(find.text('أحمد'), findsOneWidget);
    expect(reminders, 0);
  });

  testWidgets('home shows the lessons of today, the week can be a list, and every tab explains itself', (t) async {
    final store = await _open(t);
    for (final (i, tab) in ['الجدول', 'الطلاب', 'الدفع'].indexed) {
      await t.tap(find.text(tab).last);
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('شرح').hitTestable().first);
      await t.pumpAndSettle();
      expect(find.text('تبويب $tab'), findsOneWidget, reason: 'tab $i');
      await t.ensureVisible(find.text('تمام'));
      await t.pumpAndSettle();
      await t.tap(find.text('تمام'));
      await t.pumpAndSettle();
    }
    await t.tap(find.text('الجدول').last);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('الإعدادات'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('شرح').hitTestable().last);
    await t.pumpAndSettle();
    expect(find.text('صفحة الإعدادات'), findsOneWidget);
    await t.tap(find.text('تمام'));
    await t.pumpAndSettle();
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('حصص النهارده'), findsNothing); // no classes yet
    store.data.groups.add(
      Group(
        id: 'g',
        name: 'مجموعة',
        slots: [WeeklySlot(weekday: DateTime.now().weekday, startMin: 23 * 60, durationMin: 60)],
        studentIds: ['s1'],
      ),
    );
    await store.updateSettings((_) {});
    await t.pumpAndSettle();
    expect(find.text('حصص النهارده'), findsOneWidget);
    expect(find.text('مجموعة'), findsWidgets);
    await t.tap(find.text('الأسبوع كله'));
    await t.pumpAndSettle();
    await t.tap(find.text('قائمة'));
    await t.pumpAndSettle();
    expect(store.data.settings.scheduleView, 1);
    expect(find.text('النهارده'), findsOneWidget);
    await t.tap(find.text('بالساعات'));
    await t.pumpAndSettle();
    expect(store.data.settings.scheduleView, 2);
    expect(find.text('الأوقات الفاضية'), findsOneWidget);
  });

  testWidgets('student and parent numbers are saved with their country codes', (t) async {
    final store = await _open(t);
    await t.tap(find.text('الطلاب'));
    await t.pumpAndSettle();
    await t.tap(find.text('أحمد'));
    await t.pumpAndSettle();
    expect(find.text('مش مكتوب'), findsWidgets);
    await t.scrollUntilVisible(find.byTooltip('تعديل رقم الطالب'), 200, scrollable: find.byType(Scrollable).last);
    await t.tap(find.byTooltip('تعديل رقم الطالب'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('country')));
    await t.pumpAndSettle();
    await t.tap(find.text('السعودية'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextFormField, 'الرقم'), '0501234567');
    await t.tap(find.text('حفظ'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('تعديل رقم ولي الأمر'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextFormField, 'الرقم'), '01012345678');
    await t.tap(find.text('حفظ'));
    await t.pumpAndSettle();
    final s = store.data.students.single;
    expect(s.phone, '+966501234567');
    expect(s.parentPhone, '+201012345678');
    expect(s.billingPhone, s.parentPhone);
    expect(find.byTooltip('واتساب رقم ولي الأمر'), findsOneWidget);
  });

  testWidgets('a new student needs only a name', (t) async {
    final store = await _open(t);
    await t.tap(find.text('الطلاب'));
    await t.pumpAndSettle();
    await t.tap(find.text('طالب جديد'));
    await t.pumpAndSettle();
    expect(find.text('٣. رقم الموبايل (اختياري)'), findsOneWidget);
    await t.enterText(find.byType(TextFormField).first, 'سارة');
    await t.tap(find.text('حفظ'));
    await t.pumpAndSettle();
    expect(store.data.students.map((s) => s.name), contains('سارة'));
  });

  testWidgets('siblings with a family price are one row in payments', (t) async {
    final store = await _open(t);
    store.data.students
      ..single.family = 'محمود'
      ..add(Student(id: 's2', name: 'ملك', family: 'محمود', joinedAt: DateTime(2026, 1, 1)));
    store.data.groups.add(
      Group(
        id: 'g',
        name: 'مجموعة',
        slots: [WeeklySlot(weekday: DateTime.saturday, startMin: 9 * 60, durationMin: 120)],
        studentIds: ['s1', 's2'],
        payType: PayType.perLesson,
        prices: [PriceChange(fromMonth: '0000-00', amount: 100)],
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    store.data.familyPrices['محمود'] = 200;
    await store.updateSettings((_) {});
    await t.tap(find.text('الدفع'));
    await t.pumpAndSettle();
    expect(find.text('عيلة محمود'), findsOneWidget);
    expect(find.text('ملك'), findsNothing);
    await t.tap(find.text('عيلة محمود'));
    await t.pumpAndSettle();
    await t.tap(find.text('تسجيل دفع'));
    await t.pumpAndSettle();
    expect(find.text('تسجيل دفع: عيلة محمود'), findsOneWidget);
  });

  testWidgets('the assistant answers a question and takes you there', (t) async {
    await _open(t);
    await t.tap(find.byTooltip('اسأل'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'ازاي اسجل ان الطالب دفع');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    expect(find.text('أسجّل إن طالب دفع؟'), findsOneWidget);
    await t.tap(find.text('ودّيني هناك'));
    await t.pumpAndSettle();
    expect(find.text('الباقي على الطلاب كله'), findsOneWidget);
  });

  testWidgets('an extra lesson on a weekly time asks before being counted twice', (t) async {
    final store = await _open(t);
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final g = Group(
      id: 'g',
      name: 'أحمد',
      slots: [WeeklySlot(weekday: tomorrow.weekday, startMin: 16 * 60, durationMin: 60)],
      studentIds: ['s1'],
      createdAt: DateTime(2026, 1, 1),
    );
    await store.saveGroup(g);
    openGroupForm(t.element(find.byType(Scaffold).first), group: g);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('حصة'),
      200,
      scrollable: find.descendant(of: find.byType(GroupForm), matching: find.byType(Scrollable)).first,
    );
    await t.tap(find.text('حصة')); // tomorrow at 4 pm, the weekly time
    await t.pumpAndSettle();
    await t.tap(find.text('حفظ'));
    await t.pumpAndSettle();
    expect(find.text('الحصة دي موجودة أصلًا'), findsOneWidget);
    await t.tap(find.text('امسحها'));
    await t.pumpAndSettle();
    expect(store.data.groups.single.sessions, isEmpty);
  });

  testWidgets('a lesson before the account starts is charged only if the teacher says so', (t) async {
    final store = await _open(t);
    final s = store.data.students.single..joinedAt = DateTime(2026, 11, 29);
    final g = Group(id: 'g', name: 'أحمد', studentIds: ['s1']);
    final ask = offerToCharge(t.element(find.byType(Scaffold).first), g, [DateTime(2026, 11, 15)]);
    await t.pumpAndSettle();
    expect(find.text('تحسب الحصة دي عليهم؟'), findsOneWidget);
    await t.tap(find.text('أيوه، احسبها'));
    await t.pumpAndSettle();
    await ask;
    expect(s.joinedAt, DateTime(2026, 11, 15));
  });
}
