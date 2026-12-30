import '../models/knowledge_library.dart';

abstract final class KnowledgeLibraryData {
  static const List<KnowledgeEntry> entries = [
    // FAQs
    KnowledgeEntry(
      id: 'faq_deposit_refund',
      type: KnowledgeEntryType.faq,
      title: 'When must the landlord refund my security deposit?',
      summary: 'Standard refund timelines and how itemized deductions work.',
      explanation:
          'Most residential agreements specify a 15 to 30 day refund window after key handover and joint move-out inspection. Any deduction for unpaid utility bills or repairable damage should be backed by bills or photos.',
      practicalTip:
          'Request a written move-out acknowledgment signed by both parties on handover day.',
      tags: ['deposit', 'refund', 'move-out'],
    ),
    KnowledgeEntry(
      id: 'faq_notice_period',
      type: KnowledgeEntryType.faq,
      title: 'Can I serve notice during the lock-in period?',
      summary: 'How lock-in restrictions interact with standard notice clauses.',
      explanation:
          'During a lock-in period, neither party can usually terminate without penalty unless a material breach occurs. You may still send notice in the final month of the lock-in so your exit aligns with the lock-in end date.',
      practicalTip:
          'Check whether your agreement allows early release if you help find a replacement tenant.',
      tags: ['lock-in', 'notice', 'termination'],
    ),

    // Practical Tenant Examples
    KnowledgeEntry(
      id: 'ex_wear_and_tear',
      type: KnowledgeEntryType.practicalExample,
      title: 'Example: Normal Wear & Tear vs. Chargeable Damage',
      summary: 'Real-world comparison to avoid unfair deposit deductions.',
      explanation:
          'Faded wall paint after 2 years, loose door hinges from daily use, or minor carpet flattening are normal wear and tear (landlord responsibility). A cracked bathroom mirror, large burn mark, or broken cabinet door is chargeable damage.',
      practicalTip:
          'Compare move-out photos side-by-side against your signed move-in inspection report.',
      tags: ['wear and tear', 'damage', 'inspection'],
    ),
    KnowledgeEntry(
      id: 'ex_rent_receipt_hra',
      type: KnowledgeEntryType.practicalExample,
      title: 'Example: Keeping Monthly Rent & Utility Proof',
      summary: 'How a tenant avoided a disputed arrears claim at lease end.',
      explanation:
          'By paying via bank transfer with clear monthly remarks (e.g., "Rent Dec 2026 - Apt 4B") and storing digital receipts alongside final electricity meter photos, the tenant settled move-out dues in 48 hours without disputes.',
      practicalTip:
          'Always photograph utility meters on both move-in and move-out days.',
      tags: ['receipts', 'rent', 'utilities'],
    ),

    // Glossary Terms
    KnowledgeEntry(
      id: 'gls_lock_in',
      type: KnowledgeEntryType.glossary,
      title: 'Lock-In Period',
      summary: 'Minimum guaranteed tenancy duration before penalty-free exit.',
      explanation:
          'A contractual window (commonly 3 to 6 months) during which neither landlord nor tenant can terminate the lease without facing agreed compensation or forfeiting notice/deposit terms.',
      tags: ['glossary', 'tenure', 'contract'],
    ),
    KnowledgeEntry(
      id: 'gls_holdover',
      type: KnowledgeEntryType.glossary,
      title: 'Holdover Tenancy',
      summary: 'Continuing occupancy after the fixed lease end date.',
      explanation:
          'Occurs when a tenant remains in the property after the agreement expires without signing a formal renewal. Unless agreed in writing, holdover clauses may trigger higher monthly or daily charges.',
      tags: ['glossary', 'renewal', 'expiry'],
    ),
    KnowledgeEntry(
      id: 'gls_quiet_enjoyment',
      type: KnowledgeEntryType.glossary,
      title: 'Quiet Enjoyment',
      summary: 'Tenant right to undisturbed use of the rented home.',
      explanation:
          'A core tenancy principle protecting your privacy and possession. Landlords must give agreed advance notice (typically 24 hours) before non-emergency visits or repairs.',
      tags: ['glossary', 'privacy', 'rights'],
    ),

    // Educational Explanations
    KnowledgeEntry(
      id: 'exp_11_month_lease',
      type: KnowledgeEntryType.explanation,
      title: 'Why Many Residential Agreements Use 11 Months',
      summary: 'Understanding stamp duty, registration, and renewal flexibility.',
      explanation:
          'In many jurisdictions, leases of 12 months or longer require mandatory formal sub-registrar registration and higher stamp duty. An 11-month term keeps execution faster and allows both parties to review rent escalation before renewing.',
      practicalTip:
          'If you plan to stay 2+ years, negotiate an explicit renewal escalation cap upfront.',
      tags: ['11 months', 'registration', 'escalation'],
    ),
    KnowledgeEntry(
      id: 'exp_repair_thresholds',
      type: KnowledgeEntryType.explanation,
      title: 'How Minor vs. Major Repair Clauses Work',
      summary: 'Dividing day-to-day upkeep from structural maintenance.',
      explanation:
          'Clear agreements define a cost cap (for example, ₹1,000 per incident) for minor consumables like tap washers, bulbs, and drain cleaning, while structural leaks, wiring faults, and major appliance failures stay with the landlord.',
      practicalTip:
          'Report hidden leaks immediately so minor plumbing issues do not turn into structural dampness.',
      tags: ['repairs', 'maintenance', 'clauses'],
    ),
  ];
}
