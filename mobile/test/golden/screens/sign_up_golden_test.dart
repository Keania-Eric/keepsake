import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/repositories/auth_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/home/home_screen.dart';
import 'package:keepsake/features/picker/picker_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';
import '../../helpers/screen.dart';

typedef _Steps = Future<void> Function(WidgetTester tester);

Future<void> _tap(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

Future<void> _type(WidgetTester t, String key, String text) async {
  await t.enterText(find.byKey(Key(key)), text);
  await t.pumpAndSettle();
}

Future<void> _phone(WidgetTester t) async {
  await _tap(t, 'picker.add');
  await _tap(t, 'signUp.phone');
}

Future<void> _apple(WidgetTester t) async {
  await _tap(t, 'picker.add');
  await _tap(t, 'signUp.apple');
}

/// I1–I9.
void main() {
  final picker = PickerScreen(
    showTourPrompt: false,
    initialSelection: MockData.figmaSelection(),
  );
  const home = HomeScreen(clock: fixedClock);
  final cases = <(String, Widget, bool, _Steps)>[
    (
      'i1_sign_up_to_save_your_book',
      picker,
      false,
      (t) => _tap(t, 'picker.add'),
    ),
    ('i2_phone_number', picker, false, _phone),
    (
      'i3_phone_number_filled',
      picker,
      false,
      (t) async {
        await _phone(t);
        await _type(t, 'phoneField.input', '8120001122');
      },
    ),
    (
      'i4_enter_the_code',
      picker,
      false,
      (t) async {
        await _phone(t);
        await _type(t, 'phoneField.input', '8120001122');
        await _tap(t, 'signUp.sendCode');
        await _type(t, 'signUp.codeField', '482');
        await t.pump(const Duration(seconds: 1));
      },
    ),
    ('i5_connecting_to_apple_or_google', picker, false, _apple),
    (
      'i6_email_instead',
      picker,
      false,
      (t) async {
        await _tap(t, 'picker.add');
        await _tap(t, 'signUp.email');
      },
    ),
    (
      'i7_youre_all_set',
      picker,
      false,
      (t) async {
        await _apple(t);
        await t.pump(const Duration(seconds: 2));
        await t.pumpAndSettle();
      },
    ),
    ('i8_home_with_profile', home, true, (_) async {}),
    ('i9_account_sheet', home, true, (t) => _tap(t, 'home.account')),
  ];
  for (final (name, screen, signedIn, steps) in cases) {
    testWidgets(name, (tester) async {
      await pumpScreen(
        tester,
        screen,
        auth: MockAuthRepository(user: signedIn ? MockData.account() : null),
        reduceMotion: true,
      );
      await steps(tester);
      await precacheImages(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
      // Let I5's connect hold finish so no timer outlives the test.
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
