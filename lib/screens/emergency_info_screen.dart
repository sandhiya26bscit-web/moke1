import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/emergency_info_data.dart';
import '../models/emergency_info.dart';
import '../theme/app_theme.dart';

class EmergencyInfoScreen extends StatefulWidget {
  const EmergencyInfoScreen({
    super.key,
    this.info = EmergencyInfoData.defaultInfo,
  });

  final TenantEmergencyInfo info;

  @override
  State<EmergencyInfoScreen> createState() => _EmergencyInfoScreenState();
}

class _EmergencyInfoScreenState extends State<EmergencyInfoScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _expandedProcedureIds = {};
  EmergencySectionFilter? _selectedSection;

  @override
  void initState() {
    super.initState();
    if (widget.info.safetyProcedures.isNotEmpty) {
      _expandedProcedureIds.add(widget.info.safetyProcedures.first.id);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesQuery(List<String> fields) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return true;
    return fields.any((f) => f.toLowerCase().contains(query));
  }

  bool _showSection(EmergencySectionFilter section) {
    return _selectedSection == null || _selectedSection == section;
  }

  Future<void> _copyText(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied: $value'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final contacts = info.contacts
        .where((c) => _matchesQuery([c.name, c.role, c.phone]))
        .toList();
    final propertyDetails = info.propertyDetails
        .where((d) => _matchesQuery([d.label, d.value, d.notes]))
        .toList();
    final procedures = info.safetyProcedures
        .where((p) => _matchesQuery([p.title, p.summary, ...p.steps]))
        .toList();
    final resources = info.supportResources
        .where(
          (r) => _matchesQuery(
            [r.title, r.category, r.contactOrReference, r.description],
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Information'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFFFCE8E6),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: Color(0xFFB3261E),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Property Address (for responders)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB3261E),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          info.propertyAddress,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AgreementColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('emergency_search_field'),
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search contacts, shutoff valves, safety steps...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('emergency_search_clear'),
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  key: const Key('emergency_filter_all'),
                  label: const Text('All'),
                  selected: _selectedSection == null,
                  onSelected: (_) => setState(() => _selectedSection = null),
                ),
                const SizedBox(width: 8),
                for (final section in EmergencySectionFilter.values) ...[
                  FilterChip(
                    key: Key('emergency_filter_${section.name}'),
                    label: Text(section.label),
                    selected: _selectedSection == section,
                    onSelected: (_) =>
                        setState(() => _selectedSection = section),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_showSection(EmergencySectionFilter.contacts) &&
              contacts.isNotEmpty) ...[
            const _SectionTitle(
              title: 'Emergency Contacts',
              icon: Icons.phone_in_talk_outlined,
            ),
            const SizedBox(height: 8),
            for (final contact in contacts) ...[
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: contact.isCritical
                        ? const Color(0xFFFCE8E6)
                        : AgreementColors.primarySoft,
                    child: Icon(
                      Icons.call_outlined,
                      color: contact.isCritical
                          ? const Color(0xFFB3261E)
                          : AgreementColors.primary,
                      size: 20,
                    ),
                  ),
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(
                          contact.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AgreementColors.textPrimary,
                          ),
                        ),
                      ),
                      if (contact.isCritical) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFCE8E6),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Critical',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFB3261E),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    '${contact.role}\n${contact.phone} • ${contact.availability}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    key: Key('copy_contact_${contact.id}'),
                    tooltip: 'Copy phone number',
                    icon: const Icon(Icons.copy_outlined, size: 20),
                    onPressed: () => _copyText(contact.phone),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
          ],
          if (_showSection(EmergencySectionFilter.propertyInfo) &&
              propertyDetails.isNotEmpty) ...[
            const _SectionTitle(
              title: 'Important Property Information',
              icon: Icons.home_repair_service_outlined,
            ),
            const SizedBox(height: 8),
            for (final detail in propertyDetails) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.label,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detail.value,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      if (detail.notes.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          detail.notes,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AgreementColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
          ],
          if (_showSection(EmergencySectionFilter.safetyProcedures) &&
              procedures.isNotEmpty) ...[
            const _SectionTitle(
              title: 'Safety Procedures',
              icon: Icons.health_and_safety_outlined,
            ),
            const SizedBox(height: 8),
            for (final procedure in procedures) ...[
              Card(
                child: InkWell(
                  key: Key('procedure_tile_${procedure.id}'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    setState(() {
                      if (!_expandedProcedureIds.add(procedure.id)) {
                        _expandedProcedureIds.remove(procedure.id);
                      }
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    procedure.title,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AgreementColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    procedure.summary,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AgreementColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              _expandedProcedureIds.contains(procedure.id)
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              color: AgreementColors.primary,
                            ),
                          ],
                        ),
                        if (_expandedProcedureIds.contains(procedure.id)) ...[
                          const Divider(
                            height: 20,
                            color: AgreementColors.border,
                          ),
                          for (var i = 0; i < procedure.steps.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${i + 1}. ',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AgreementColors.primary,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      procedure.steps[i],
                                      style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.35,
                                        color: AgreementColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
          ],
          if (_showSection(EmergencySectionFilter.supportResources) &&
              resources.isNotEmpty) ...[
            const _SectionTitle(
              title: 'Support Resources',
              icon: Icons.support_outlined,
            ),
            const SizedBox(height: 8),
            for (final resource in resources) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              resource.title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AgreementColors.textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AgreementColors.primarySoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              resource.category,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AgreementColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        resource.contactOrReference,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        resource.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AgreementColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AgreementColors.primary),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AgreementColors.primary,
          ),
        ),
      ],
    );
  }
}
