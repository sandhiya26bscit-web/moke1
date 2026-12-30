import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'models/privacy_security.dart';
import 'screens/app_shell.dart';
import 'screens/privacy_security_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const RentalAgreementApp());
}

class RentalAgreementApp extends StatefulWidget {
  const RentalAgreementApp({
    super.key,
    this.initialLanguage = AppLanguage.english,
    this.securityController,
  });

  final AppLanguage initialLanguage;
  final SecurityController? securityController;

  @override
  State<RentalAgreementApp> createState() => _RentalAgreementAppState();
}

class _RentalAgreementAppState extends State<RentalAgreementApp> {
  late final LocaleController _localeController;
  late final SecurityController _securityController;
  late final bool _ownsSecurityController;

  @override
  void initState() {
    super.initState();
    _localeController = LocaleController(widget.initialLanguage);
    _ownsSecurityController = widget.securityController == null;
    _securityController = widget.securityController ?? SecurityController();
  }

  @override
  void dispose() {
    _localeController.dispose();
    if (_ownsSecurityController) {
      _securityController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SecurityScope(
      controller: _securityController,
      child: LocaleScope(
        controller: _localeController,
        child: AnimatedBuilder(
          animation: _localeController,
          builder: (context, _) {
            final l10n = AppStrings(_localeController.language);
            return MaterialApp(
              title: l10n.rentalAgreementTitle,
              theme: AgreementTheme.light,
              home: AppLockGate(
                controller: _securityController,
                child: const AppShell(),
              ),
            );
          },
        ),
      ),
    );
  }
}
