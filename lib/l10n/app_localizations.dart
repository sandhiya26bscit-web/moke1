import 'package:material_ui/material_ui.dart';

enum AppLanguage {
  english,
  tamil,
  hindi,
}

extension AppLanguageX on AppLanguage {
  String get code {
    switch (this) {
      case AppLanguage.english:
        return 'en';
      case AppLanguage.tamil:
        return 'ta';
      case AppLanguage.hindi:
        return 'hi';
    }
  }

  String get nativeName {
    switch (this) {
      case AppLanguage.english:
        return 'English';
      case AppLanguage.tamil:
        return 'தமிழ்';
      case AppLanguage.hindi:
        return 'हिन्दी';
    }
  }

  String get englishName {
    switch (this) {
      case AppLanguage.english:
        return 'English';
      case AppLanguage.tamil:
        return 'Tamil';
      case AppLanguage.hindi:
        return 'Hindi';
    }
  }
}

class LocaleController extends ChangeNotifier {
  LocaleController([AppLanguage initialLanguage = AppLanguage.english])
      : _language = initialLanguage;

  AppLanguage _language;

  AppLanguage get language => _language;

  void setLanguage(AppLanguage language) {
    if (_language == language) return;
    _language = language;
    notifyListeners();
  }
}

class LocaleScope extends InheritedNotifier<LocaleController> {
  const LocaleScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LocaleScope>();
    assert(scope != null, 'LocaleScope not found in widget tree');
    return scope!.notifier!;
  }

  static LocaleController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<LocaleScope>()
        ?.notifier;
  }
}

extension LocalizationContextX on BuildContext {
  AppStrings get l10n {
    final controller = LocaleScope.maybeOf(this);
    return AppStrings(controller?.language ?? AppLanguage.english);
  }
}

class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  String _pick({
    required String en,
    required String ta,
    required String hi,
  }) {
    switch (language) {
      case AppLanguage.english:
        return en;
      case AppLanguage.tamil:
        return ta;
      case AppLanguage.hindi:
        return hi;
    }
  }

  String get selectLanguage => _pick(
        en: 'Select Language',
        ta: 'மொழியைத் தேர்ந்தெடுக்கவும்',
        hi: 'भाषा चुनें',
      );

  // Bottom Navigation Tabs
  String get tabAgreement => _pick(
        en: 'Agreement',
        ta: 'ஒப்பந்தம்',
        hi: 'अनुबंध',
      );

  String get tabExpiry => _pick(
        en: 'Expiry',
        ta: 'காலாவதி',
        hi: 'समाप्ति',
      );

  String get tabInspection => _pick(
        en: 'Inspection',
        ta: 'ஆய்வு',
        hi: 'निरीक्षण',
      );

  String get tabComplaints => _pick(
        en: 'Complaints',
        ta: 'புகார்கள்',
        hi: 'शिकायतें',
      );

  String get tabRepairs => _pick(
        en: 'Repairs',
        ta: 'பழுதுபார்ப்பு',
        hi: 'मरम्मत',
      );

  // Screen Titles
  String get rentalAgreementTitle => _pick(
        en: 'Rental Agreement',
        ta: 'வாடகை ஒப்பந்தம்',
        hi: 'किराया अनुबंध',
      );

  String get rentalAgreementSubtitle => _pick(
        en: 'Essential clauses, duties, tenure terms, and document checklist.',
        ta: 'முக்கிய விதிகள், கடமைகள், கால அளவு மற்றும் ஆவணப் பட்டியல்.',
        hi: 'मुख्य शर्तें, कर्तव्य, अवधि और दस्तावेज़ सूची।',
      );

  String get expiryTrackerTitle => _pick(
        en: 'Expiry Tracker',
        ta: 'காலாவதி கண்காணிப்பு',
        hi: 'समाप्ति ट्रैकर',
      );

  String get houseInspectionTitle => _pick(
        en: 'House Inspection Report',
        ta: 'வீடு ஆய்வு அறிக்கை',
        hi: 'घर निरीक्षण रिपोर्ट',
      );

  String get complaintsTitle => _pick(
        en: 'Complaints',
        ta: 'புகார்கள்',
        hi: 'शिकायतें',
      );

  String get repairHistoryTitle => _pick(
        en: 'Repair History',
        ta: 'பழுதுபார்ப்பு வரலாறு',
        hi: 'मरम्मत इतिहास',
      );

  // Rental Agreement Tabs
  String get tabClauses => _pick(
        en: 'Clauses',
        ta: 'விதிகள்',
        hi: 'शर्तें',
      );

  String get tabResponsibilities => _pick(
        en: 'Responsibilities',
        ta: 'பொறுப்புகள்',
        hi: 'जिम्मेदारियां',
      );

  String get tabDuration => _pick(
        en: 'Duration',
        ta: 'காலம்',
        hi: 'अवधि',
      );

  String get tabDocuments => _pick(
        en: 'Documents',
        ta: 'ஆவணங்கள்',
        hi: 'दस्तावेज़',
      );

  String get searchAgreementHint => _pick(
        en: 'Search clauses, duties, duration, or docs',
        ta: 'விதிகள், பொறுப்புகள், காலம் அல்லது ஆவணங்களைத் தேடுங்கள்',
        hi: 'शर्तें, कर्तव्य, अवधि या दस्तावेज़ खोजें',
      );

  // Common Actions
  String get addAgreement => _pick(
        en: 'Add Agreement',
        ta: 'ஒப்பந்தம் சேர்',
        hi: 'अनुबंध जोड़ें',
      );

  String get submitComplaint => _pick(
        en: 'Submit Complaint',
        ta: 'புகார் சமர்ப்பி',
        hi: 'शिकायत दर्ज करें',
      );

  String get addRepair => _pick(
        en: 'Add Repair',
        ta: 'பழுது சேர்',
        hi: 'मरम्मत जोड़ें',
      );

  String get close => _pick(
        en: 'Close',
        ta: 'மூடு',
        hi: 'बंद करें',
      );
}
