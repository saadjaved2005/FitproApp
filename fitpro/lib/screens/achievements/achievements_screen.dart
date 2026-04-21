import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/achievement_model.dart';
import '../../providers/achievement_provider.dart';
import '../../widgets/reusable_widgets.dart';

enum _AchievementFilter { all, unlocked, inProgress }

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({Key? key}) : super(key: key);

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  _AchievementFilter _selectedFilter = _AchievementFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AchievementProvider>().loadAchievements();
    });
  }

  List<Achievement> _filterAchievements(List<Achievement> all) {
    switch (_selectedFilter) {
      case _AchievementFilter.unlocked:
        return all.where((a) => a.unlocked).toList();
      case _AchievementFilter.inProgress:
        return all.where((a) => !a.unlocked).toList();
      case _AchievementFilter.all:
        return all;
    }
  }

  String _filterLabel(_AchievementFilter filter) {
    switch (filter) {
      case _AchievementFilter.all:
        return 'All';
      case _AchievementFilter.unlocked:
        return 'Unlocked';
      case _AchievementFilter.inProgress:
        return 'In Progress';
    }
  }

  Future<void> _showAchievementDetails(Achievement achievement) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) {
        final progressPercent = (achievement.progressPercent * 100).toStringAsFixed(0);
        final canAdvance = !achievement.unlocked && achievement.progress < achievement.required;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Theme.of(context).dividerColor,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  achievement.icon,
                  style: const TextStyle(fontSize: 42),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  achievement.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  achievement.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  '${achievement.progress}/${achievement.required} ($progressPercent%)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: LinearProgressIndicator(
                    value: achievement.progressPercent,
                    minHeight: 8,
                    backgroundColor: Theme.of(context).dividerColor,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (achievement.unlocked)
                  BadgeWidget(
                    label: achievement.unlockedDate != null
                        ? 'Unlocked on ${achievement.unlockedDate!.day}/${achievement.unlockedDate!.month}/${achievement.unlockedDate!.year}'
                        : 'Unlocked',
                    backgroundColor: Colors.green,
                    icon: Icons.verified,
                  ),
                if (canAdvance)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final provider = context.read<AchievementProvider>();
                        final nextProgress = achievement.progress + 1;
                        final success = await provider.updateProgress(
                          achievement.id,
                          nextProgress,
                        );

                        if (!mounted) return;
                        Navigator.of(context).pop();

                        if (success) {
                          final unlockedNow = nextProgress >= achievement.required;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                unlockedNow
                                    ? 'Achievement unlocked: ${achievement.title}'
                                    : 'Progress updated to $nextProgress/${achievement.required}',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.add_task),
                      label: const Text('Add +1 Progress'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final bottomInset = media.padding.bottom;

    // Responsive grid setup
    final isSmallPhone = width < 360;
    final isPhone = width < 700;
    final isTablet = width >= 700;

    final crossAxisCount = isTablet ? 3 : (isSmallPhone ? 1 : 2);
    // Keep cards taller on phones to prevent text/progress overflow.
    final childAspectRatio = isSmallPhone
      ? 0.92
      : (isPhone ? 0.80 : (isTablet ? 0.95 : 1.0));

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Achievements'),
        elevation: 0,
      ),
      body: SafeArea(
        child: Consumer<AchievementProvider>(
          builder: (context, achievementProvider, _) {
            if (achievementProvider.isLoading) {
              return const Center(child: LoadingWidget());
            }

            final allAchievements = achievementProvider.achievements;
            final visibleAchievements = _filterAchievements(allAchievements);
            final unlockedCount = achievementProvider.unlockedAchievements.length;
            final totalCount = allAchievements.length;
            final completion = totalCount == 0 ? 0.0 : (unlockedCount / totalCount).clamp(0.0, 1.0);

            return RefreshIndicator(
              onRefresh: achievementProvider.loadAchievements,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg + bottomInset + 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GradientCard(
                      gradient: Brightness.light == Theme.of(context).brightness
                          ? AppColors.primaryGradientLight
                          : AppColors.primaryGradientDark,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Achievements',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Tap any card to view details and track progress',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withOpacity(0.85),
                                ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Wrap(
                            spacing: AppSpacing.xl,
                            runSpacing: AppSpacing.md,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$unlockedCount / $totalCount',
                                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                          color: Colors.white,
                                        ),
                                  ),
                                  Text(
                                    'Unlocked',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Colors.white.withOpacity(0.75),
                                        ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${achievementProvider.totalPoints}',
                                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                          color: Colors.white,
                                        ),
                                  ),
                                  Text(
                                    'Points',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Colors.white.withOpacity(0.75),
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: LinearProgressIndicator(
                              minHeight: 8,
                              value: completion,
                              backgroundColor: Colors.white.withOpacity(0.22),
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _AchievementFilter.values.map((filter) {
                        return ChoiceChip(
                          label: Text(_filterLabel(filter)),
                          selected: _selectedFilter == filter,
                          onSelected: (_) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (visibleAchievements.isEmpty)
                      EmptyStateWidget(
                        icon: Icons.emoji_events_outlined,
                        title: 'No achievements in this view',
                        message: 'Try changing the filter to see more.',
                      )
                    else
                      GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: AppSpacing.lg,
                          crossAxisSpacing: AppSpacing.lg,
                          childAspectRatio: childAspectRatio,
                        ),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: visibleAchievements.length,
                        itemBuilder: (context, index) {
                          final achievement = visibleAchievements[index];
                          return _AchievementCard(
                            achievement: achievement,
                            onTap: () => _showAchievementDetails(achievement),
                          );
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback onTap;

  const _AchievementCard({
    required this.achievement,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.color?.withOpacity(0.75);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: CustomCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          backgroundColor: achievement.unlocked
              ? theme.colorScheme.surface
              : theme.colorScheme.surface.withOpacity(0.82),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.icon,
                    style: const TextStyle(fontSize: 34),
                  ),
                  const Spacer(),
                  Icon(
                    achievement.unlocked ? Icons.verified : Icons.lock_outline,
                    size: 18,
                    color: achievement.unlocked
                        ? Colors.green
                        : theme.iconTheme.color?.withOpacity(0.6),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                achievement.title,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                achievement.description,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Text(
                '${achievement.progress}/${achievement.required}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                child: LinearProgressIndicator(
                  minHeight: 5,
                  value: achievement.progressPercent,
                  backgroundColor: theme.dividerColor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    achievement.unlocked ? Colors.green : theme.primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  achievement.unlocked ? 'Unlocked' : 'Tap to view',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: achievement.unlocked
                        ? Colors.green
                        : theme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}