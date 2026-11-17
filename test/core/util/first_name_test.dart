import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/util/first_name.dart';

void main() {
  group('firstName', () {
    test('takes the first whitespace-separated word', () {
      expect(firstName('Hrvoje Bencik'), 'Hrvoje');
      expect(firstName('Mary Jane Watson'), 'Mary');
    });

    test('keeps a single name and trims around it', () {
      expect(firstName('Ana'), 'Ana');
      expect(firstName('  Ana  '), 'Ana');
      expect(firstName('\tAna\n Marija'), 'Ana');
    });

    test('is empty for null, empty and blank input', () {
      expect(firstName(null), '');
      expect(firstName(''), '');
      expect(firstName('   '), '');
    });

    test('keeps emoji whole', () {
      expect(firstName('🙂 Ana'), '🙂');
      expect(firstName('Ana🙂 B'), 'Ana🙂');
      expect(firstName('👩‍👩‍👧 Family'), '👩‍👩‍👧');
    });
  });

  test('firstNameOrNull keeps unknown names unknown', () {
    expect(firstNameOrNull(null), isNull);
    expect(firstNameOrNull('Hrvoje Bencik'), 'Hrvoje');
  });

  group('nameInitial', () {
    test('is the upper-cased first character', () {
      expect(nameInitial('hrvoje'), 'H');
      expect(nameInitial(' ana'), 'A');
    });

    test('is ? when blank and whole for emoji', () {
      expect(nameInitial(null), '?');
      expect(nameInitial(''), '?');
      expect(nameInitial('🙂 Ana'), '🙂');
    });
  });
}
