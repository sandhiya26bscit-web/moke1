import '../models/agreement_expiry.dart';

abstract final class AgreementExpiryData {
  static List<TrackedAgreement> sampleAgreements(DateTime referenceDate) {
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );

    return [
      TrackedAgreement(
        id: 'agr_green_meadow',
        propertyName: 'Green Meadow Apartment 4B',
        tenantName: 'Arjun Nair',
        startDate: today.subtract(const Duration(days: 315)),
        expiryDate: today.add(const Duration(days: 15)),
        reminderDaysBefore: 30,
      ),
      TrackedAgreement(
        id: 'agr_oakridge_villa',
        propertyName: 'Oakridge Villa 12',
        tenantName: 'Meera Krishnan',
        startDate: today.subtract(const Duration(days: 150)),
        expiryDate: today.add(const Duration(days: 180)),
        reminderDaysBefore: 30,
      ),
      TrackedAgreement(
        id: 'agr_silver_oak',
        propertyName: 'Silver Oak Studio 2A',
        tenantName: 'Karthik Iyer',
        startDate: today.subtract(const Duration(days: 345)),
        expiryDate: today.subtract(const Duration(days: 15)),
        reminderDaysBefore: 30,
      ),
      TrackedAgreement(
        id: 'agr_lakeview_flat',
        propertyName: 'Lakeview Residency 7C',
        tenantName: 'Priya Sharma',
        startDate: today.subtract(const Duration(days: 330)),
        expiryDate: today.add(const Duration(days: 35)),
        reminderDaysBefore: 30,
        isRenewed: true,
      ),
    ];
  }
}
