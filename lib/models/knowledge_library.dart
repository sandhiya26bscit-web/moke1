enum KnowledgeEntryType {
  faq,
  practicalExample,
  glossary,
  explanation,
}

extension KnowledgeEntryTypeX on KnowledgeEntryType {
  String get label {
    switch (this) {
      case KnowledgeEntryType.faq:
        return 'FAQs';
      case KnowledgeEntryType.practicalExample:
        return 'Examples';
      case KnowledgeEntryType.glossary:
        return 'Glossary';
      case KnowledgeEntryType.explanation:
        return 'Guides';
    }
  }

  String get badgeLabel {
    switch (this) {
      case KnowledgeEntryType.faq:
        return 'FAQ';
      case KnowledgeEntryType.practicalExample:
        return 'Example';
      case KnowledgeEntryType.glossary:
        return 'Glossary';
      case KnowledgeEntryType.explanation:
        return 'Guide';
    }
  }
}

class KnowledgeEntry {
  const KnowledgeEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.summary,
    required this.explanation,
    this.practicalTip = '',
    this.tags = const [],
  });

  final String id;
  final KnowledgeEntryType type;
  final String title;
  final String summary;
  final String explanation;
  final String practicalTip;
  final List<String> tags;

  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    return title.toLowerCase().contains(query) ||
        summary.toLowerCase().contains(query) ||
        explanation.toLowerCase().contains(query) ||
        practicalTip.toLowerCase().contains(query) ||
        tags.any((tag) => tag.toLowerCase().contains(query));
  }
}

extension KnowledgeEntryListX on List<KnowledgeEntry> {
  List<KnowledgeEntry> filterEntries({
    String query = '',
    KnowledgeEntryType? type,
  }) {
    return where((entry) {
      if (type != null && entry.type != type) return false;
      return entry.matchesQuery(query);
    }).toList();
  }

  int countByType(KnowledgeEntryType type) {
    return where((entry) => entry.type == type).length;
  }
}
