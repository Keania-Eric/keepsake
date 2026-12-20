import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/widgets/app_button.dart';
import 'package:keepsake/data/repositories/auth_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/home/home_screen.dart';
import 'package:keepsake/features/picker/picker_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';
import '../../helpers/screen.dart';

Future<void> _tap(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

final _picker = PickerScreen(
  showTourPrompt: false,
  initialSelection: MockData.library.take(20).toList(),
);

Future<MockAuthRepository> _openSignUp(
  WidgetTester t, {
  Size size = figmaFrame,
  double textScale = 1,
}) async {
  final auth = MockAuthRepository();
  await pumpScreen(
    t,
    _picker,
    auth: auth,
    reduceMotion: true,
    size: size,
    textScale: textScale,
  );
  await _tap(t, 'picker.add');
  return auth;
}

Finder _button(String key) => find.byKey(Key(key));

bool _enabled(WidgetTester t, String key) =>
    t.widget<AppButton>(_button(key)).onPressed != null;

void main() {
  testWidgets('Add asks a signed-out user to sign in first', (tester) async {
    await _openSignUp(tester);
    expect(find.text('Let’s save your book.'), findsOneWidget);
    expect(find.textContaining('your 20 photos'), findsOneWidget);
    await _tap(tester, 'signUp.backToPhotos');
    expect(find.text('Let’s save your book.'), findsNothing);
    expect(find.text('stub:building'), findsNothing);
  });

  testWidgets('phone: 10 digits, a 6-digit code, then build', (tester) async {
    final auth = await _openSignUp(tester);
    await _tap(tester, 'signUp.phone');
    expect(find.text('What’s your number?'), findsOneWidget);
    expect(_enabled(tester, 'signUp.sendCode'), isFalse);
    await tester.enterText(find.byKey(const Key('phoneField.input')), '81200');
    await tester.pumpAndSettle();
    expect(_enabled(tester, 'signUp.sendCode'), isFalse);
    await tester.enterText(
      find.byKey(const Key('phoneField.input')),
      '8120001122',
    );
    await tester.pumpAndSettle();
    expect(_enabled(tester, 'signUp.sendCode'), isTrue);
    await _tap(tester, 'signUp.sendCode');
    expect(find.text('Sent to +234 812 000 1122'), findsOneWidget);
    expect(find.text('Resend code in 0:30'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('signUp.codeField')), '482913');
    await tester.pump();
    expect(find.text('Checking…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('You’re all set.'), findsOneWidget);
    expect(auth.user?.contact, '+234 812 000 1122');
    await _tap(tester, 'signUp.build');
    expect(find.text('stub:building'), findsOneWidget);
  });

  testWidgets('resend unlocks after 30 seconds', (tester) async {
    await _openSignUp(tester);
    await _tap(tester, 'signUp.phone');
    await tester.enterText(
      find.byKey(const Key('phoneField.input')),
      '8120001122',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'signUp.sendCode');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Resend code in 0:29'), findsOneWidget);
    await tester.pump(const Duration(seconds: 29));
    expect(find.byKey(const Key('signUp.resend')), findsOneWidget);
    await _tap(tester, 'signUp.resend');
    expect(find.text('Resend code in 0:30'), findsOneWidget);
  });

  testWidgets('email needs a real address; back steps return', (tester) async {
    await _openSignUp(tester);
    await _tap(tester, 'signUp.email');
    expect(find.text('What’s your email?'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('phoneField.input')), 'tolu@');
    await tester.pumpAndSettle();
    expect(_enabled(tester, 'signUp.sendCode'), isFalse);
    await tester.enterText(
      find.byKey(const Key('phoneField.input')),
      'tolu@example.com',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'signUp.sendCode');
    expect(find.text('Sent to tolu@example.com'), findsOneWidget);
    await _tap(tester, 'signUp.backArrow');
    expect(find.text('What’s your email?'), findsOneWidget);
    await _tap(tester, 'signUp.backArrow');
    expect(find.text('Let’s save your book.'), findsOneWidget);
  });

  testWidgets('Apple connects, then all set', (tester) async {
    final auth = await _openSignUp(tester);
    await _tap(tester, 'signUp.apple');
    expect(find.text('Connecting to Apple…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('You’re all set.'), findsOneWidget);
    expect(auth.user?.name, 'Tolu Adeyemi');
  });

  testWidgets('a signed-in user skips sign-up', (tester) async {
    await pumpScreen(
      tester,
      _picker,
      auth: MockAuthRepository(user: MockData.account()),
    );
    await _tap(tester, 'picker.add');
    expect(find.text('stub:building'), findsOneWidget);
  });

  testWidgets('sign-up steps fit every size and 1.3× text', (tester) async {
    for (final size in [figmaFrame, ...sweepSizes]) {
      for (final scale in [1.0, 1.3]) {
        await _openSignUp(tester, size: size, textScale: scale);
        expect(tester.takeException(), isNull, reason: 'I1 $size $scale');
        await _tap(tester, 'signUp.phone');
        expect(tester.takeException(), isNull, reason: 'I2 $size $scale');
      }
    }
  });

  group('Home account (I8, I9)', () {
    testWidgets('signed out shows no avatar', (tester) async {
      await pumpScreen(tester, const HomeScreen(clock: fixedClock));
      expect(find.byKey(const Key('home.account')), findsNothing);
    });

    testWidgets('avatar opens the account sheet; Sign out removes it', (
      tester,
    ) async {
      final auth = MockAuthRepository(user: MockData.account());
      await pumpScreen(tester, const HomeScreen(clock: fixedClock), auth: auth);
      expect(find.text('TA'), findsOneWidget);
      await _tap(tester, 'home.account');
      expect(find.text('Tolu Adeyemi'), findsOneWidget);
      expect(find.text('+234 812 000 1122 · shelf backed up'), findsOneWidget);
      await _tap(tester, 'home.signOut');
      expect(find.byKey(const Key('home.account')), findsNothing);
      expect(auth.user, isNull);
    });
  });
}
