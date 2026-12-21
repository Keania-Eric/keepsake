import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/user.dart';
import 'package:keepsake/data/repositories/auth_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/picker/picker_screen.dart';
import 'package:keepsake/features/sign_up/sign_up_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/screen.dart';

class _Rejecting extends MockAuthRepository {
  bool rejectSend = false;
  bool cancelConnect = false;

  @override
  Future<void> sendCode(String to) async {
    if (rejectSend) throw const AuthFailure('Too many attempts.');
  }

  @override
  Future<User> verify({required String to, required String code}) async =>
      code == '111111'
      ? super.verify(to: to, code: code)
      : throw const AuthFailure('That code didn’t match.');

  @override
  Future<User> connect(SignInProvider provider) async => throw cancelConnect
      ? const AuthFailure.cancelled()
      : const AuthFailure('Apple sign-in isn’t ready yet.');
}

void main() {
  late _Rejecting auth;
  late SignUpViewModel vm;

  setUp(() {
    auth = _Rejecting();
    vm = SignUpViewModel(
      auth: auth,
      checkHold: Duration.zero,
      connectHold: Duration.zero,
    );
  });
  tearDown(() => vm.dispose());

  Future<void> toCode() async {
    vm
      ..useEmail()
      ..setEmail('tolu@example.com');
    await vm.sendCode();
  }

  test(
    'a wrong code shows the message, clears the boxes and allows a retry',
    () async {
      await toCode();
      await vm.setCode('000000');

      expect(vm.step, SignUpStep.code);
      expect(vm.error, 'That code didn’t match.');
      expect(vm.code, isEmpty);
      expect(vm.checking, isFalse);

      await vm.setCode('1');
      expect(vm.error, isNull, reason: 'typing clears it');
      await vm.setCode('111111');
      expect(vm.step, SignUpStep.done);
    },
  );

  test('a refused code request stays on the contact step', () async {
    auth.rejectSend = true;
    await toCode();

    expect(vm.step, SignUpStep.email);
    expect(vm.error, 'Too many attempts.');
  });

  test('a failed Apple/Google sign-in returns to the start', () async {
    await vm.connect(SignInProvider.apple);

    expect(vm.step, SignUpStep.start);
    expect(vm.error, 'Apple sign-in isn’t ready yet.');
  });

  test('closing the Apple/Google sheet returns to the start quietly', () async {
    auth.cancelConnect = true;
    await vm.connect(SignInProvider.google);

    expect(vm.step, SignUpStep.start);
    expect(vm.error, isNull);
  });

  testWidgets('a wrong code shows the message under the boxes', (tester) async {
    await pumpScreen(
      tester,
      PickerScreen(
        showTourPrompt: false,
        initialSelection: MockData.library.take(20).toList(),
      ),
      auth: _Rejecting(),
      reduceMotion: true,
    );
    Future<void> tap(String key) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    await tap('picker.add');
    await tap('signUp.email');
    await tester.enterText(
      find.byKey(const Key('phoneField.input')),
      'tolu@example.com',
    );
    await tester.pump();
    await tap('signUp.sendCode');
    await tester.enterText(find.byKey(const Key('signUp.codeField')), '000000');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('That code didn’t match.'), findsOneWidget);
    expect(find.byKey(const Key('signUp.error')), findsOneWidget);
  });
}
