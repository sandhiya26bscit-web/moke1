import 'package:material_ui/material_ui.dart';

import 'screens/rental_agreement_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const RentalAgreementApp());
}

class RentalAgreementApp extends StatelessWidget {
  const RentalAgreementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rental Agreement',
      theme: AgreementTheme.light,
      home: const RentalAgreementScreen(),
    );
  }
}
