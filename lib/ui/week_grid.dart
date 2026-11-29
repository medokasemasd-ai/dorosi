import 'package:flutter/material.dart';

import '../data.dart';
import '../format.dart';
import '../models.dart';
import '../store.dart';
import 'common.dart';
import 'day_page.dart';
import 'group_form.dart';
import 'lesson_checks.dart';
import 'theme.dart';

const _hour = 52.0;
const _dayWidth = 92.0;
const _timeWidth = 46.0;

/// The week hour by hour, a column a day, so the free times stand out.
/// Tapping a free time offers to add a lesson there.
class WeekGrid extends StatelessWidget {
  const WeekGrid({super.key, required this.days, required this.perDay, required this.now});

  final List<DateTime> days;
  final Map<DateTime, List<Lesson>> perDay;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final all = perDay.values.expand((l) => l).toList();
    // From an hour before the first lesson to an hour after the last, at least 2 to 10 pm.
    var from = 14 * 60, to = 22 * 60;
    for (final l in all) {
      if (l.startMin - 60 < from) from = l.startMin - 60;
      if (l.startMin + l.durationMin + 60 > to) to = l.startMin + l.durationMin + 60;
    }
    from = (from ~/ 60 * 60).clamp(0, 23 * 60);
    to = ((to + 59) ~/ 60 * 60).clamp(from + 60, 24 * 60);
    final height = (to - from) / 60 * _hour;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('دوس على أي مكان فاضي عشان تضيف حصة في الوقت ده.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
        const SizedBox(height: 8),
        Panel(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _timeWidth,
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    SizedBox(
                      height: height,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (var m = from; m < to; m += 60)
                            Positioned(
                              top: (m - from) / 60 * _hour - 7,
                              left: 0,
                              right: 4,
                              child: Text(
                                fmtTime(m),
                                textAlign: TextAlign.end,
                                style: TextStyle(fontSize: 10, color: AppColors.muted),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final day in days)
                        _DayColumn(day: day, lessons: perDay[day]!, from: from, to: to, height: height, now: now),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionTitle('الأوقات الفاضية'),
        Text(
          'بين ${fmtTime(from + 60)} و${fmtTime(to - 60)}، ساعة أو أكتر.',
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              for (final day in days)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 70,
                        child: Text(weekdayName(day.weekday), style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      Expanded(
                        child: Text(
                          _free(perDay[day]!, from + 60, to - 60),
                          style: TextStyle(color: AppColors.muted, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Free stretches of an hour or more between [from] and [to], e.g. "٢:٠٠ م – ٥:٠٠ م".
String freeTimes(List<Lesson> lessons, int from, int to) {
  final busy = [for (final l in lessons) (l.startMin, l.startMin + l.durationMin)]
    ..sort((a, b) => a.$1.compareTo(b.$1));
  final gaps = <String>[];
  var t = from;
  for (final (s, e) in busy) {
    if (s - t >= 60) gaps.add('${fmtTime(t)} – ${fmtTime(s)}');
    if (e > t) t = e;
  }
  if (to - t >= 60) gaps.add('${fmtTime(t)} – ${fmtTime(to)}');
  return gaps.join('، ');
}

String _free(List<Lesson> lessons, int from, int to) {
  final f = freeTimes(lessons, from, to);
  return f.isEmpty ? 'مليان' : f;
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.day,
    required this.lessons,
    required this.from,
    required this.to,
    required this.height,
    required this.now,
  });

  final DateTime day;
  final List<Lesson> lessons;
  final int from;
  final int to;
  final double height;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(now) == day;
    // Lessons at the same time share the column side by side.
    final lanes = <Lesson, (int, int)>{};
    final sorted = [...lessons]..sort((a, b) => a.startMin.compareTo(b.startMin));
    final ends = <int>[];
    final cluster = <Lesson>[];
    var clusterEnd = -1;
    void close() {
      for (final l in cluster) {
        lanes[l] = (lanes[l]!.$1, ends.length);
      }
      cluster.clear();
      ends.clear();
    }

    for (final l in sorted) {
      if (l.startMin >= clusterEnd) close();
      var lane = ends.indexWhere((e) => e <= l.startMin);
      if (lane < 0) {
        lane = ends.length;
        ends.add(0);
      }
      ends[lane] = l.startMin + l.durationMin;
      lanes[l] = (lane, 1);
      cluster.add(l);
      if (l.startMin + l.durationMin > clusterEnd) clusterEnd = l.startMin + l.durationMin;
    }
    close();

    return SizedBox(
      width: _dayWidth,
      child: Column(
        children: [
          SizedBox(
            height: 40,
            child: Column(
              children: [
                Text(
                  weekdayName(day.weekday).replaceAll('ال', ''),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: today ? AppColors.primary : AppColors.ink,
                  ),
                ),
                Text(
                  fmtShortDate(day),
                  style: TextStyle(fontSize: 10, color: today ? AppColors.primary : AppColors.muted),
                ),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (t) {
              final m = from + (t.localPosition.dy / _hour * 60).floor() ~/ 30 * 30;
              _addAt(context, day, m);
            },
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: today ? AppColors.primarySoft.withValues(alpha: 0.35) : null,
                border: BorderDirectional(start: BorderSide(color: AppColors.line)),
              ),
              child: LayoutBuilder(
                builder: (context, c) => Stack(
                  children: [
                    for (var m = from + 60; m < to; m += 60)
                      Positioned(
                        top: (m - from) / 60 * _hour,
                        left: 0,
                        right: 0,
                        child: Divider(height: 1, color: AppColors.line),
                      ),
                    for (final l in sorted) _block(context, l, lanes[l]!, c.maxWidth),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _block(BuildContext context, Lesson l, (int, int) lane, double width) {
    final w = (width - 4) / lane.$2;
    final past = l.end.isBefore(now);
    return PositionedDirectional(
      top: (l.startMin - from) / 60 * _hour + 1,
      start: 2 + lane.$1 * w,
      width: w - 2,
      height: l.durationMin / 60 * _hour - 2,
      child: Material(
        color: past ? AppColors.soft : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DayPage(day: l.date))),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Text(
              '${fmtTime(l.startMin)}\n${l.group.name}',
              overflow: TextOverflow.fade,
              style: TextStyle(
                fontSize: 10,
                height: 1.25,
                color: past ? AppColors.muted : AppColors.onPrimarySoft,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Offers to put a lesson at [startMin] on [day]: an extra lesson of a class, or a new weekly class.
Future<void> _addAt(BuildContext context, DateTime day, int startMin) async {
  final store = StoreScope.read(context);
  final groups = store.data.groups.where((g) => !g.archived).toList()..sort((a, b) => a.name.compareTo(b.name));
  final choice = await showModalBottomSheet<Object>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.card,
    builder: (c) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.7),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(
              '${weekdayName(day.weekday)} ${fmtShortDate(day)} · ${fmtTime(startMin)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.event_repeat, color: AppColors.primary),
              title: Text('حصة جديدة ثابتة كل ${weekdayName(day.weekday)}'),
              onTap: () => Navigator.pop(c, 'new'),
            ),
            if (groups.isNotEmpty) ...[
              const Divider(),
              Text('أو حصة زيادة مرة واحدة لـ:', style: TextStyle(color: AppColors.muted)),
              for (final g in groups)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.add),
                  title: Text(g.name),
                  onTap: () => Navigator.pop(c, g),
                ),
            ],
          ],
        ),
      ),
    ),
  );
  if (!context.mounted) return;
  if (choice == 'new') {
    await openGroupForm(context, weekday: day.weekday, startMin: startMin);
  } else if (choice is Group) {
    final duration = choice.slots.isNotEmpty
        ? choice.slots.first.durationMin
        : choice.sessions.isNotEmpty
        ? choice.sessions.first.durationMin
        : 60;
    await store.addExtraLesson(choice, day, startMin, duration);
    if (!context.mounted) return;
    toast(context, 'اتضافت حصة ${choice.name} يوم ${weekdayName(day.weekday)} ${fmtShortDate(day)}');
    await offerToCharge(context, choice, [day]);
  }
}
