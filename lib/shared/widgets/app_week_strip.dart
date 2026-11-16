import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/db/date_only.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/theme.dart';
import 'app_pressable.dart';

/// What the strip shows under one day: up to three dots (one per person
/// with something that day, `me` / `partner` colours) and the number of
/// events, for the semantics label.
@immutable
class AppWeekStripDay {
  const AppWeekStripDay({this.dots = const <Color>[], this.eventCount = 0});

  final List<Color> dots;
  final int eventCount;
}

/// Day info for the inclusive range [first]..[last] (date-only values).
/// Days without events may be absent.
typedef AppWeekStripInfo = Map<DateTime, AppWeekStripDay> Function(
  DateTime first,
  DateTime last,
);

/// The week and month grid above the calendar agenda (WeekStrip README):
/// seven columns starting on the locale's first weekday, 44px day cells with
/// `radius-sm`, today filled with `accent`, the selected day outlined 2px in
/// `accent-text`, and dots under days that have events.
///
/// Swipe sideways to page by week, or by month when [monthView]. Switching
/// [monthView] grows or shrinks the grid in `duration-slow` with
/// `ease-standard` (no movement with Reduce Motion). In month view the days
/// of neighbouring months are muted and the grid always has six rows.
///
/// [onVisibleDayChanged] reports a day inside the page now showing (its
/// Thursday for a week, the 1st for a month) so a parent can title it.
class AppWeekStrip extends StatefulWidget {
  const AppWeekStrip({
    super.key,
    required this.selectedDay,
    required this.today,
    required this.monthView,
    required this.dayInfo,
    required this.onDaySelected,
    this.firstWeekday,
    this.onVisibleDayChanged,
  });

  final DateTime selectedDay;
  final DateTime today;
  final bool monthView;
  final AppWeekStripInfo dayInfo;
  final ValueChanged<DateTime> onDaySelected;

  /// First column as a [DateTime.weekday]; defaults to the app locale's.
  final int? firstWeekday;
  final ValueChanged<DateTime>? onVisibleDayChanged;

  /// Height of a day cell.
  static const double cellHeight = AppSizing.tapTarget;

  /// Height of one row of cells including the gap below it.
  static const double rowHeight = cellHeight + AppSpacing.space1;

  @override
  State<AppWeekStrip> createState() => _AppWeekStripState();
}

class _AppWeekStripState extends State<AppWeekStrip> {
  static const int _basePage = 10000;

  late int _firstWeekday;
  late DateTime _anchorWeek;
  late DateTime _anchorMonth;
  late DateTime _focus;
  late PageController _weekController;
  late PageController _monthController;
  bool _ready = false;

  PageController get _controller =>
      widget.monthView ? _monthController : _weekController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final int index = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final int weekday =
        widget.firstWeekday ?? (index == 0 ? DateTime.sunday : index);
    if (!_ready) {
      _firstWeekday = weekday;
      _focus = dateOnly(widget.selectedDay);
      _anchorWeek = _weekStart(_focus);
      _anchorMonth = DateTime(_focus.year, _focus.month);
      _weekController = PageController(initialPage: _weekPageOf(_focus));
      _monthController = PageController(initialPage: _monthPageOf(_focus));
      _ready = true;
    } else if (weekday != _firstWeekday) {
      _firstWeekday = weekday;
      _anchorWeek = _weekStart(_focus);
      _recreateController(monthView: false);
    }
  }

  @override
  void didUpdateWidget(AppWeekStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    final DateTime selected = dateOnly(widget.selectedDay);
    if (widget.firstWeekday != oldWidget.firstWeekday &&
        widget.firstWeekday != null) {
      _firstWeekday = widget.firstWeekday!;
      _anchorWeek = _weekStart(_focus);
      _recreateController(monthView: false);
      _recreateController(monthView: true);
      return;
    }
    if (widget.monthView != oldWidget.monthView) {
      if (widget.monthView) {
        _recreateController(monthView: true);
      } else {
        // Back to a week: the selected day if it is in the month on show,
        // else today if it is, else the 1st.
        final DateTime month = DateTime(_focus.year, _focus.month);
        bool inMonth(DateTime d) =>
            d.year == month.year && d.month == month.month;
        _focus = inMonth(selected)
            ? selected
            : inMonth(dateOnly(widget.today))
            ? dateOnly(widget.today)
            : month;
        _recreateController(monthView: false);
      }
      return;
    }
    if (selected != dateOnly(oldWidget.selectedDay)) {
      final int target = widget.monthView
          ? _monthPageOf(selected)
          : _weekPageOf(selected);
      final bool visible = widget.monthView
          ? _monthPageOf(_focus) == target
          : _weekPageOf(_focus) == target;
      _focus = selected;
      if (!visible && _controller.hasClients) {
        _controller.animateToPage(
          target,
          duration: context.motion(AppMotion.durationSlow),
          curve: AppMotion.easeStandard,
        );
      }
    }
  }

  void _recreateController({required bool monthView}) {
    if (monthView) {
      _monthController.dispose();
      _monthController = PageController(initialPage: _monthPageOf(_focus));
    } else {
      _weekController.dispose();
      _weekController = PageController(initialPage: _weekPageOf(_focus));
    }
  }

  @override
  void dispose() {
    _weekController.dispose();
    _monthController.dispose();
    super.dispose();
  }

  DateTime _weekStart(DateTime day) {
    final int back = (day.weekday - _firstWeekday + 7) % 7;
    return DateTime(day.year, day.month, day.day - back);
  }

  int _weekPageOf(DateTime day) =>
      _basePage + (_daysBetween(_anchorWeek, _weekStart(day)) / 7).floor();

  int _monthPageOf(DateTime day) =>
      _basePage +
      (day.year * 12 + day.month) -
      (_anchorMonth.year * 12 + _anchorMonth.month);

  DateTime _weekStartOfPage(int page) => DateTime(
    _anchorWeek.year,
    _anchorWeek.month,
    _anchorWeek.day + 7 * (page - _basePage),
  );

  DateTime _monthOfPage(int page) =>
      DateTime(_anchorMonth.year, _anchorMonth.month + (page - _basePage));

  void _onPageChanged(int page) {
    final DateTime shown = widget.monthView
        ? _monthOfPage(page)
        : _weekStartOfPage(page).add(const Duration(days: 3));
    _focus = dateOnly(shown);
    widget.onVisibleDayChanged?.call(_focus);
  }

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).toString();
    final bool month = widget.monthView;
    final double height = AppWeekStrip.rowHeight * (month ? 6 : 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _WeekdayHeader(firstWeekday: _firstWeekday, locale: locale),
        AnimatedContainer(
          key: const Key('weekStripBody'),
          duration: context.motion(AppMotion.durationSlow),
          curve: AppMotion.easeStandard,
          height: height,
          child: ClipRect(
            child: PageView.builder(
              key: ValueKey<bool>(month),
              controller: _controller,
              onPageChanged: _onPageChanged,
              itemBuilder: (BuildContext context, int page) {
                final DateTime first = month
                    ? _weekStart(_monthOfPage(page))
                    : _weekStartOfPage(page);
                final int rows = month ? 6 : 1;
                final DateTime? monthOfPage = month ? _monthOfPage(page) : null;
                return OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: AppWeekStrip.rowHeight * rows,
                  child: _PageGrid(
                    first: first,
                    rows: rows,
                    month: monthOfPage,
                    locale: locale,
                    strip: widget,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Whole calendar days from [a] to [b] (DST-safe).
int _daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// The weekday letters above the grid.
class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader({required this.firstWeekday, required this.locale});

  final int firstWeekday;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final DateFormat narrow = DateFormat('EEEEE', locale);
    return ExcludeSemantics(
      child: SizedBox(
        height: 20,
        child: Row(
          children: [
            for (int i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    // 1 Jan 2024 was a Monday.
                    narrow.format(DateTime(2024, 1, firstWeekday + i)),
                    style: context.textStyles.caption.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// [rows] rows of seven day cells starting at [first].
class _PageGrid extends StatelessWidget {
  const _PageGrid({
    required this.first,
    required this.rows,
    required this.month,
    required this.locale,
    required this.strip,
  });

  final DateTime first;
  final int rows;

  /// The month on show (first of month), or `null` for a week page.
  final DateTime? month;
  final String locale;
  final AppWeekStrip strip;

  @override
  Widget build(BuildContext context) {
    final DateTime last = DateTime(
      first.year,
      first.month,
      first.day + rows * 7 - 1,
    );
    final Map<DateTime, AppWeekStripDay> info = strip.dayInfo(first, last);
    final DateTime selected = dateOnly(strip.selectedDay);
    final DateTime today = dateOnly(strip.today);
    final DateFormat labelFormat = DateFormat('EEEE d MMMM', locale);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (int r = 0; r < rows; r++)
          SizedBox(
            height: AppWeekStrip.rowHeight,
            child: Row(
              children: [
                for (int c = 0; c < 7; c++)
                  Expanded(
                    child: _dayCell(
                      DateTime(first.year, first.month, first.day + r * 7 + c),
                      info,
                      selected,
                      today,
                      labelFormat,
                      l10n,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _dayCell(
    DateTime day,
    Map<DateTime, AppWeekStripDay> info,
    DateTime selected,
    DateTime today,
    DateFormat labelFormat,
    AppLocalizations l10n,
  ) {
    final AppWeekStripDay data = info[day] ?? const AppWeekStripDay();
    final bool outside =
        month != null && (day.month != month!.month || day.year != month!.year);
    return _DayCell(
      day: day,
      isToday: day == today,
      isSelected: day == selected,
      isOutsideMonth: outside,
      dots: data.dots,
      semanticsLabel: l10n.calendarDayLabel(
        labelFormat.format(day),
        data.eventCount,
      ),
      onTap: () {
        HapticFeedback.selectionClick();
        strip.onDaySelected(day);
      },
    );
  }
}

/// One 44px day cell.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.isOutsideMonth,
    required this.dots,
    required this.semanticsLabel,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final bool isOutsideMonth;
  final List<Color> dots;
  final String semanticsLabel;
  final VoidCallback onTap;

  /// Most dots under one day.
  static const int maxDots = 3;
  static const double _dot = 5;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final Color textColor = isToday
        ? c.onAccent
        : isOutsideMonth
        ? c.textMuted.withValues(alpha: 0.5)
        : c.text;
    return Semantics(
      button: true,
      selected: isSelected,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space1 / 2),
        child: AppPressable(
          key: Key('weekStripDay-${day.year}-${day.month}-${day.day}'),
          onTap: onTap,
          pressedScale: 0.94,
          builder: (BuildContext context, AppPressState state) => Container(
            height: AppWeekStrip.cellHeight,
            decoration: BoxDecoration(
              color: isToday ? c.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              border: isSelected
                  ? Border.all(color: c.accentText, width: 2)
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '${day.day}',
                  style: context.textStyles.label.copyWith(color: textColor),
                ),
                if (dots.isNotEmpty)
                  Positioned(
                    bottom: 5,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final Color dot in dots.take(maxDots))
                          Container(
                            width: _dot,
                            height: _dot,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              color: isToday ? c.onAccent : dot,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
