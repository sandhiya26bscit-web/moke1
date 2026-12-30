import 'package:flutter_test/flutter_test.dart';
import 'package:moke1/data/rental_agreement_data.dart';

void main() {
  test('RentalAgreementData has non-empty unique items across all categories', () {
    const content = RentalAgreementData.content;

    expect(content.importantClauses.length, 6);
    expect(content.tenantResponsibilities.length, 5);
    expect(content.durationTerms.length, 4);
    expect(content.requiredDocuments.length, 7);

    final all = content.allItems;
    expect(all.length, 22);
    final ids = all.map((e) => e.id).toSet();
    expect(ids.length, all.length);

    for (final item in all) {
      expect(item.title, isNotEmpty);
      expect(item.summary, isNotEmpty);
      expect(item.details, isNotEmpty);
    }
  });
}
