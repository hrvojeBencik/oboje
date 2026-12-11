import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/finance/domain/spending_trends.dart';
import 'package:oboje_app/features/finance/presentation/widgets/spending_trends_chart.dart';

void main() {
  final DateTime june = DateTime(2026, 6);
  final List<MonthlySpend> months = <MonthlySpend>[
    MonthlySpend(month: DateTime(2026, 5), total: 500),
    MonthlySpend(month: june, total: 1000),
  ];

  TrendsBarPainter painter({
    Color stub = const Color(0xFF111111),
    Color baseline = const Color(0xFF222222),
    Color averageLine = const Color(0xFF333333),
  }) => TrendsBarPainter(
    months: months,
    focusMonth: june,
    currentMonth: june,
    average: 750,
    barColor: const Color(0xFF00AA00),
    highlightColor: const Color(0xFF00FF00),
    stubColor: stub,
    baselineColor: baseline,
    averageLineColor: averageLine,
    progress: 1,
  );

  test('painting into a chart shorter than its padding does not throw', () {
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    for (final double h in <double>[0, 5, 16, 18, 19.5, 40]) {
      expect(() => painter().paint(canvas, Size(200, h)), returnsNormally);
    }
    recorder.endRecording();
  });

  test('a change of stub, baseline or average line colour repaints', () {
    final TrendsBarPainter base = painter();
    expect(base.shouldRepaint(painter()), isFalse);
    expect(base.shouldRepaint(painter(stub: const Color(0xFFABCDEF))), isTrue);
    expect(
      base.shouldRepaint(painter(baseline: const Color(0xFFABCDEF))),
      isTrue,
    );
    expect(
      base.shouldRepaint(painter(averageLine: const Color(0xFFABCDEF))),
      isTrue,
    );
  });
}
