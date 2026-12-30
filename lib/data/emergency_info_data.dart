import '../models/emergency_info.dart';

abstract final class EmergencyInfoData {
  static const TenantEmergencyInfo defaultInfo = TenantEmergencyInfo(
    propertyAddress:
        'Green Meadow Apartment 4B, 12th Main Road, Indiranagar, Bengaluru 560038',
    contacts: [
      EmergencyContact(
        id: 'cnt_emergency_helpline',
        name: 'National Emergency Helpline',
        role: 'Police / Fire / Ambulance',
        phone: '112',
        availability: '24x7',
        isCritical: true,
      ),
      EmergencyContact(
        id: 'cnt_building_security',
        name: 'Main Gate Security Desk',
        role: 'Building Security & Intercom',
        phone: '+91 98450 11223',
        availability: '24x7',
        isCritical: true,
      ),
      EmergencyContact(
        id: 'cnt_landlord',
        name: 'Suresh Menon',
        role: 'Landlord / Property Owner',
        phone: '+91 98450 44556',
        availability: '8:00 AM – 10:00 PM',
      ),
      EmergencyContact(
        id: 'cnt_plumber_elec',
        name: 'Ravi Kumar (Maintenance)',
        role: 'On-Call Plumber & Electrician',
        phone: '+91 98450 77889',
        availability: '7:00 AM – 9:00 PM',
      ),
    ],
    propertyDetails: [
      PropertySafetyDetail(
        id: 'prop_water_valve',
        label: 'Main Water Shutoff Valve',
        value: 'Utility balcony left corner (blue lever)',
        notes: 'Turn clockwise 90° to stop water supply during pipe leaks.',
      ),
      PropertySafetyDetail(
        id: 'prop_breaker_panel',
        label: 'Electrical Breaker Panel (MCB)',
        value: 'Inside foyer wall cabinet beside main door',
        notes: 'Labeled switches for AC, geyser, kitchen, and lighting.',
      ),
      PropertySafetyDetail(
        id: 'prop_gas_valve',
        label: 'Piped Gas Isolation Valve',
        value: 'Below kitchen sink, yellow shutoff handle',
        notes: 'Keep perpendicular to pipe when closed.',
      ),
      PropertySafetyDetail(
        id: 'prop_fire_ext',
        label: 'Nearest Fire Extinguisher',
        value: '4th Floor lift lobby, right side wall',
        notes: 'ABC dry chemical extinguisher (inspected Dec 2026).',
      ),
    ],
    safetyProcedures: [
      SafetyProcedure(
        id: 'proc_gas_leak',
        title: 'Gas Leak Response',
        summary: 'Immediate steps if you smell gas or hear hissing.',
        steps: [
          'Do not switch on or off any electrical lights or appliances.',
          'Turn the yellow gas isolation valve perpendicular to shut off supply.',
          'Open all windows and balcony doors for cross-ventilation.',
          'Evacuate the apartment and call building security and gas emergency support.',
        ],
      ),
      SafetyProcedure(
        id: 'proc_fire',
        title: 'Fire & Smoke Evacuation',
        summary: 'Safe exit protocol using stairwells.',
        steps: [
          'Activate the nearest corridor fire alarm call point.',
          'Use the stairwell — never use elevators during a fire alarm.',
          'Stay low if smoke is present and feel doors for heat before opening.',
          'Assemble at the ground-floor front lawn and report to security.',
        ],
      ),
      SafetyProcedure(
        id: 'proc_water_leak',
        title: 'Burst Pipe or Water Leak',
        summary: 'Contain flooding and protect electrical outlets.',
        steps: [
          'Shut off the main water valve in the utility balcony immediately.',
          'Switch off nearby floor-level power sockets from the MCB panel.',
          'Capture photos of the leak and notify the landlord and plumber.',
        ],
      ),
    ],
    supportResources: [
      SupportResource(
        id: 'res_rwa',
        title: 'Green Meadow Residents Association',
        category: 'Building Helpdesk',
        contactOrReference: 'helpdesk@greenmeadow-rwa.example',
        description:
            'Common-area maintenance, lift issues, parking passes, and move-in permits.',
      ),
      SupportResource(
        id: 'res_power',
        title: 'BESCOM Power Helpline',
        category: 'Municipal Utility',
        contactOrReference: '1912',
        description:
            'Report neighborhood power outages, transformer faults, or meter emergencies.',
      ),
      SupportResource(
        id: 'res_hospital',
        title: 'Manipal Emergency Care (1.8 km)',
        category: 'Medical Support',
        contactOrReference: '+91 80 2502 4444',
        description:
            '24x7 emergency trauma & ambulance desk closest to the property.',
      ),
    ],
  );
}
