import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/testing/fake_theme_mode_store.dart';
import 'package:twogether_app/core/theme/theme_mode_cubit.dart';

void main() {
  test('starts on system, so the app follows the device', () {
    expect(ThemeModeCubit(FakeThemeModeStore()).state, ThemeMode.system);
  });

  test('load restores the saved choice', () async {
    final FakeThemeModeStore store = FakeThemeModeStore()
      ..saved = ThemeMode.dark;
    final ThemeModeCubit cubit = ThemeModeCubit(store);
    await cubit.load();
    expect(cubit.state, ThemeMode.dark);
  });

  test('select applies and saves the choice', () async {
    final FakeThemeModeStore store = FakeThemeModeStore();
    final ThemeModeCubit cubit = ThemeModeCubit(store);
    await cubit.select(ThemeMode.light);
    expect(cubit.state, ThemeMode.light);
    expect(store.saved, ThemeMode.light);
  });
}
