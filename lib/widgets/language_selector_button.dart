import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

class LanguageSelectorButton extends StatelessWidget {
  const LanguageSelectorButton({super.key});

  Future<void> _openLanguageDialog(BuildContext context) async {
    final controller = LocaleScope.maybeOf(context);
    if (controller == null) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppStrings(controller.language);
        return AlertDialog(
          title: Text(l10n.selectLanguage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: AppLanguage.values.map((lang) {
              final isSelected = controller.language == lang;
              return ListTile(
                key: Key('language_option_${lang.name}'),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                leading: Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: isSelected
                      ? AgreementColors.primary
                      : AgreementColors.textSecondary,
                ),
                title: Text(
                  lang.nativeName,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                subtitle: Text(lang.englishName),
                onTap: () {
                  controller.setLanguage(lang);
                  Navigator.of(dialogContext).pop();
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IconButton(
      key: const Key('language_selector_button'),
      tooltip: l10n.selectLanguage,
      icon: const Icon(Icons.translate_outlined),
      onPressed: () => _openLanguageDialog(context),
    );
  }
}
