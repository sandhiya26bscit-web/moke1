import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/privacy_security.dart';
import 'package:moke1/screens/privacy_security_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('SecurityController unit tests', () {
    test('validates 4-digit PIN, locks app, tracks failed attempts, and unlocks', () {
      final controller = SecurityController();

      expect(SecurityController.isValidPin('123'), isFalse);
      expect(SecurityController.isValidPin('abcd'), isFalse);
      expect(SecurityController.isValidPin('2468'), isTrue);

      expect(controller.setPin('12'), isFalse);
      expect(controller.setPin('2468'), isTrue);
      expect(controller.settings.appLockEnabled, isTrue);

      expect(controller.lockNow(), isTrue);
      expect(controller.isLocked, isTrue);

      expect(controller.verifyPin('0000'), isFalse);
      expect(controller.isLocked, isTrue);
      expect(controller.failedAttempts, 1);

      expect(controller.verifyPin('2468'), isTrue);
      expect(controller.isLocked, isFalse);
      expect(controller.failedAttempts, 0);
    });

    test('handles supported and unsupported biometric authentication', () async {
      final supported = SecurityController(
        biometricCapability: const BiometricCapability(isSupported: true),
      );
      supported.setPin('1357');
      expect(supported.toggleBiometric(true), isTrue);
      supported.lockNow();
      expect(
        await supported.authenticateWithBiometric(() async => true),
        isTrue,
      );
      expect(supported.isLocked, isFalse);

      final unsupported = SecurityController(
        biometricCapability: const BiometricCapability(isSupported: false),
      );
      unsupported.setPin('1357');
      expect(unsupported.toggleBiometric(true), isFalse);
      expect(unsupported.settings.biometricEnabled, isFalse);
    });

    test('disabling app lock clears biometric flag and updates preferences', () {
      final controller = SecurityController();
      controller.setPin('2468');
      controller.toggleBiometric(true);
      expect(controller.settings.biometricEnabled, isTrue);

      controller.toggleAppLock(false);
      expect(controller.settings.appLockEnabled, isFalse);
      expect(controller.settings.biometricEnabled, isFalse);

      controller.updatePrivacyPreferences(
        hideSensitiveAmounts: true,
        autoLockTimeout: AutoLockTimeout.immediate,
      );
      expect(controller.settings.hideSensitiveAmounts, isTrue);
      expect(controller.settings.autoLockTimeout, AutoLockTimeout.immediate);
      expect(AutoLockTimeout.immediate.label, 'Immediately');
    });
  });

  group('PrivacySecurityScreen & AppLockGate widget tests', () {
    testWidgets(
      'sets 4-digit PIN, toggles biometric & privacy switches, and locks/unlocks',
      (WidgetTester tester) async {
        final controller = SecurityController(
          biometricCapability: const BiometricCapability(isSupported: true),
        );

        await tester.pumpWidget(
          RentalAgreementApp(securityController: controller),
        );

        await tester.tap(find.byKey(const Key('open_privacy_security_button')));
        await tester.pumpAndSettle();

        expect(find.text('App Lock & Privacy'), findsOneWidget);

        await tester.tap(find.byKey(const Key('set_pin_button')));
        await tester.pumpAndSettle();

        await tester.enterText(find.byKey(const Key('new_pin_field')), '12');
        await tester.tap(find.byKey(const Key('save_pin_button')));
        await tester.pumpAndSettle();
        expect(find.text('Enter exactly 4 numeric digits.'), findsOneWidget);

        await tester.enterText(find.byKey(const Key('new_pin_field')), '2468');
        await tester.tap(find.byKey(const Key('save_pin_button')));
        await tester.pumpAndSettle();

        expect(find.text('Protected'), findsOneWidget);

        final bioSwitch = find.byKey(const Key('biometric_switch'));
        await tester.scrollUntilVisible(
          bioSwitch,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(bioSwitch);
        await tester.pumpAndSettle();
        expect(controller.settings.biometricEnabled, isTrue);

        final hideAmounts = find.byKey(
          const Key('privacy_hide_amounts_switch'),
        );
        await tester.scrollUntilVisible(
          hideAmounts,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(hideAmounts);
        await tester.pumpAndSettle();
        expect(controller.settings.hideSensitiveAmounts, isTrue);

        final lockNowBtn = find.byKey(const Key('lock_now_button'));
        await tester.scrollUntilVisible(
          lockNowBtn,
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(lockNowBtn);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('app_lock_screen')), findsOneWidget);
        expect(find.byKey(const Key('unlock_biometric_button')), findsOneWidget);

        await tester.enterText(find.byKey(const Key('lock_pin_input')), '9999');
        await tester.tap(find.byKey(const Key('unlock_pin_button')));
        await tester.pumpAndSettle();
        expect(find.text('Incorrect PIN (attempts: 1)'), findsOneWidget);

        await tester.enterText(find.byKey(const Key('lock_pin_input')), '2468');
        await tester.tap(find.byKey(const Key('unlock_pin_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('app_lock_screen')), findsNothing);
        expect(find.text('Rental Agreement'), findsOneWidget);
      },
    );

    testWidgets(
      'displays unsupported notice when biometric hardware is unavailable',
      (WidgetTester tester) async {
        final controller = SecurityController(
          biometricCapability: const BiometricCapability(isSupported: false),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AgreementTheme.light,
            home: PrivacySecurityScreen(controller: controller),
          ),
        );

        await tester.scrollUntilVisible(
          find.text('Biometric hardware not supported on this device'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.text('Biometric hardware not supported on this device'),
          findsOneWidget,
        );
      },
    );
  });
}
