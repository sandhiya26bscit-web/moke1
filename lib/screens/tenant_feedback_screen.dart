import 'package:material_ui/material_ui.dart';

import '../data/tenant_feedback_data.dart';
import '../models/agreement_expiry.dart';
import '../models/tenant_feedback.dart';
import '../theme/app_theme.dart';

class TenantFeedbackScreen extends StatefulWidget {
  const TenantFeedbackScreen({
    super.key,
    this.initialFeedback,
  });

  final List<TenantFeedbackEntry>? initialFeedback;

  @override
  State<TenantFeedbackScreen> createState() => _TenantFeedbackScreenState();
}

class _TenantFeedbackScreenState extends State<TenantFeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authorController = TextEditingController();
  final _commentController = TextEditingController();
  final _suggestionController = TextEditingController();

  late List<TenantFeedbackEntry> _entries;
  int _selectedRating = 5;
  FeedbackCategory _selectedCategory = FeedbackCategory.appExperience;
  FeedbackCategory? _filterCategory;

  @override
  void initState() {
    super.initState();
    _entries = List<TenantFeedbackEntry>.from(
      widget.initialFeedback ?? TenantFeedbackData.sampleFeedback(),
    );
  }

  @override
  void dispose() {
    _authorController.dispose();
    _commentController.dispose();
    _suggestionController.dispose();
    super.dispose();
  }

  List<TenantFeedbackEntry> get _filteredEntries {
    if (_filterCategory == null) return _entries;
    return _entries.where((e) => e.category == _filterCategory).toList();
  }

  void _submitFeedback() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final author = _authorController.text.trim();
    final entry = TenantFeedbackEntry(
      id: 'fb_${DateTime.now().microsecondsSinceEpoch}',
      rating: _selectedRating,
      category: _selectedCategory,
      comment: _commentController.text.trim(),
      featureSuggestion: _suggestionController.text.trim(),
      authorName: author.isEmpty ? 'Tenant' : author,
      submittedAt: DateTime.now(),
    );

    setState(() {
      _entries.insert(0, entry);
      _commentController.clear();
      _suggestionController.clear();
      _authorController.clear();
      _selectedRating = 5;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you! Your feedback has been submitted.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredEntries;
    final avgRating = _entries.averageRating.toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenant Feedback'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AgreementColors.primarySoft.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 36,
                    color: Color(0xFFD99A2B),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$avgRating / 5.0 Average Rating',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AgreementColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Based on ${_entries.length} feedback submissions',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AgreementColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Share Your Feedback',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AgreementColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Rate your experience',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AgreementColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(5, (index) {
                        final star = index + 1;
                        return IconButton(
                          key: Key('feedback_star_$star'),
                          onPressed: () =>
                              setState(() => _selectedRating = star),
                          icon: Icon(
                            star <= _selectedRating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: const Color(0xFFD99A2B),
                            size: 30,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<FeedbackCategory>(
                      key: const Key('feedback_category_dropdown'),
                      initialValue: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Feedback category',
                      ),
                      items: FeedbackCategory.values
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCategory = value);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('feedback_author_field'),
                      controller: _authorController,
                      decoration: const InputDecoration(
                        labelText: 'Your name (optional)',
                        hintText: 'e.g. Priya Sharma',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('feedback_comment_field'),
                      controller: _commentController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Comments & improvement feedback',
                        hintText: 'Tell us what worked well or what to improve',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your feedback comment.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('feedback_suggestion_field'),
                      controller: _suggestionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Feature suggestion (optional)',
                        hintText: 'e.g. Add rent receipt PDF download',
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('submit_feedback_button'),
                        onPressed: _submitFeedback,
                        icon: const Icon(Icons.send_outlined, size: 18),
                        label: const Text('Submit Feedback'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Submitted Feedback',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AgreementColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  key: const Key('feedback_filter_all'),
                  label: const Text('All'),
                  selected: _filterCategory == null,
                  onSelected: (_) => setState(() => _filterCategory = null),
                ),
                const SizedBox(width: 8),
                for (final category in FeedbackCategory.values) ...[
                  FilterChip(
                    key: Key('feedback_filter_${category.name}'),
                    label: Text(category.label),
                    selected: _filterCategory == category,
                    onSelected: (_) =>
                        setState(() => _filterCategory = category),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No feedback entries for this category yet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else
            for (final entry in filtered) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(5, (i) {
                              return Icon(
                                i < entry.rating
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 16,
                                color: const Color(0xFFD99A2B),
                              );
                            }),
                          ),
                          const Spacer(),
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
                              entry.category.label,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AgreementColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.comment,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      if (entry.featureSuggestion.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: AgreementColors.accentSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Suggestion: ${entry.featureSuggestion}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AgreementColors.accent,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        '${entry.authorName} • ${formatAgreementDate(entry.submittedAt)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AgreementColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
