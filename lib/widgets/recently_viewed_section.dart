import 'package:material_ui/material_ui.dart';

import '../models/recent_topic.dart';
import '../theme/app_theme.dart';

class RecentlyViewedSection extends StatelessWidget {
  const RecentlyViewedSection({
    super.key,
    required this.topics,
    required this.onTapTopic,
    required this.onClearHistory,
  });

  final List<RecentTopic> topics;
  final ValueChanged<RecentTopic> onTapTopic;
  final VoidCallback onClearHistory;

  @override
  Widget build(BuildContext context) {
    if (topics.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      key: const Key('recently_viewed_section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.history_outlined,
                  size: 16,
                  color: AgreementColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Recently Viewed (${topics.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AgreementColors.primary,
                  ),
                ),
              ],
            ),
            TextButton(
              key: const Key('clear_recent_topics_button'),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: onClearHistory,
              child: const Text('Clear'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: topics.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final topic = topics[index];
              return SizedBox(
                width: 196,
                child: Card(
                  color: AgreementColors.background,
                  child: InkWell(
                    key: Key('recent_topic_${topic.id}'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onTapTopic(topic),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AgreementColors.primarySoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              topic.sourceType.label,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AgreementColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            topic.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AgreementColors.textPrimary,
                            ),
                          ),
                          Text(
                            topic.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AgreementColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
