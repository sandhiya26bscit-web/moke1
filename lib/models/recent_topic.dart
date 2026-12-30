import 'package:material_ui/material_ui.dart';

enum TopicSourceType {
  agreementClause,
  tenantResponsibility,
  durationTerm,
  documentation,
  knowledgeLibrary,
}

extension TopicSourceTypeX on TopicSourceType {
  String get label {
    switch (this) {
      case TopicSourceType.agreementClause:
        return 'Clause';
      case TopicSourceType.tenantResponsibility:
        return 'Responsibility';
      case TopicSourceType.durationTerm:
        return 'Duration';
      case TopicSourceType.documentation:
        return 'Document';
      case TopicSourceType.knowledgeLibrary:
        return 'Knowledge';
    }
  }
}

class RecentTopic {
  const RecentTopic({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.sourceType,
    required this.viewedAt,
  });

  final String id;
  final String title;
  final String subtitle;
  final TopicSourceType sourceType;
  final DateTime viewedAt;
}

class RecentTopicsController extends ChangeNotifier {
  RecentTopicsController({
    List<RecentTopic> initialTopics = const [],
    this.maxItems = 15,
  }) : _topics = List<RecentTopic>.from(initialTopics);

  final int maxItems;
  final List<RecentTopic> _topics;

  List<RecentTopic> get topics => List<RecentTopic>.unmodifiable(_topics);

  void recordView({
    required String id,
    required String title,
    required String subtitle,
    required TopicSourceType sourceType,
    DateTime? viewedAt,
  }) {
    _topics.removeWhere((item) => item.id == id);
    _topics.insert(
      0,
      RecentTopic(
        id: id,
        title: title,
        subtitle: subtitle,
        sourceType: sourceType,
        viewedAt: viewedAt ?? DateTime.now(),
      ),
    );
    if (_topics.length > maxItems) {
      _topics.removeRange(maxItems, _topics.length);
    }
    notifyListeners();
  }

  void removeTopic(String id) {
    final before = _topics.length;
    _topics.removeWhere((item) => item.id == id);
    if (_topics.length != before) {
      notifyListeners();
    }
  }

  void clearHistory() {
    if (_topics.isEmpty) return;
    _topics.clear();
    notifyListeners();
  }
}
