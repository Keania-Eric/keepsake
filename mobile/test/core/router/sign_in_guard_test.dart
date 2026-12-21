import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keepsake/app.dart';
import 'package:keepsake/data/repositories/auth_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  required AuthRepository auth,
  String location = '/home',
}) async {
  await tester.pumpWidget(
    KeepsakeApp(
      initialLocation: location,
      clock: () => DateTime(2026, 12, 12, 9),
      auth: auth,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _push(WidgetTester tester, String location) async {
  final context = tester.element(find.text('Your shelf'));
  unawaited(GoRouter.of(context).push(location));
  await tester.pumpAndSettle();
}

Future<void> _signInByEmail(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('signUp.email')));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('phoneField.input')),
    'tolu@example.com',
  );
  await tester.pump();
  await tester.tap(find.byKey(const Key('signUp.sendCode')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('signUp.codeField')), '482913');
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('signed out: a protected route shows the sheet over the '
      'current screen, then continues once signed in', (tester) async {
    await _pumpApp(tester, auth: MockAuthRepository());

    await _push(tester, '/your-book');

    expect(find.text('Let’s save your book.'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
    expect(find.text('Your shelf'), findsOneWidget, reason: 'stays on Home');

    await _signInByEmail(tester);
    await tester.tap(find.byKey(const Key('signUp.build')));
    await tester.pumpAndSettle();

    expect(find.text('Let’s save your book.'), findsNothing);
    expect(find.byKey(const Key('signUp.build')), findsNothing);
    expect(find.text('Your shelf'), findsNothing, reason: 'on Your book');
  });

  testWidgets('"Not now" leaves the user where they were', (tester) async {
    await _pumpApp(tester, auth: MockAuthRepository());
    await _push(tester, '/delivery');

    await tester.tap(find.byKey(const Key('signUp.backToPhotos')));
    await tester.pumpAndSettle();

    expect(find.text('Let’s save your book.'), findsNothing);
    expect(find.text('Your shelf'), findsOneWidget);
  });

  testWidgets('a returning customer opens on Home, not Welcome', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      auth: MockAuthRepository(user: MockData.account()),
      location: '/',
    );
    expect(find.text('Your shelf'), findsOneWidget);
    expect(find.text('Make your first book'), findsNothing);
  });

  testWidgets('a first visit opens on Welcome', (tester) async {
    await _pumpApp(tester, auth: MockAuthRepository(), location: '/');
    expect(find.text('Make your first book'), findsOneWidget);
  });

  testWidgets('signed in: protected routes open directly', (tester) async {
    await _pumpApp(tester, auth: MockAuthRepository(user: MockData.account()));
    await _push(tester, '/your-book');

    expect(find.text('Let’s save your book.'), findsNothing);
    expect(find.text('Your shelf'), findsNothing);
  });

  testWidgets('a signed-out deep link opens Home with the sheet', (
    tester,
  ) async {
    await _pumpApp(tester, auth: MockAuthRepository(), location: '/track');

    expect(find.text('Your shelf'), findsOneWidget);
    expect(find.text('Let’s save your book.'), findsOneWidget);
  });

  testWidgets('public routes never ask', (tester) async {
    await _pumpApp(tester, auth: MockAuthRepository());
    await _push(tester, '/pick');

    expect(find.text('Let’s save your book.'), findsNothing);
    expect(find.text('Select Photos'), findsOneWidget);
  });
}
