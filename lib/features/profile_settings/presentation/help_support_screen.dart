import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/debouncer.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/profile_models.dart';
import 'profile_controller.dart';

/// Help & Support screen faithful to Stitch 9.6_help_support.
class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _searchController = TextEditingController();
  final _searchDebouncer = Debouncer(duration: const Duration(milliseconds: 300));

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<SupportArticle> _filtered(List<SupportArticle> items) {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items
        .where(
          (a) =>
              a.title.toLowerCase().contains(q) ||
              a.category.toLowerCase().contains(q) ||
              a.summary.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Help & Support')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final articles = _filtered(widget.controller.articles);

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: _searchController,
                        hintText: 'Search help articles...',
                        prefixIcon: Icons.search_rounded,
                        onChanged: (_) => _searchDebouncer.run(() {
                          if (mounted) setState(() {});
                        }),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (articles.isEmpty)
                        const AppEmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No articles match your search',
                          description:
                              'Try another keyword or submit a support ticket below.',
                        )
                      else ...[
                        const SectionHeading(
                          title: 'Guides & FAQs',
                          subtitle: 'Tap an article to view details',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        for (final article in articles) ...[
                          AppCard(
                            onTap: () => showDialog<void>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(article.title),
                                content: Text(article.summary),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child: const Text('Close'),
                                  ),
                                ],
                              ),
                            ),
                            borderColor: AppColors.borderSubtle,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        article.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                    StatusBadge(
                                      label: article.category,
                                      variant: StatusBadgeVariant.secondary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  article.summary,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Still need help?',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Contact our team or report a technical issue.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppPrimaryButton(
                              label: 'Contact Support',
                              icon: Icons.support_agent_outlined,
                              onPressed: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.createSupportTicket),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppSecondaryButton(
                              label: 'Report a Problem',
                              icon: Icons.bug_report_outlined,
                              onPressed: () => Navigator.of(context).pushNamed(
                                AppRoutes.createSupportTicket,
                                arguments: 'Bug Report',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Support Email & App Info',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Support email: Configuration required before production release.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'App version: Adsscope 1.0.0+1',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
