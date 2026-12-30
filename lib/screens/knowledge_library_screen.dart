import 'package:material_ui/material_ui.dart';

import '../data/knowledge_library_data.dart';
import '../models/knowledge_library.dart';
import '../models/recent_topic.dart';
import '../theme/app_theme.dart';
import 'learning_recommendations_screen.dart';

class KnowledgeLibraryScreen extends StatefulWidget {
  const KnowledgeLibraryScreen({
    super.key,
    this.entries = KnowledgeLibraryData.entries,
    this.recentTopicsController,
    this.initialExpandedId,
  });

  final List<KnowledgeEntry> entries;
  final RecentTopicsController? recentTopicsController;
  final String? initialExpandedId;

  @override
  State<KnowledgeLibraryScreen> createState() => _KnowledgeLibraryScreenState();
}

class _KnowledgeLibraryScreenState extends State<KnowledgeLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _expandedIds = {};
  KnowledgeEntryType? _selectedType;

  @override
  void initState() {
    super.initState();
    if (widget.initialExpandedId != null) {
      _expandedIds.add(widget.initialExpandedId!);
    } else if (widget.entries.isNotEmpty) {
      _expandedIds.add(widget.entries.first.id);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleExpanded(KnowledgeEntry entry) {
    final willExpand = !_expandedIds.contains(entry.id);
    setState(() {
      if (willExpand) {
        _expandedIds.add(entry.id);
      } else {
        _expandedIds.remove(entry.id);
      }
    });
    if (willExpand) {
      widget.recentTopicsController?.recordView(
        id: entry.id,
        title: entry.title,
        subtitle: entry.summary,
        sourceType: TopicSourceType.knowledgeLibrary,
      );
    }
  }

  Color _badgeBg(KnowledgeEntryType type) {
    switch (type) {
      case KnowledgeEntryType.faq:
        return AgreementColors.primarySoft;
      case KnowledgeEntryType.practicalExample:
        return AgreementColors.accentSoft;
      case KnowledgeEntryType.glossary:
        return AgreementColors.warningBg;
      case KnowledgeEntryType.explanation:
        return const Color(0xFFEDE7F6);
    }
  }

  Color _badgeFg(KnowledgeEntryType type) {
    switch (type) {
      case KnowledgeEntryType.faq:
        return AgreementColors.primary;
      case KnowledgeEntryType.practicalExample:
        return AgreementColors.accent;
      case KnowledgeEntryType.glossary:
        return AgreementColors.warningText;
      case KnowledgeEntryType.explanation:
        return const Color(0xFF512DA8);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.entries.filterEntries(
      query: _searchController.text,
      type: _selectedType,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Knowledge Library'),
        actions: [
          IconButton(
            key: const Key('open_recommendations_button'),
            tooltip: 'Recommended Learning',
            icon: const Icon(Icons.auto_awesome_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LearningRecommendationsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: KnowledgeEntryType.values.map((type) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _badgeBg(type),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${widget.entries.countByType(type)} ${type.label}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _badgeFg(type),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('knowledge_search_field'),
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search FAQs, examples, glossary, or guides...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('knowledge_search_clear'),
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
                  key: const Key('knowledge_filter_all'),
                  label: const Text('All'),
                  selected: _selectedType == null,
                  onSelected: (_) => setState(() => _selectedType = null),
                ),
                const SizedBox(width: 8),
                for (final type in KnowledgeEntryType.values) ...[
                  FilterChip(
                    key: Key('knowledge_filter_${type.name}'),
                    label: Text(type.label),
                    selected: _selectedType == type,
                    onSelected: (_) => setState(() => _selectedType = type),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    'No knowledge entries match your search.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else
            for (final entry in filtered) ...[
              _KnowledgeEntryCard(
                entry: entry,
                isExpanded: _expandedIds.contains(entry.id),
                badgeBg: _badgeBg(entry.type),
                badgeFg: _badgeFg(entry.type),
                onTap: () => _toggleExpanded(entry),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _KnowledgeEntryCard extends StatelessWidget {
  const _KnowledgeEntryCard({
    required this.entry,
    required this.isExpanded,
    required this.badgeBg,
    required this.badgeFg,
    required this.onTap,
  });

  final KnowledgeEntry entry;
  final bool isExpanded;
  final Color badgeBg;
  final Color badgeFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        key: Key('knowledge_card_${entry.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            entry.type.badgeLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: badgeFg,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entry.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AgreementColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          entry.summary,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AgreementColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AgreementColors.primary,
                  ),
                ],
              ),
              if (isExpanded) ...[
                const Divider(height: 20, color: AgreementColors.border),
                Text(
                  entry.explanation,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AgreementColors.textPrimary,
                  ),
                ),
                if (entry.practicalTip.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AgreementColors.accentSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_outline,
                          size: 16,
                          color: AgreementColors.accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.practicalTip,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AgreementColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (entry.tags.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: entry.tags
                        .map(
                          (tag) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AgreementColors.background,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AgreementColors.border),
                            ),
                            child: Text(
                              '#$tag',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AgreementColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
