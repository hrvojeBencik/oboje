import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_avatar.dart';
import 'package:twogether_app/shared/widgets/app_avatar_pair.dart';

import 'theme_harness.dart';

BoxDecoration _circle(WidgetTester tester, Finder avatar) {
  final Container box = tester.widget(
    find.descendant(of: avatar, matching: find.byType(Container)).first,
  );
  return box.decoration! as BoxDecoration;
}

void main() {
  testBothThemes('me is cobalt, partner is orange, both circles', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppAvatar(key: Key('me'), initials: 'M'),
          AppAvatar(key: Key('pt'), initials: 'L', tone: AppAvatarTone.partner),
        ],
      ),
      brightness: brightness,
    );

    final BoxDecoration me = _circle(tester, find.byKey(const Key('me')));
    final BoxDecoration pt = _circle(tester, find.byKey(const Key('pt')));
    expect(me.color, c.me);
    expect(me.shape, BoxShape.circle);
    expect(pt.color, c.partner);
    expect(tester.widget<Text>(find.text('M')).style!.color, c.onMe);
    expect(tester.widget<Text>(find.text('L')).style!.color, c.onPartner);
  });

  testBothThemes('sizes 56 / 36 / 24 / 18 scale the initial', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppAvatar(initials: 'A', size: AppSizing.avatarLarge),
          AppAvatar(initials: 'B'),
          AppAvatar(initials: 'C', size: AppSizing.avatarSmall),
          AppAvatar(initials: 'D', size: AppAvatar.sizeXs),
        ],
      ),
      brightness: brightness,
    );
    final Map<String, (double, double)> expected = <String, (double, double)>{
      'A': (56, 20),
      'B': (36, 14),
      'C': (24, 10),
      'D': (18, 8),
    };
    for (final MapEntry<String, (double, double)> e in expected.entries) {
      final Finder avatar = find.ancestor(
        of: find.text(e.key),
        matching: find.byType(AppAvatar),
      );
      expect(tester.getSize(avatar), Size(e.value.$1, e.value.$1));
      expect(tester.widget<Text>(find.text(e.key)).style!.fontSize, e.value.$2);
    }
  });

  testBothThemes('pair: me in front with a bg ring, overlapping partner', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const AppAvatarPair(first: 'M', second: 'L'),
      brightness: brightness,
    );

    expect(tester.getSize(find.byType(AppAvatarPair)), const Size(62, 36));
    final Container ring = tester.widget(
      find.byKey(const Key('appAvatarPairRing')),
    );
    expect((ring.decoration! as BoxDecoration).color, c.bg);
    // Me is painted last, so it is in front.
    final List<Element> avatars = find.byType(AppAvatar).evaluate().toList();
    expect((avatars.last.widget as AppAvatar).tone, AppAvatarTone.me);
    expect(
      tester.getTopLeft(find.text('M')).dx,
      lessThan(tester.getTopLeft(find.text('L')).dx),
    );
  });
}
