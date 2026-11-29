import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import 'common.dart';

/// Whether a dated lesson on [date] at [startMin] is already one of the weekly lessons of a class
/// with [slots] that started on [start], so it would be counted twice.
bool isWeeklyLesson(List<WeeklySlot> slots, DateTime start, DateTime date, int startMin) =>
    !dateOnly(date).isBefore(dateOnly(start)) && slots.any((s) => s.weekday == date.weekday && s.startMin == startMin);

/// Asks what to do with extra lessons that are the same as weekly ones: true keeps them,
/// false drops them, null means the teacher backed out.
Future<bool?> keepTwice(BuildContext context, List<DatedSession> same, {String drop = 'امسحها'}) async {
  if (same.isEmpty) return true;
  return showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('الحصة دي موجودة أصلًا'),
      content: Text(
        '${same.map((s) => '${weekdayName(s.date.weekday)} ${fmtShortDate(s.date)} ${fmtTime(s.startMin)}').join('\n')}\n\n'
        'ده نفس معاد حصة ثابتة، فلو سبتها هتتحسب مرتين.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('سيبها برضه')),
        FilledButton(onPressed: () => Navigator.pop(c, false), child: Text(drop)),
      ],
    ),
  );
}

/// Lessons on [dates] are charged only to students whose account had started by then. Offers to
/// move the start of the account back for the class's students who had not, so they are charged.
Future<void> offerToCharge(BuildContext context, Group g, Iterable<DateTime> dates) async {
  if (dates.isEmpty) return;
  final store = StoreScope.read(context);
  final d = store.data;
  final first = dates.map(dateOnly).reduce((a, b) => a.isBefore(b) ? a : b);
  final late = [
    for (final id in g.studentIds)
      if (d.student(id) case final s? when dateOnly(s.joinedAt).isAfter(first)) s,
  ];
  if (late.isEmpty) return;
  final ok = await confirm(
    context,
    'تحسب الحصة دي عليهم؟',
    '${late.map((s) => '${s.name}: حسابه بيبدأ ${fmtShortDate(s.joinedAt)}').join('\n')}\n\n'
        'والحصة يوم ${fmtShortDate(first)}، فمش هتتحسب عليه إلا لو بداية حسابه بقت ${fmtShortDate(first)}.',
    ok: 'أيوه، احسبها',
  );
  if (!ok) return;
  for (final s in late) {
    s.joinedAt = first;
    await store.saveStudent(s, {for (final x in d.groupsOf(s, includeArchived: true)) x.id});
  }
}
