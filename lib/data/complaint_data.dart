import '../models/complaint.dart';

abstract final class ComplaintData {
  static List<PropertyComplaint> sampleComplaints() {
    final baseDate = DateTime(2026, 12, 28);

    return [
      PropertyComplaint(
        id: 'cmp_tap_leak',
        title: 'Washbasin tap leaking',
        description:
            'Continuous slow drip from the cold water tap inside the main bathroom.',
        category: ComplaintCategory.plumbing,
        priority: ComplaintPriority.high,
        status: ComplaintStatus.open,
        location: 'Bathroom',
        createdAt: baseDate,
        updatedAt: baseDate,
        notes: [
          ComplaintNote(
            id: 'note_1',
            author: 'Tenant',
            text: 'Reported with photo reference from move-in inspection.',
            createdAt: baseDate,
          ),
        ],
      ),
      PropertyComplaint(
        id: 'cmp_kitchen_hinge',
        title: 'Loose overhead cabinet hinge',
        description:
            'Top-left kitchen cabinet door tilts slightly when opened.',
        category: ComplaintCategory.structural,
        priority: ComplaintPriority.medium,
        status: ComplaintStatus.inProgress,
        location: 'Kitchen',
        createdAt: baseDate.subtract(const Duration(days: 3)),
        updatedAt: baseDate.subtract(const Duration(days: 1)),
        notes: [
          ComplaintNote(
            id: 'note_2',
            author: 'Landlord',
            text: 'Carpenter scheduled for tomorrow morning.',
            createdAt: baseDate.subtract(const Duration(days: 1)),
          ),
        ],
      ),
      PropertyComplaint(
        id: 'cmp_balcony_light',
        title: 'Balcony LED bulb flickering',
        description: 'Exterior light fixture flickers after sunset.',
        category: ComplaintCategory.electrical,
        priority: ComplaintPriority.low,
        status: ComplaintStatus.resolved,
        location: 'Balcony',
        createdAt: baseDate.subtract(const Duration(days: 7)),
        updatedAt: baseDate.subtract(const Duration(days: 4)),
        notes: [
          ComplaintNote(
            id: 'note_3',
            author: 'Electrician',
            text: 'Replaced driver unit and tested fixture.',
            createdAt: baseDate.subtract(const Duration(days: 4)),
          ),
        ],
      ),
    ];
  }
}
