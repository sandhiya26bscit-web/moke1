import '../models/rental_agreement.dart';

abstract final class RentalAgreementData {
  static const RentalAgreementContent content = RentalAgreementContent(
    title: 'Rental Agreement',
    subtitle: 'Essential clauses, duties, tenure terms, and document checklist.',
    durationInfo: AgreementDurationInfo(
      standardTerm: '11 months (residential) / 12–36 months (long-term)',
      lockInPeriod: '3 to 6 months minimum stay',
      noticePeriod: '1 month written notice by either party',
      escalationRate: '5% to 10% annually upon renewal',
      renewalPolicy:
          'Renewable by mutual written consent at least 30 days before expiry. Any revised rent or terms should be documented in a fresh agreement or signed addendum.',
      earlyTerminationSummary:
          'Ending the tenancy before the lock-in period expires may forfeit part or all of the deposit, unless both parties agree in writing or a valid breach occurs.',
      holdoverPolicy:
          'Staying past the agreement end date without renewal typically converts occupancy to a month-to-month holdover subject to landlord consent and agreed daily/monthly charges.',
    ),
    importantClauses: [
      AgreementItem(
        id: 'clause_rent_payment',
        title: 'Rent & Payment Schedule',
        summary: 'Monthly rent amount, due date, payment mode, and late fee rules.',
        details:
            'Clearly state the exact monthly rent, the day of the month it is due, accepted payment methods (bank transfer, UPI, check), and any grace period or late payment fee.',
        category: AgreementCategory.importantClauses,
        keyPoints: [
          'Specify exact rent amount and currency',
          'Include monthly due date and grace period',
          'State whether maintenance charges are included or separate',
          'Mandate written or digital rent receipts',
        ],
      ),
      AgreementItem(
        id: 'clause_security_deposit',
        title: 'Security Deposit & Refund',
        summary: 'Deposit amount, permitted deductions, and refund timeline.',
        details:
            'Document the refundable security deposit paid upfront, what deductions are allowed (unpaid rent, utility arrears, documented damage beyond normal wear and tear), and the exact deadline for refund after handover.',
        category: AgreementCategory.importantClauses,
        keyPoints: [
          'Record exact deposit amount and receipt reference',
          'Distinguish normal wear and tear from chargeable damage',
          'Set a refund window (commonly 15–30 days after move-out)',
          'List itemized deductions in writing before withholding funds',
        ],
      ),
      AgreementItem(
        id: 'clause_maintenance',
        title: 'Maintenance & Repairs',
        summary: 'Who pays for minor upkeep versus major structural repairs.',
        details:
            'Clarify repair thresholds so minor consumables (bulbs, tap washers, routine cleaning) fall under the tenant while structural, electrical backbone, plumbing, and major appliance failures remain the landlord responsibility.',
        category: AgreementCategory.importantClauses,
        keyPoints: [
          'Define a cost threshold separating minor and major repairs',
          'State landlord response timelines for urgent safety repairs',
          'Document responsibility for society or HOA dues',
        ],
      ),
      AgreementItem(
        id: 'clause_subletting',
        title: 'Permitted Use & Subletting',
        summary: 'Residential-only use, authorized occupants, and sublease limits.',
        details:
            'Confirm whether the premises may only be used for residential purposes, list authorized occupants, and state that subletting, commercial operations, or unauthorized long-term guests require prior written approval.',
        category: AgreementCategory.importantClauses,
        keyPoints: [
          'Restrict unauthorized commercial or illegal activity',
          'Require written approval before subletting or room-sharing',
          'Clarify pet policies and guest stay limits',
        ],
      ),
      AgreementItem(
        id: 'clause_entry_privacy',
        title: 'Landlord Entry & Privacy',
        summary: 'Advance notice requirements for inspections and repairs.',
        details:
            'Protect the tenant right to quiet enjoyment by specifying minimum advance notice (typically 24 hours) for non-emergency inspections, maintenance visits, or prospective tenant viewings.',
        category: AgreementCategory.importantClauses,
        keyPoints: [
          'Require 24 hours advance notice for routine visits',
          'Restrict visits to reasonable daytime hours',
          'Allow immediate entry only for genuine emergencies',
        ],
      ),
      AgreementItem(
        id: 'clause_dispute_eviction',
        title: 'Termination & Dispute Resolution',
        summary: 'Breach remedies, eviction notice, and legal jurisdiction.',
        details:
            'Outline valid grounds for termination (non-payment, serious breach, property damage), the cure period offered to resolve issues, and the preferred dispute resolution path (mediation, arbitration, or local courts).',
        category: AgreementCategory.importantClauses,
        keyPoints: [
          'Include a written cure period for remediable breaches',
          'State exact jurisdiction and governing local tenancy law',
          'Outline peaceful handover and key return procedure',
        ],
      ),
    ],
    tenantResponsibilities: [
      AgreementItem(
        id: 'duty_rent_utilities',
        title: 'Timely Rent & Utility Payments',
        summary: 'Pay rent, electricity, water, gas, and internet on time.',
        details:
            'The tenant must pay agreed rent on or before the due date and settle metered utility bills and service subscriptions assigned to them without accumulating arrears.',
        category: AgreementCategory.tenantResponsibilities,
        keyPoints: [
          'Keep digital records of all rent and utility transfers',
          'Report meter discrepancies promptly',
          'Clear final utility bills before vacating',
        ],
      ),
      AgreementItem(
        id: 'duty_property_care',
        title: 'Property Care & Cleanliness',
        summary: 'Keep the premises clean, sanitary, and reasonably maintained.',
        details:
            'Maintain hygienic living conditions, prevent dampness or pest infestations, handle appliances as instructed, and immediately notify the landlord about leaks, cracks, or safety hazards.',
        category: AgreementCategory.tenantResponsibilities,
        keyPoints: [
          'Report plumbing leaks and electrical faults immediately',
          'Avoid overloading power outlets or blocking drains',
          'Handle minor routine upkeep promptly',
        ],
      ),
      AgreementItem(
        id: 'duty_alterations',
        title: 'No Unauthorized Alterations',
        summary: 'Seek written consent before drilling, painting, or remodeling.',
        details:
            'Do not make structural modifications, change locks without providing spare keys (unless legally permitted), repaint walls in non-standard colors, or install permanent fixtures without landlord approval.',
        category: AgreementCategory.tenantResponsibilities,
        keyPoints: [
          'Request written approval for wall mounting or painting',
          'Return locks and security hardware intact on exit',
          'Avoid removing landlord-owned fittings or furniture',
        ],
      ),
      AgreementItem(
        id: 'duty_rules_conduct',
        title: 'House Rules & Quiet Enjoyment',
        summary: 'Respect building rules, parking slots, and neighbor privacy.',
        details:
            'Comply with apartment association bylaws, waste disposal guidelines, designated parking rules, and noise limits so neighbors experience a peaceful community environment.',
        category: AgreementCategory.tenantResponsibilities,
        keyPoints: [
          'Observe quiet hours set by the building association',
          'Follow waste segregation and common-area rules',
          'Ensure guests follow the same house guidelines',
        ],
      ),
      AgreementItem(
        id: 'duty_move_out',
        title: 'Move-Out Condition & Handover',
        summary: 'Return keys, settle dues, and vacate in clean condition.',
        details:
            'At lease end, remove all personal belongings, clean the unit, participate in the joint move-out inspection against the move-in checklist, and hand back every set of keys and access cards.',
        category: AgreementCategory.tenantResponsibilities,
        keyPoints: [
          'Compare final condition with signed move-in photos',
          'Return all keys, remotes, and building passes',
          'Provide a forwarding address for deposit refund',
        ],
      ),
    ],
    durationTerms: [
      AgreementItem(
        id: 'duration_standard',
        title: 'Standard 11-Month Term',
        summary: 'Common residential duration with simpler execution requirements.',
        details:
            'An 11-month agreement is widely used for residential leases to keep execution straightforward while offering flexibility to review terms before renewal. Longer terms of 12 months or more typically require formal registration depending on local law.',
        category: AgreementCategory.durationAndRenewal,
        keyPoints: [
          'Record exact start date and end date',
          'Verify local registration rules for leases of 12+ months',
          'Note move-in handover date if different from lease start',
        ],
      ),
      AgreementItem(
        id: 'duration_lock_in',
        title: 'Lock-In Period',
        summary: 'Minimum commitment window preventing early penalty-free exit.',
        details:
            'A lock-in period protects both landlord and tenant against sudden early termination. Confirm whether the lock-in applies equally to both sides and what remedies apply in genuine hardship cases.',
        category: AgreementCategory.durationAndRenewal,
        keyPoints: [
          'Typically ranges from 3 to 6 months',
          'Applies symmetrically to landlord and tenant where possible',
          'Clearly state financial consequences of early exit',
        ],
      ),
      AgreementItem(
        id: 'duration_notice',
        title: 'Notice Period & Renewal',
        summary: 'Advance written notice required to vacate or renegotiate.',
        details:
            'Either party must send written notice (email or signed letter) within the agreed window—commonly 30 days—before terminating the tenancy or proposing updated rent and renewal terms.',
        category: AgreementCategory.durationAndRenewal,
        keyPoints: [
          'Use written communication with delivery timestamp',
          'Confirm annual escalation percentage before renewal',
          'Execute a signed renewal addendum or fresh contract',
        ],
      ),
      AgreementItem(
        id: 'duration_early_exit',
        title: 'Early Termination Exceptions',
        summary: 'Documented exit paths for breach or force majeure events.',
        details:
            'Include clear terms for breaking the lease early if the property becomes uninhabitable, essential services fail persistently, or either party commits a material breach after failing to cure it.',
        category: AgreementCategory.durationAndRenewal,
        isMandatory: false,
        keyPoints: [
          'Define force majeure and habitability standards',
          'Specify whether pro-rated rent applies on early exit',
          'Document mutual waiver option if a replacement tenant is found',
        ],
      ),
    ],
    requiredDocuments: [
      AgreementItem(
        id: 'doc_signed_agreement',
        title: 'Signed Agreement & Stamp Paper',
        summary: 'Executed agreement signed by landlord, tenant, and two witnesses.',
        details:
            'Execute the final rental agreement on appropriately valued stamp paper (or e-stamp) where applicable, signed on every page by both parties along with two independent witnesses.',
        category: AgreementCategory.documentation,
        keyPoints: [
          'Include full legal names and current addresses',
          'Keep one signed original copy for each party',
          'Register with the local authority if tenure meets legal threshold',
        ],
      ),
      AgreementItem(
        id: 'doc_id_proof',
        title: 'Government Photo ID Proof',
        summary: 'Valid ID copies for both tenant and landlord.',
        details:
            'Exchange self-attested copies of government-issued photo identification (such as passport, driver license, or national ID) to verify identity and legal authority to contract.',
        category: AgreementCategory.documentation,
        keyPoints: [
          'Verify IDs match the names written in the agreement',
          'Collect ID proof for all adult co-tenants',
          'Keep copies stored securely to protect privacy',
        ],
      ),
      AgreementItem(
        id: 'doc_address_proof',
        title: 'Permanent Address & Ownership Proof',
        summary: 'Tenant permanent address and landlord title/tax proof.',
        details:
            'Tenants share permanent address proof and landlords provide ownership verification (utility bill, property tax receipt, or sale deed summary) to confirm authority to lease the property.',
        category: AgreementCategory.documentation,
        keyPoints: [
          'Confirm the landlord is the legal owner or authorized agent',
          'Attach power-of-attorney copy if signed by a representative',
        ],
      ),
      AgreementItem(
        id: 'doc_photos',
        title: 'Passport Photographs',
        summary: 'Recent passport-size photos of landlord and tenants.',
        details:
            'Attach recent passport-size photographs of the tenant(s) and landlord to the agreement or verification pack as required by local registration or building association offices.',
        category: AgreementCategory.documentation,
        keyPoints: [
          'Usually 2 photographs per signatory',
          'Match digital photos if using e-registration portals',
        ],
      ),
      AgreementItem(
        id: 'doc_police_verification',
        title: 'Police Verification Form',
        summary: 'Local tenant verification submission required in many cities.',
        details:
            'Submit the tenant verification form online or at the local police station shortly after move-in, keeping the stamped acknowledgment receipt with the agreement records.',
        category: AgreementCategory.documentation,
        isMandatory: false,
        keyPoints: [
          'Complete promptly after signing or move-in',
          'Save the online reference number or stamped copy',
        ],
      ),
      AgreementItem(
        id: 'doc_inventory_checklist',
        title: 'Move-In Inventory & Condition Photos',
        summary: 'Signed list of fixtures, appliances, keys, and meter readings.',
        details:
            'Attach a dated checklist covering furniture, appliances, wall/floor condition, key counts, and opening utility meter readings, backed by timestamped photos shared between both parties.',
        category: AgreementCategory.documentation,
        keyPoints: [
          'Record opening electricity, water, and gas meter values',
          'Note existing scratches, stains, or faults before move-in',
          'Get both landlord and tenant initials on the inventory list',
        ],
      ),
      AgreementItem(
        id: 'doc_payment_receipts',
        title: 'Deposit & Rent Payment Receipts',
        summary: 'Written acknowledgment of security deposit and monthly rent.',
        details:
            'Retain receipts showing transaction references, dates, and periods covered for the security deposit and every monthly rent installment. Include landlord tax details if required for tax claims.',
        category: AgreementCategory.documentation,
        keyPoints: [
          'Record bank/UPI transaction ID on each receipt',
          'Request landlord tax ID if claiming housing allowance exemptions',
        ],
      ),
    ],
    disclaimer:
        'Informational guide only — not formal legal advice. Verify stamp duty, registration, and tenancy rules under your local jurisdiction.',
  );
}
