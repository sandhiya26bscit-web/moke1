# Rentora Architecture

## Directory Structure
- `lib/models/` — immutable domain models, enums, and pure-Dart calculation helpers
- `lib/data/` — curated sample datasets and educational content
- `lib/services/` — `RentalPdfExportService` and `BackupRestoreService`
- `lib/l10n/` — `LocaleController`, `LocaleScope`, and `AppStrings` (English, Tamil, Hindi)
- `lib/theme/` — `AgreementColors` and `AgreementTheme.light`
- `lib/widgets/` — reusable cards, charts, dialogs, and `LanguageSelectorButton`
- `lib/screens/` — feature screens connected via `AppShell` and `AppBar` actions
- `test/` — unit and widget test suites covering every module

## Navigation Graph
- `AppShell` hosts 5 primary tabs: `Agreement`, `Expiry`, `Inspection`, `Complaints`, `Repairs`
- Secondary tools open via `AppBar` actions from `Agreement`, `Expiry`, `Checklist`, `Payment Calendar`, `Expense Analytics`, `Knowledge Library`, `Complaints`, and `Privacy & Security`.
