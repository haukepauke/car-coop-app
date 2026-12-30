import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/paper_icons.dart';
import '../../../data/api/user_api.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/car_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../widgets/common/car_avatar.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/trips');
  }

  Future<void> _changeLocale(String? code) async {
    if (code == null) return;
    await saveLocale(ref, code);
    final user = ref.read(currentUserProvider);
    if (user != null) {
      try {
        await ref.read(userApiProvider).updateLocale(user.id, code);
      } catch (_) {
        // Server update is best-effort; local change still applies.
      }
    }
  }

  Future<void> _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final quickActionsEnabled = ref.watch(quickActionsEnabledProvider);
    final currentUser = ref.watch(currentUserProvider);
    final localeCode = ref.watch(localCodeProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(PaperIcons.arrowLeft), onPressed: _goBack),
        title: Text(l10n.settings),
      ),
      body: ListView(
        children: [
          if (currentUser != null)
            ListTile(
              leading: const Icon(PaperIcons.user),
              title: Text(currentUser.name),
              subtitle: Text(currentUser.email),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(PaperIcons.moon),
            title: Text(l10n.settingsTheme),
            trailing: DropdownButton<ThemeMode>(
              icon: const Icon(PaperIcons.caretDown, size: 16),
              value: themeMode,
              underline: const SizedBox(),
              items: [
                DropdownMenuItem(value: ThemeMode.system, child: Text(l10n.settingsThemeSystem)),
                DropdownMenuItem(value: ThemeMode.light, child: Text(l10n.settingsThemeLight)),
                DropdownMenuItem(value: ThemeMode.dark, child: Text(l10n.settingsThemeDark)),
              ],
              onChanged: (mode) {
                if (mode != null) saveThemeMode(ref, mode);
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(PaperIcons.globe),
            title: Text(l10n.settingsLanguage),
            trailing: DropdownButton<String>(
              icon: const Icon(PaperIcons.caretDown, size: 16),
              value: localeCode ?? 'en',
              underline: const SizedBox(),
              items: localeLabels.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: _changeLocale,
            ),
          ),
          const Divider(),
          SwitchListTile(
            secondary: PaperArt.quickActions.image(32),
            title: Text(l10n.settingsQuickActions),
            value: quickActionsEnabled,
            onChanged: (value) => saveQuickActionsEnabled(ref, value),
          ),
          const Divider(),
          ref
              .watch(carsProvider)
              .maybeWhen(
                data: (collection) {
                  if (collection.members.length < 2) return const SizedBox.shrink();
                  return ListTile(
                    leading: CarAvatar(car: ref.watch(selectedCarProvider), size: 40),
                    title: Text(l10n.settingsSwitchCar),
                    trailing: const Icon(PaperIcons.chevronRight),
                    onTap: () {
                      ref.read(selectedCarIdProvider.notifier).state = null;
                      context.go('/cars');
                    },
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
          const Divider(),
          ListTile(
            leading: Icon(PaperIcons.rightFromBracket, color: Theme.of(context).colorScheme.error),
            title: Text(l10n.signOut, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
}
