import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/meal_provider.dart';
import '../../providers/app_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/workout_provider.dart';
import '../../models/user_model.dart';
import '../../services/storage_service.dart';
import '../../widgets/reusable_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 3;
  late String _userName;
  late String _userEmail;
  late double _userWeight;
  late String _userGoal;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutProvider>().loadWorkoutData();
      context.read<MealProvider>().loadMeals();
    });
  }

  void _loadUserData() {
    final authUser = context.read<AuthProvider>().user;
    final storedName = StorageService.getUserName();
    final storedEmail = StorageService.getUserEmail();
    final storedWeight = StorageService.getUserWeight();
    final storedGoal = StorageService.getUserGoal();

    _userName = storedName == 'User' && (authUser?.name.isNotEmpty ?? false)
        ? authUser!.name
        : storedName;
    _userEmail = storedEmail.isNotEmpty ? storedEmail : (authUser?.email ?? '');
    _userWeight = storedWeight > 0 ? storedWeight : (authUser?.weight ?? 0.0);
    _userGoal = storedGoal.isNotEmpty
        ? storedGoal
        : ((authUser?.fitnessGoal.isNotEmpty ?? false)
              ? authUser!.fitnessGoal
              : '');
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
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.meals, (route) => false);
        break;
      case 3:
        break;
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final authProvider = context.read<AuthProvider>();
              authProvider.logout().then((success) {
                if (success && mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    Routes.login,
                    (route) => false,
                  );
                }
              });
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditProfileDialog() async {
    final authProvider = context.read<AuthProvider>();
    final currentUser = authProvider.user;
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: _userName);
    final emailController = TextEditingController(text: _userEmail);
    final weightController = TextEditingController(
      text: _userWeight > 0 ? _userWeight.toStringAsFixed(1) : '',
    );
    final goalController = TextEditingController(text: _userGoal);

    final updatedUser = await showDialog<UserModel>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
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
                      labelText: 'Name',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (value) {
                      final trimmedValue = value?.trim() ?? '';
                      if (trimmedValue.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!trimmedValue.contains('@') ||
                          !trimmedValue.contains('.')) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: weightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      prefixIcon: Icon(Icons.fitness_center),
                    ),
                    validator: (value) {
                      final trimmedValue = value?.trim() ?? '';
                      if (trimmedValue.isEmpty) {
                        return null;
                      }

                      final parsedWeight = double.tryParse(trimmedValue);
                      if (parsedWeight == null || parsedWeight < 0) {
                        return 'Please enter a valid weight';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: goalController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Goal',
                      prefixIcon: Icon(Icons.flag),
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
                  UserModel(
                    id: currentUser?.id ??
                        'local_${DateTime.now().millisecondsSinceEpoch}',
                    name: nameController.text.trim(),
                    email: emailController.text.trim(),
                    weight: double.tryParse(weightController.text.trim()) ?? 0.0,
                    fitnessGoal: goalController.text.trim(),
                    createdAt: currentUser?.createdAt ?? DateTime.now(),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (updatedUser == null || !mounted) {
      nameController.dispose();
      emailController.dispose();
      weightController.dispose();
      goalController.dispose();
      return;
    }

    await authProvider.updateUser(updatedUser);

    // Dispose controllers only after updateUser has finished and
    // any resulting widget rebuilds are complete.
    nameController.dispose();
    emailController.dispose();
    weightController.dispose();
    goalController.dispose();

    if (!mounted) {
      return;
    }

    setState(() {
      _userName = updatedUser.name;
      _userEmail = updatedUser.email;
      _userWeight = updatedUser.weight;
      _userGoal = updatedUser.fitnessGoal;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final workoutProvider = context.watch<WorkoutProvider>();
    final mealProvider = context.watch<MealProvider>();
    final isDarkModeEnabled =
        appProvider.themeMode == AppThemeMode.dark ||
        (appProvider.themeMode == AppThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.xxl,
                horizontal: AppSpacing.lg,
              ),
              decoration: BoxDecoration(
                gradient: Brightness.light == Theme.of(context).brightness
                    ? AppColors.primaryGradientLight
                    : AppColors.primaryGradientDark,
              ),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: AppElevations.lg,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.person,
                      size: 60,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    _userName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _userEmail,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Information
                  SectionHeader(
                    title: 'Profile Information',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _ProfileItem(
                          label: 'Name',
                          value: _userName,
                          icon: Icons.person,
                        ),
                        const CustomDivider(),
                        _ProfileItem(
                          label: 'Email',
                          value: _userEmail,
                          icon: Icons.email,
                        ),
                        const CustomDivider(),
                        _ProfileItem(
                          label: 'Weight',
                          value: _userWeight > 0
                              ? '${_userWeight.toStringAsFixed(1)} kg'
                              : 'Not set',
                          icon: Icons.fitness_center,
                        ),
                        const CustomDivider(),
                        _ProfileItem(
                          label: 'Goal',
                          value: _userGoal.isNotEmpty ? _userGoal : 'Not set',
                          icon: Icons.flag,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  SectionHeader(
                    title: 'Fitness Summary',
                    subtitle: 'Shared across home, workouts and progress',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _ProfileSummaryItem(
                                label: 'Plans',
                                value:
                                    workoutProvider.availableWorkoutCount.toString(),
                              ),
                            ),
                            Expanded(
                              child: _ProfileSummaryItem(
                                label: 'Completed',
                                value: workoutProvider.totalWorkouts.toString(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Expanded(
                              child: _ProfileSummaryItem(
                                label: 'Calories',
                                value: workoutProvider.totalCalories.toString(),
                              ),
                            ),
                            Expanded(
                              child: _ProfileSummaryItem(
                                label: 'Streak',
                                value: '${workoutProvider.streak} days',
                              ),
                            ),
                          ],
                        ),
                        if (workoutProvider.activeWorkout != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          const CustomDivider(),
                          const SizedBox(height: AppSpacing.lg),
                          Row(
                            children: [
                              Icon(
                                Icons.play_circle_outline,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  'Current workout: ${workoutProvider.activeWorkout!.name}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  SectionHeader(
                    title: 'Nutrition Summary',
                    subtitle: 'Shared from your meals tracker',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: _ProfileSummaryItem(
                            label: 'Today Calories',
                            value: mealProvider.todayCalories.toString(),
                          ),
                        ),
                        Expanded(
                          child: _ProfileSummaryItem(
                            label: 'Meals Today',
                            value: mealProvider.todayMealCount.toString(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Settings
                  SectionHeader(
                    title: 'Settings',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.edit),
                          title: const Text('Edit Profile'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: _showEditProfileDialog,
                        ),
                        const CustomDivider(),
                        ListTile(
                          leading: const Icon(Icons.notifications),
                          title: const Text('Notifications'),
                          trailing: Switch(
                            value: StorageService.getNotificationsEnabled(),
                            onChanged: (value) {
                              StorageService.setNotificationsEnabled(value);
                              setState(() {});
                            },
                          ),
                        ),
                        const CustomDivider(),
                        ListTile(
                          leading: const Icon(Icons.dark_mode),
                          title: const Text('Dark Mode'),
                          trailing: Switch(
                            value: isDarkModeEnabled,
                            onChanged: (value) async {
                              await appProvider.setThemeMode(
                                value
                                    ? AppThemeMode.dark
                                    : AppThemeMode.light,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _handleLogout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.error,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text(
                        'Logout',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
      ),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ProfileItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 24,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileSummaryItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
