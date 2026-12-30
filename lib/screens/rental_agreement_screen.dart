import 'package:material_ui/material_ui.dart';

import '../data/rental_agreement_data.dart';
import '../l10n/app_localizations.dart';
import '../models/recent_topic.dart';
import '../models/rental_agreement.dart';
import '../theme/app_theme.dart';
import '../widgets/agreement_clause_card.dart';
import '../widgets/document_checklist_tile.dart';
import '../widgets/duration_overview_card.dart';
import '../widgets/language_selector_button.dart';
import '../widgets/recently_viewed_section.dart';
import 'agreement_checklist_screen.dart';
import 'emergency_info_screen.dart';
import 'knowledge_library_screen.dart';
import 'privacy_security_screen.dart';
import 'property_comparison_screen.dart';

class RentalAgreementScreen extends StatefulWidget {
  const RentalAgreementScreen({
    super.key,
    this.content = RentalAgreementData.content,
    this.recentTopicsController,
  });

  final RentalAgreementContent content;
  final RecentTopicsController? recentTopicsController;

  @override
  State<RentalAgreementScreen> createState() => _RentalAgreementScreenState();
}

class _RentalAgreementScreenState extends State<RentalAgreementScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _expandedIds = {};
  final Set<String> _checkedDocIds = {};
  late final RecentTopicsController _recentTopicsController;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.recentTopicsController == null;
    _recentTopicsController =
        widget.recentTopicsController ?? RecentTopicsController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsController) {
      _recentTopicsController.dispose();
    }
    super.dispose();
  }

  List<AgreementItem> _filter(List<AgreementItem> items) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return items;

    return items.where((item) {
      return item.title.toLowerCase().contains(query) ||
          item.summary.toLowerCase().contains(query) ||
          item.details.toLowerCase().contains(query) ||
          item.keyPoints.any((p) => p.toLowerCase().contains(query));
    }).toList();
  }

  TopicSourceType _sourceTypeForCategory(AgreementCategory category) {
    switch (category) {
      case AgreementCategory.importantClauses:
        return TopicSourceType.agreementClause;
      case AgreementCategory.tenantResponsibilities:
        return TopicSourceType.tenantResponsibility;
      case AgreementCategory.durationAndRenewal:
        return TopicSourceType.durationTerm;
      case AgreementCategory.documentation:
        return TopicSourceType.documentation;
    }
  }

  void _toggleExpanded(AgreementItem item) {
    final willExpand = !_expandedIds.contains(item.id);
    setState(() {
      if (willExpand) {
        _expandedIds.add(item.id);
      } else {
        _expandedIds.remove(item.id);
      }
    });
    if (willExpand) {
      _recentTopicsController.recordView(
        id: item.id,
        title: item.title,
        subtitle: item.summary,
        sourceType: _sourceTypeForCategory(item.category),
      );
    }
  }

  void _openRecentTopic(BuildContext tabContext, RecentTopic topic) {
    if (topic.sourceType == TopicSourceType.knowledgeLibrary) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => KnowledgeLibraryScreen(
            recentTopicsController: _recentTopicsController,
            initialExpandedId: topic.id,
          ),
        ),
      );
      return;
    }

    final tabIndex = switch (topic.sourceType) {
      TopicSourceType.agreementClause => 0,
      TopicSourceType.tenantResponsibility => 1,
      TopicSourceType.durationTerm => 2,
      TopicSourceType.documentation => 3,
      TopicSourceType.knowledgeLibrary => 0,
    };
    DefaultTabController.maybeOf(tabContext)?.animateTo(tabIndex);
    setState(() {
      _expandedIds.add(topic.id);
    });
  }

  void _toggleDocChecked(String id, bool checked) {
    setState(() {
      if (checked) {
        _checkedDocIds.add(id);
      } else {
        _checkedDocIds.remove(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.content;
    final l10n = context.l10n;
    final totalDocs = content.requiredDocuments.length;
    final readyDocs = _checkedDocIds.length;
    final docProgress = totalDocs == 0 ? 0.0 : readyDocs / totalDocs;

    String categoryLabel(AgreementCategory category) {
      switch (category) {
        case AgreementCategory.importantClauses:
          return l10n.tabClauses;
        case AgreementCategory.tenantResponsibilities:
          return l10n.tabResponsibilities;
        case AgreementCategory.durationAndRenewal:
          return l10n.tabDuration;
        case AgreementCategory.documentation:
          return l10n.tabDocuments;
      }
    }

    return DefaultTabController(
      length: AgreementCategory.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.rentalAgreementTitle,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            const LanguageSelectorButton(),
            IconButton(
              key: const Key('open_privacy_security_button'),
              visualDensity: VisualDensity.compact,
              tooltip: 'App Lock & Privacy',
              icon: const Icon(Icons.lock_outline),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PrivacySecurityScreen(),
                  ),
                );
              },
            ),
            IconButton(
              key: const Key('open_knowledge_library_button'),
              visualDensity: VisualDensity.compact,
              tooltip: 'Knowledge Library',
              icon: const Icon(Icons.menu_book_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => KnowledgeLibraryScreen(
                      recentTopicsController: _recentTopicsController,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              key: const Key('open_emergency_info_button'),
              visualDensity: VisualDensity.compact,
              tooltip: 'Emergency Info',
              icon: const Icon(Icons.emergency_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const EmergencyInfoScreen(),
                  ),
                );
              },
            ),
            IconButton(
              key: const Key('open_property_comparison_button'),
              visualDensity: VisualDensity.compact,
              tooltip: 'Compare Properties',
              icon: const Icon(Icons.compare_arrows_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PropertyComparisonScreen(),
                  ),
                );
              },
            ),
            IconButton(
              key: const Key('open_checklist_button'),
              visualDensity: VisualDensity.compact,
              tooltip: 'Agreement Checklist',
              icon: const Icon(Icons.checklist_rtl_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RentalAgreementChecklistScreen(),
                  ),
                );
              },
            ),
          ],
          bottom: TabBar(
            isScrollable: false,
            tabs: AgreementCategory.values
                .map((category) => Tab(text: categoryLabel(category)))
                .toList(),
          ),
        ),
        body: Column(
          children: [
            Container(
              color: AgreementColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.rentalAgreementSubtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _MetricPill(
                        icon: Icons.gavel_outlined,
                        label: '${content.importantClauses.length} clauses',
                      ),
                      _MetricPill(
                        icon: Icons.assignment_ind_outlined,
                        label:
                            '${content.tenantResponsibilities.length} duties',
                      ),
                      _MetricPill(
                        icon: Icons.folder_copy_outlined,
                        label: '$readyDocs/$totalDocs docs ready',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('agreement_search_field'),
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search clauses, duties, duration, or docs',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              key: const Key('agreement_search_clear'),
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AgreementColors.border),
            Builder(
              builder: (tabContext) => AnimatedBuilder(
                animation: _recentTopicsController,
                builder: (context, _) {
                  final topics = _recentTopicsController.topics;
                  if (topics.isEmpty) return const SizedBox.shrink();
                  return Container(
                    color: AgreementColors.surface,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                    child: RecentlyViewedSection(
                      topics: topics,
                      onTapTopic: (topic) =>
                          _openRecentTopic(tabContext, topic),
                      onClearHistory: _recentTopicsController.clearHistory,
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildItemList(
                    items: _filter(content.importantClauses),
                    emptyMessage: 'No clauses match your search.',
                  ),
                  _buildItemList(
                    items: _filter(content.tenantResponsibilities),
                    emptyMessage: 'No responsibilities match your search.',
                  ),
                  _buildDurationTab(content),
                  _buildDocumentsTab(
                    content: content,
                    readyDocs: readyDocs,
                    totalDocs: totalDocs,
                    docProgress: docProgress,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemList({
    required List<AgreementItem> items,
    required String emptyMessage,
  }) {
    if (items.isEmpty) {
      return _EmptyState(message: emptyMessage);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final item in items) ...[
          AgreementClauseCard(
            item: item,
            isExpanded: _expandedIds.contains(item.id),
            onTap: () => _toggleExpanded(item),
          ),
          const SizedBox(height: 12),
        ],
        _DisclaimerBanner(text: widget.content.disclaimer),
      ],
    );
  }

  Widget _buildDurationTab(RentalAgreementContent content) {
    final filtered = _filter(content.durationTerms);
    final hasQuery = _searchController.text.trim().isNotEmpty;

    if (hasQuery && filtered.isEmpty) {
      return const _EmptyState(message: 'No duration terms match your search.');
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DurationOverviewCard(info: content.durationInfo),
        const SizedBox(height: 16),
        for (final item in filtered) ...[
          AgreementClauseCard(
            item: item,
            isExpanded: _expandedIds.contains(item.id),
            onTap: () => _toggleExpanded(item),
          ),
          const SizedBox(height: 12),
        ],
        _DisclaimerBanner(text: content.disclaimer),
      ],
    );
  }

  Widget _buildDocumentsTab({
    required RentalAgreementContent content,
    required int readyDocs,
    required int totalDocs,
    required double docProgress,
  }) {
    final filtered = _filter(content.requiredDocuments);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Documentation Readiness',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AgreementColors.textPrimary,
                      ),
                    ),
                    if (readyDocs > 0)
                      TextButton(
                        key: const Key('reset_docs_button'),
                        onPressed: () => setState(_checkedDocIds.clear),
                        child: const Text('Reset'),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$readyDocs of $totalDocs documents checked',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AgreementColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: docProgress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(999),
                  backgroundColor: AgreementColors.primarySoft,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AgreementColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          const _EmptyState(message: 'No documents match your search.')
        else
          for (final item in filtered) ...[
            DocumentChecklistTile(
              item: item,
              isChecked: _checkedDocIds.contains(item.id),
              isExpanded: _expandedIds.contains(item.id),
              onToggleChecked: (checked) => _toggleDocChecked(item.id, checked),
              onToggleExpanded: () => _toggleExpanded(item),
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 4),
        _DisclaimerBanner(text: content.disclaimer),
      ],
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AgreementColors.primarySoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AgreementColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AgreementColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DisclaimerBanner extends StatelessWidget {
  const _DisclaimerBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AgreementColors.warningBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AgreementColors.warningText.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            size: 18,
            color: AgreementColors.warningText,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AgreementColors.warningText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off,
              size: 40,
              color: AgreementColors.textSecondary,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AgreementColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
