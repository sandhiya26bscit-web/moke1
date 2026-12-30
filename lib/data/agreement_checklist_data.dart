import '../models/agreement_checklist.dart';

abstract final class AgreementChecklistData {
  static List<ChecklistItem> defaultItems() {
    return const [
      // Document Verification
      ChecklistItem(
        id: 'chk_doc_id',
        title: 'Verify landlord & tenant photo IDs',
        description:
            'Cross-check government ID names and numbers against the draft agreement.',
        section: ChecklistSection.documentVerification,
      ),
      ChecklistItem(
        id: 'chk_doc_ownership',
        title: 'Confirm ownership or authorization proof',
        description:
            'Review property tax receipt, utility bill, or signed power of attorney.',
        section: ChecklistSection.documentVerification,
      ),
      ChecklistItem(
        id: 'chk_doc_inventory',
        title: 'Attach move-in inventory & meter readings',
        description:
            'Document fixtures, appliances, opening meter values, and condition photos.',
        section: ChecklistSection.documentVerification,
      ),
      ChecklistItem(
        id: 'chk_doc_police',
        title: 'Prepare police verification form',
        description:
            'Confirm whether local tenant verification submission is required.',
        section: ChecklistSection.documentVerification,
        isRequired: false,
      ),

      // Payment Conditions
      ChecklistItem(
        id: 'chk_pay_rent',
        title: 'Confirm monthly rent & due date',
        description:
            'Verify exact amount, accepted payment mode, and grace period.',
        section: ChecklistSection.paymentConditions,
      ),
      ChecklistItem(
        id: 'chk_pay_deposit',
        title: 'Verify security deposit & refund terms',
        description:
            'Confirm deposit amount, permitted deductions, and refund timeline.',
        section: ChecklistSection.paymentConditions,
      ),
      ChecklistItem(
        id: 'chk_pay_utilities',
        title: 'Clarify utility & maintenance dues',
        description:
            'Specify who pays electricity, water, gas, internet, and HOA charges.',
        section: ChecklistSection.paymentConditions,
      ),
      ChecklistItem(
        id: 'chk_pay_receipts',
        title: 'Confirm late fees & receipt requirement',
        description:
            'Ensure written/digital receipts are provided for every payment.',
        section: ChecklistSection.paymentConditions,
      ),

      // Important Clauses
      ChecklistItem(
        id: 'chk_cls_lockin',
        title: 'Check lock-in & notice period clauses',
        description:
            'Ensure notice duration and early exit penalties apply fairly.',
        section: ChecklistSection.importantClauses,
      ),
      ChecklistItem(
        id: 'chk_cls_repairs',
        title: 'Review maintenance & repair limits',
        description:
            'Clearly separate minor tenant upkeep from major landlord repairs.',
        section: ChecklistSection.importantClauses,
      ),
      ChecklistItem(
        id: 'chk_cls_sublet',
        title: 'Verify occupancy & subletting rules',
        description:
            'List authorized occupants and rules for guests, pets, or subleasing.',
        section: ChecklistSection.importantClauses,
      ),
      ChecklistItem(
        id: 'chk_cls_privacy',
        title: 'Confirm landlord entry notice requirement',
        description:
            'Verify advance notice (typically 24 hours) for non-emergency visits.',
        section: ChecklistSection.importantClauses,
      ),

      // Signatures
      ChecklistItem(
        id: 'chk_sig_stamp',
        title: 'Execute on required stamp paper',
        description:
            'Verify applicable stamp duty value or e-stamp certificate.',
        section: ChecklistSection.signatures,
      ),
      ChecklistItem(
        id: 'chk_sig_parties',
        title: 'Landlord & tenant sign every page',
        description:
            'Both parties initial all pages and sign the final execution block.',
        section: ChecklistSection.signatures,
      ),
      ChecklistItem(
        id: 'chk_sig_witnesses',
        title: 'Collect two witness signatures & copies',
        description:
            'Ensure witnesses sign with full names and each party keeps an original.',
        section: ChecklistSection.signatures,
      ),

      // Renewal Details
      ChecklistItem(
        id: 'chk_ren_dates',
        title: 'Confirm start date & expiry date',
        description:
            'Double-check exact tenure duration (e.g., 11 months) and handover date.',
        section: ChecklistSection.renewalDetails,
      ),
      ChecklistItem(
        id: 'chk_ren_escalation',
        title: 'Verify annual rent escalation rate',
        description:
            'Record agreed percentage cap for rent revisions on renewal.',
        section: ChecklistSection.renewalDetails,
      ),
      ChecklistItem(
        id: 'chk_ren_addendum',
        title: 'Document renewal notice & addendum process',
        description:
            'Specify how many days before expiry renewal terms must be confirmed.',
        section: ChecklistSection.renewalDetails,
        isRequired: false,
      ),
    ];
  }
}
