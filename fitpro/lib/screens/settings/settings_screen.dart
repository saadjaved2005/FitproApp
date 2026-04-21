import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/storage_service.dart';
import '../../widgets/reusable_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Consumer<AppProvider>(
          builder: (context, appProvider, _) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Display Settings
                  SectionHeader(title: 'Display'),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.dark_mode),
                          title: const Text('Theme'),
                          subtitle: Text(
                            _getThemeName(appProvider.themeMode),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () => _showThemeDialog(context, appProvider),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Notification Settings
                  SectionHeader(title: 'Notifications'),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.notifications),
                          title: const Text('Enable Notifications'),
                          trailing: Switch(
                            value: StorageService
                                .getNotificationsEnabled(),
                            onChanged: (value) {
                              StorageService
                                  .setNotificationsEnabled(value);
                              setState(() {});
                            },
                          ),
                        ),
                        const CustomDivider(),
                        ListTile(
                          leading:
                              const Icon(Icons.schedule),
                          title: const Text('Workout Reminders'),
                          trailing: Switch(
                            value: true,
                            onChanged: (value) {},
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // About
                  SectionHeader(title: 'About'),
                  const SizedBox(height: AppSpacing.lg),
                  CustomCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.info),
                          title: const Text('Version'),
                          trailing: Text(
                            appProvider.appVersion,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall,
                          ),
                        ),
                        const CustomDivider(),
                        ListTile(
                          leading: const Icon(Icons.description),
                          title: const Text('Privacy Policy'),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () {},
                        ),
                        const CustomDivider(),
                        ListTile(
                          leading: const Icon(Icons.gavel),
                          title: const Text('Terms of Service'),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Data Management
                  SectionHeader(title: 'Data'),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showClearDataDialog(context),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Clear All Data'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _getThemeName(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return 'Light';
      case AppThemeMode.dark:
        return 'Dark';
      case AppThemeMode.system:
        return 'System Default';
    }
  }

  void _showThemeDialog(BuildContext context, AppProvider appProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<AppThemeMode>(
              title: const Text('Light'),
              value: AppThemeMode.light,
              groupValue: appProvider.themeMode,
              onChanged: (value) {
                appProvider.setThemeMode(AppThemeMode.light);
                Navigator.pop(context);
              },
            ),
            RadioListTile<AppThemeMode>(
              title: const Text('Dark'),
              value: AppThemeMode.dark,
              groupValue: appProvider.themeMode,
              onChanged: (value) {
                appProvider.setThemeMode(AppThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            RadioListTile<AppThemeMode>(
              title: const Text('System Default'),
              value: AppThemeMode.system,
              groupValue: appProvider.themeMode,
              onChanged: (value) {
                appProvider.setThemeMode(AppThemeMode.system);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will delete all your app data including workouts, achievements, and settings. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              StorageService.clearAll();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All data cleared')),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}