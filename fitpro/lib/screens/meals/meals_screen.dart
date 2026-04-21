import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../models/meal_model.dart';
import '../../providers/meal_provider.dart';
import '../../widgets/reusable_widgets.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({Key? key}) : super(key: key);

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  int _selectedIndex = 2;
  List<String>? _sessionIdsFilter;
  bool _didInitLoad = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitLoad) {
      return;
    }

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      final dynamic rawSessionIds = args['sessionIds'];
      if (rawSessionIds is List) {
        _sessionIdsFilter = rawSessionIds
            .map((id) => id.toString().trim())
            .where((id) => id.isNotEmpty)
            .toList();
      }
    }

    _didInitLoad = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MealProvider>().loadMeals(sessionIds: _sessionIdsFilter);
    });
  }

  void _onNavItemTapped(int index) {
    switch (index) {
      case 0:
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (route) => false);
        break;
      case 1:
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.workouts, (route) => false);
        break;
      case 2:
        break;
      case 3:
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.profile, (route) => false);
        break;
    }
  }

  Future<void> _showAddMealDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final caloriesController = TextEditingController();
    final proteinController = TextEditingController(text: '0');
    final carbsController = TextEditingController(text: '0');
    final fatController = TextEditingController(text: '0');
    final notesController = TextEditingController();
    String selectedMealType = 'Breakfast';

    final meal = await showDialog<MealModel>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Meal'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Meal name',
                          prefixIcon: Icon(Icons.restaurant),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter a meal name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      DropdownButtonFormField<String>(
                        value: selectedMealType,
                        decoration: const InputDecoration(
                          labelText: 'Meal type',
                          prefixIcon: Icon(Icons.category),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Breakfast',
                            child: Text('Breakfast'),
                          ),
                          DropdownMenuItem(
                            value: 'Lunch',
                            child: Text('Lunch'),
                          ),
                          DropdownMenuItem(
                            value: 'Dinner',
                            child: Text('Dinner'),
                          ),
                          DropdownMenuItem(
                            value: 'Snack',
                            child: Text('Snack'),
                          ),
                        ],
                        onChanged: (value) {
                          setDialogState(() {
                            selectedMealType = value ?? 'Breakfast';
                          });
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: caloriesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Calories',
                          prefixIcon: Icon(Icons.local_fire_department),
                        ),
                        validator: (value) {
                          final calories = int.tryParse(value?.trim() ?? '');
                          if (calories == null || calories <= 0) {
                            return 'Enter valid calories';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: proteinController,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Protein',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: TextFormField(
                              controller: carbsController,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Carbs',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: TextFormField(
                              controller: fatController,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Fat',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          prefixIcon: Icon(Icons.notes),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) {
                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      MealModel(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        sessionId: _sessionIdsFilter != null && _sessionIdsFilter!.length == 1
                            ? _sessionIdsFilter!.first
                            : null,
                        name: nameController.text.trim(),
                        mealType: selectedMealType,
                        calories: int.parse(caloriesController.text.trim()),
                        protein: double.tryParse(proteinController.text.trim()) ?? 0,
                        carbs: double.tryParse(carbsController.text.trim()) ?? 0,
                        fat: double.tryParse(fatController.text.trim()) ?? 0,
                        notes: notesController.text.trim(),
                        consumedAt: DateTime.now(),
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      nameController.dispose();
      caloriesController.dispose();
      proteinController.dispose();
      carbsController.dispose();
      fatController.dispose();
      notesController.dispose();
    });

    if (meal == null || !mounted) {
      return;
    }

    final success = await context.read<MealProvider>().addMeal(meal);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Meal added' : 'Meal saved locally. Sync backend to persist it.',
        ),
      ),
    );
  }

  Future<void> _deleteMeal(MealModel meal) async {
    final shouldDelete = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Delete Meal'),
              content: Text('Remove "${meal.name}" from your meals?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldDelete || !mounted) {
      return;
    }

    final success = await context.read<MealProvider>().deleteMeal(meal.id);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Meal deleted' : 'Meal removed locally. Sync backend to delete it there too.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meals'),
        actions: [
          IconButton(
            onPressed: () => context.read<MealProvider>().loadMeals(sessionIds: _sessionIdsFilter),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: _showAddMealDialog,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Consumer<MealProvider>(
        builder: (context, mealProvider, _) {
          final meals = mealProvider.recentMeals;

          if (mealProvider.isLoading && meals.isEmpty) {
            return const Center(child: LoadingWidget());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GradientCard(
                  gradient: Brightness.light == Theme.of(context).brightness
                      ? AppColors.accentGradientLight
                      : AppColors.accentGradientDark,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MealSummaryItem(
                          label: 'Today Calories',
                          value: mealProvider.todayCalories.toString(),
                          icon: Icons.local_fire_department,
                        ),
                      ),
                      Expanded(
                        child: _MealSummaryItem(
                          label: 'Meals Today',
                          value: mealProvider.todayMealCount.toString(),
                          icon: Icons.restaurant_menu,
                        ),
                      ),
                      Expanded(
                        child: _MealSummaryItem(
                          label: 'All Meals',
                          value: mealProvider.totalMeals.toString(),
                          icon: Icons.list_alt,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                SectionHeader(
                  title: 'Meal Log',
                  subtitle: 'Add meals and calories to keep your dashboard in sync',
                ),
                const SizedBox(height: AppSpacing.lg),
                if (meals.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.restaurant,
                    title: 'No Meals Yet',
                    message: 'Add your first meal and the calorie totals will update across the app.',
                    actionLabel: 'Add Meal',
                    onAction: _showAddMealDialog,
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final meal = meals[index];
                      return CustomCard(
                        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(AppRadius.md),
                              ),
                              child: Icon(
                                _mealTypeIcon(meal.mealType),
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    meal.name,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '${meal.mealType} | ${meal.calories} cal',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.sm,
                                    children: [
                                      BadgeWidget(
                                        label: 'P ${meal.protein.toStringAsFixed(0)}g',
                                        icon: Icons.fitness_center,
                                        size: 12,
                                      ),
                                      BadgeWidget(
                                        label: 'C ${meal.carbs.toStringAsFixed(0)}g',
                                        icon: Icons.grain,
                                        size: 12,
                                      ),
                                      BadgeWidget(
                                        label: 'F ${meal.fat.toStringAsFixed(0)}g',
                                        icon: Icons.opacity,
                                        size: 12,
                                      ),
                                    ],
                                  ),
                                  if (meal.notes.isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      meal.notes,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _formatTime(meal.consumedAt),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                IconButton(
                                  onPressed: () => _deleteMeal(meal),
                                  icon: const Icon(Icons.delete_outline),
                                  tooltip: 'Delete meal',
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMealDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Meal'),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
      ),
    );
  }

  IconData _mealTypeIcon(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return Icons.wb_sunny_outlined;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      case 'snack':
        return Icons.icecream_outlined;
      default:
        return Icons.restaurant;
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

class _MealSummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MealSummaryItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(height: AppSpacing.sm),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white.withOpacity(0.85),
              ),
        ),
      ],
    );
  }
}
