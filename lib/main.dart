import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const RentalAgreementApp());
}

class RentalAgreementApp extends StatefulWidget {
  const RentalAgreementApp({
    super.key,
    this.initialLanguage = AppLanguage.english,
  });

  final AppLanguage initialLanguage;

  @override
  State<RentalAgreementApp> createState() => _RentalAgreementAppState();
}

class _RentalAgreementAppState extends State<RentalAgreementApp> {
  late final LocaleController _localeController;

  @override
  void initState() {
    super.initState();
    _localeController = LocaleController(widget.initialLanguage);
  }

  @override
  void dispose() {
    _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LocaleScope(
      controller: _localeController,
      child: AnimatedBuilder(
        animation: _localeController,
        builder: (context, _) {
          final l10n = AppStrings(_localeController.language);
          return MaterialApp(
            title: l10n.rentalAgreementTitle,
            theme: AgreementTheme.light,
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
