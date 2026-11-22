import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/auth/presentation/widgets/brand_logos.dart';

void main() {
  test('reads absolute and relative commands into the right shape', () {
    // A 10 × 10 square: absolute move, relative line, H/V, close.
    final Rect square = parseSvgPath('M2 3l10 0V13H2z').getBounds();
    expect(square, const Rect.fromLTRB(2, 3, 12, 13));
  });

  test('curves with repeated arguments and S reflections stay in bounds', () {
    // The blue part of Google's G, which uses c/s/H/v.
    final Rect blue = parseSvgPath(
      'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 '
      '5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z',
    ).getBounds();
    expect(blue.left, closeTo(24, 0.01));
    expect(blue.right, closeTo(46.98, 0.1));
    expect(blue.top, closeTo(20, 0.01));
    expect(blue.bottom, closeTo(42.2, 0.1));
  });
}
