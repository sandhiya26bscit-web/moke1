import 'package:material_ui/material_ui.dart';

enum AutoLockTimeout {
  immediate,
  oneMinute,
  fiveMinutes,
  never,
}

extension AutoLockTimeoutX on AutoLockTimeout {
  String get label {
    switch (this) {
      case AutoLockTimeout.immediate:
        return 'Immediately';
      case AutoLockTimeout.oneMinute:
        return 'After 1 minute';
      case AutoLockTimeout.fiveMinutes:
        return 'After 5 minutes';
      case AutoLockTimeout.never:
        return 'Never';
    }
  }
}

class BiometricCapability {
  const BiometricCapability({
    required this.isSupported,
    this.biometricLabel = 'Fingerprint / Face Unlock',
  });

  final bool isSupported;
  final String biometricLabel;
}

class PrivacySecuritySettings {
  const PrivacySecuritySettings({
    this.appLockEnabled = false,
    this.biometricEnabled = false,
    this.hideSensitiveAmounts = false,
    this.requireAuthForExport = true,
    this.blurInAppSwitcher = true,
    this.autoLockTimeout = AutoLockTimeout.oneMinute,
    this.pinCode = '',
  });

  final bool appLockEnabled;
  final bool biometricEnabled;
  final bool hideSensitiveAmounts;
  final bool requireAuthForExport;
  final bool blurInAppSwitcher;
  final AutoLockTimeout autoLockTimeout;
  final String pinCode;

  bool get hasPin => pinCode.length == 4;

  PrivacySecuritySettings copyWith({
    bool? appLockEnabled,
    bool? biometricEnabled,
    bool? hideSensitiveAmounts,
    bool? requireAuthForExport,
    bool? blurInAppSwitcher,
    AutoLockTimeout? autoLockTimeout,
    String? pinCode,
  }) {
    return PrivacySecuritySettings(
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      hideSensitiveAmounts: hideSensitiveAmounts ?? this.hideSensitiveAmounts,
      requireAuthForExport: requireAuthForExport ?? this.requireAuthForExport,
      blurInAppSwitcher: blurInAppSwitcher ?? this.blurInAppSwitcher,
      autoLockTimeout: autoLockTimeout ?? this.autoLockTimeout,
      pinCode: pinCode ?? this.pinCode,
    );
  }
}

class SecurityController extends ChangeNotifier {
  SecurityController({
    PrivacySecuritySettings initialSettings = const PrivacySecuritySettings(),
    this.biometricCapability = const BiometricCapability(isSupported: true),
    bool initialLocked = false,
  })  : _settings = initialSettings,
        _isLocked = initialLocked && initialSettings.appLockEnabled;

  final BiometricCapability biometricCapability;
  PrivacySecuritySettings _settings;
  bool _isLocked;
  int _failedAttempts = 0;

  PrivacySecuritySettings get settings => _settings;
  bool get isLocked => _isLocked;
  int get failedAttempts => _failedAttempts;

  static bool isValidPin(String pin) {
    return RegExp(r'^\d{4}$').hasMatch(pin.trim());
  }

  bool setPin(String pin) {
    final trimmed = pin.trim();
    if (!isValidPin(trimmed)) return false;
    _settings = _settings.copyWith(
      pinCode: trimmed,
      appLockEnabled: true,
    );
    _failedAttempts = 0;
    notifyListeners();
    return true;
  }

  void toggleAppLock(bool enabled) {
    if (!enabled) {
      _settings = _settings.copyWith(
        appLockEnabled: false,
        biometricEnabled: false,
      );
      _isLocked = false;
      _failedAttempts = 0;
      notifyListeners();
      return;
    }

    if (!_settings.hasPin) return;
    _settings = _settings.copyWith(appLockEnabled: true);
    notifyListeners();
  }

  bool toggleBiometric(bool enabled) {
    if (enabled && (!biometricCapability.isSupported || !_settings.appLockEnabled)) {
      return false;
    }
    _settings = _settings.copyWith(biometricEnabled: enabled);
    notifyListeners();
    return true;
  }

  void updatePrivacyPreferences({
    bool? hideSensitiveAmounts,
    bool? requireAuthForExport,
    bool? blurInAppSwitcher,
    AutoLockTimeout? autoLockTimeout,
  }) {
    _settings = _settings.copyWith(
      hideSensitiveAmounts: hideSensitiveAmounts,
      requireAuthForExport: requireAuthForExport,
      blurInAppSwitcher: blurInAppSwitcher,
      autoLockTimeout: autoLockTimeout,
    );
    notifyListeners();
  }

  bool lockNow() {
    if (!_settings.appLockEnabled || !_settings.hasPin) return false;
    _isLocked = true;
    notifyListeners();
    return true;
  }

  bool verifyPin(String attempt) {
    if (attempt.trim() == _settings.pinCode && _settings.hasPin) {
      _isLocked = false;
      _failedAttempts = 0;
      notifyListeners();
      return true;
    }
    _failedAttempts++;
    notifyListeners();
    return false;
  }

  Future<bool> authenticateWithBiometric(
    Future<bool> Function()? prompt,
  ) async {
    if (!biometricCapability.isSupported || !_settings.biometricEnabled) {
      return false;
    }
    final ok = prompt == null ? true : await prompt();
    if (ok) {
      _isLocked = false;
      _failedAttempts = 0;
      notifyListeners();
    }
    return ok;
  }
}

class SecurityScope extends InheritedNotifier<SecurityController> {
  const SecurityScope({
    super.key,
    required SecurityController controller,
    required super.child,
  }) : super(notifier: controller);

  static SecurityController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SecurityScope>()
        ?.notifier;
  }
}
