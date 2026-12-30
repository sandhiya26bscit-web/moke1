import '../models/document_reminder.dart';

abstract final class DocumentReminderData {
  static List<TrackedDocument> sampleDocuments(DateTime referenceDate) {
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );

    return [
      TrackedDocument(
        id: 'doc_lease_renewal',
        title: '11-Month Lease Renewal',
        category: DocumentCategory.agreementRenewal,
        referenceNumber: 'AGR-2026-4B',
        issuedDate: today.subtract(const Duration(days: 318)),
        expiryDate: today.add(const Duration(days: 12)),
        reminderDaysBefore: 30,
      ),
      TrackedDocument(
        id: 'doc_renters_insurance',
        title: 'Renter Contents Insurance',
        category: DocumentCategory.insuranceRecord,
        referenceNumber: 'INS-99412-HD',
        issuedDate: today.subtract(const Duration(days: 220)),
        expiryDate: today.add(const Duration(days: 145)),
        reminderDaysBefore: 30,
      ),
      TrackedDocument(
        id: 'doc_police_verif',
        title: 'Tenant Police Verification',
        category: DocumentCategory.identityVerification,
        referenceNumber: 'PV-BLR-7821',
        issuedDate: today.subtract(const Duration(days: 340)),
        expiryDate: today.add(const Duration(days: 25)),
        reminderDaysBefore: 30,
      ),
      TrackedDocument(
        id: 'doc_parking_permit',
        title: 'Society Covered Parking Pass',
        category: DocumentCategory.permitAndPass,
        referenceNumber: 'PKG-4B-02',
        issuedDate: today.subtract(const Duration(days: 375)),
        expiryDate: today.subtract(const Duration(days: 10)),
        reminderDaysBefore: 15,
      ),
    ];
  }
}
