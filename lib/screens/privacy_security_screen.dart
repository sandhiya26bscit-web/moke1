import 'package:material_ui/material_ui.dart';

import '../models/privacy_security.dart';
import '../theme/app_theme.dart';
import 'backup_restore_screen.dart';

class AppLockGate extends StatefulWidget {
  const AppLockGate({
    super.key,
    required this.controller,
    required this.child,
    this.biometricPrompt,
  });

  final SecurityController controller;
  final Widget child;
  final Future<bool> Function()? biometricPrompt;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> {
  final TextEditingController _pinController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _unlockWithPin() {
    final ok = widget.controller.verifyPin(_pinController.text);
    if (ok) {
      _pinController.clear();
      setState(() => _errorText = null);
    } else {
      setState(() {
        _errorText =
            'Incorrect PIN (attempts: ${widget.controller.failedAttempts})';
      });
    }
  }

  Future<void> _unlockWithBiometric() async {
    final ok = await widget.controller.authenticateWithBiometric(
      widget.biometricPrompt,
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _errorText = 'Biometric authentication failed.');
    } else {
      setState(() => _errorText = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        if (!widget.controller.isLocked) {
          return widget.child;
        }

        final settings = widget.controller.settings;
        final canBiometric = widget.controller.biometricCapability.isSupported &&
            settings.biometricEnabled;

        return Scaffold(
          key: const Key('app_lock_screen'),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 40,
                        color: AgreementColors.primary,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'App Locked',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Enter your 4-digit PIN to continue',
                        style: TextStyle(
                          fontSize: 12,
                          color: AgreementColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        key: const Key('lock_pin_input'),
                        controller: _pinController,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        maxLength: 4,
                        decoration: InputDecoration(
                          labelText: '4-Digit PIN',
                          errorText: _errorText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('unlock_pin_button'),
                          onPressed: _unlockWithPin,
                          child: const Text('Unlock'),
                        ),
                      ),
                      if (canBiometric) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            key: const Key('unlock_biometric_button'),
                            onPressed: _unlockWithBiometric,
                            icon: const Icon(Icons.fingerprint, size: 18),
                            label: Text(
                              widget.controller.biometricCapability
                                  .biometricLabel,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({
    super.key,
    this.controller,
  });

  final SecurityController? controller;

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  late final SecurityController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    final scoped = widget.controller;
    _ownsController = false;
    _controller = scoped ?? SecurityController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.controller == null) {
      final inherited = SecurityScope.maybeOf(context);
      if (inherited != null && inherited != _controller) {
        // Use inherited controller if provided by SecurityScope
      }
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  SecurityController get _activeController =>
      widget.controller ?? SecurityScope.maybeOf(context) ?? _controller;

  Future<void> _openPinDialog(SecurityController controller) async {
    final pin = await showDialog<String>(
      context: context,
      builder: (_) => const _SetPinDialog(),
    );
    if (pin == null) return;
    controller.setPin(pin);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('4-digit PIN saved and App Lock enabled.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _activeController;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final settings = controller.settings;
        final bioSupported = controller.biometricCapability.isSupported;

        return Scaffold(
          appBar: AppBar(
            title: const Text('App Lock & Privacy'),
            actions: [
              IconButton(
                key: const Key('open_backup_restore_button'),
                tooltip: 'Backup & Restore',
                icon: const Icon(Icons.backup_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const BackupRestoreScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.security_outlined,
                            size: 18,
                            color: AgreementColors.primary,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Local Access Controls',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AgreementColors.primary,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: settings.appLockEnabled
                                  ? AgreementColors.accentSoft
                                  : AgreementColors.background,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              settings.appLockEnabled ? 'Protected' : 'Off',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: settings.appLockEnabled
                                    ? AgreementColors.accent
                                    : AgreementColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        key: const Key('app_lock_switch'),
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Enable App Lock',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          settings.hasPin
                              ? 'PIN configured • ${settings.autoLockTimeout.label}'
                              : 'Set a 4-digit PIN to enable App Lock',
                          style: const TextStyle(fontSize: 12),
                        ),
                        value: settings.appLockEnabled,
                        onChanged: (enabled) {
                          if (enabled && !settings.hasPin) {
                            _openPinDialog(controller);
                          } else {
                            controller.toggleAppLock(enabled);
                          }
                        },
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('set_pin_button'),
                              onPressed: () => _openPinDialog(controller),
                              icon: const Icon(Icons.pin_outlined, size: 18),
                              label: Text(
                                settings.hasPin ? 'Change PIN' : 'Set 4-Digit PIN',
                              ),
                            ),
                          ),
                          if (settings.appLockEnabled && settings.hasPin) ...[
                            const SizedBox(width: 8),
                            FilledButton.tonalIcon(
                              key: const Key('lock_now_button'),
                              onPressed: () {
                                controller.lockNow();
                                Navigator.of(context).maybePop();
                              },
                              icon: const Icon(Icons.lock_outline, size: 18),
                              label: const Text('Lock Now'),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Auto-lock timeout',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          DropdownButton<AutoLockTimeout>(
                            key: const Key('auto_lock_dropdown'),
                            value: settings.autoLockTimeout,
                            items: AutoLockTimeout.values
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                controller.updatePrivacyPreferences(
                                  autoLockTimeout: v,
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.fingerprint,
                            size: 18,
                            color: AgreementColors.primary,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Biometric Authentication',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AgreementColors.primary,
                            ),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        key: const Key('biometric_switch'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          controller.biometricCapability.biometricLabel,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          bioSupported
                              ? (settings.appLockEnabled
                                  ? 'Use biometrics to unlock quickly'
                                  : 'Enable App Lock first to use biometrics')
                              : 'Biometric hardware not supported on this device',
                          style: const TextStyle(fontSize: 12),
                        ),
                        value: settings.biometricEnabled,
                        onChanged: bioSupported && settings.appLockEnabled
                            ? (v) => controller.toggleBiometric(v)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.visibility_off_outlined,
                            size: 18,
                            color: AgreementColors.primary,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Privacy Preferences',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AgreementColors.primary,
                            ),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        key: const Key('privacy_hide_amounts_switch'),
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Hide Sensitive Amounts',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Mask rent, deposit, and utility totals on overview cards',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: settings.hideSensitiveAmounts,
                        onChanged: (v) => controller.updatePrivacyPreferences(
                          hideSensitiveAmounts: v,
                        ),
                      ),
                      SwitchListTile(
                        key: const Key('privacy_export_auth_switch'),
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Require Auth for PDF Export',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Confirm PIN or biometrics before exporting rental reports',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: settings.requireAuthForExport,
                        onChanged: (v) => controller.updatePrivacyPreferences(
                          requireAuthForExport: v,
                        ),
                      ),
                      SwitchListTile(
                        key: const Key('privacy_blur_switcher_switch'),
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Blur Preview in App Switcher',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Hide agreement and financial details when backgrounded',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: settings.blurInAppSwitcher,
                        onChanged: (v) => controller.updatePrivacyPreferences(
                          blurInAppSwitcher: v,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SetPinDialog extends StatefulWidget {
  const _SetPinDialog();

  @override
  State<_SetPinDialog> createState() => _SetPinDialogState();
}

class _SetPinDialogState extends State<_SetPinDialog> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_pinController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set 4-Digit PIN'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('new_pin_field'),
          controller: _pinController,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 4,
          decoration: const InputDecoration(
            labelText: 'Enter 4 digits',
            hintText: 'e.g. 2468',
          ),
          validator: (value) {
            if (value == null || !SecurityController.isValidPin(value)) {
              return 'Enter exactly 4 numeric digits.';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save_pin_button'),
          onPressed: _submit,
          child: const Text('Save PIN'),
        ),
      ],
    );
  }
}
