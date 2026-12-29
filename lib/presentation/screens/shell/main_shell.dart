import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/paper_icons.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/car_handbook_provider.dart';
import '../../../providers/car_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../widgets/common/car_avatar.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  static const _tabPaths = [
    '/trips',
    '/expenses',
    '/parking',
    '/messages',
    '/payments',
    '/bookings',
  ];

  static const _tabIcons = [
    PaperArt.trip,
    PaperArt.receipt,
    PaperArt.parking,
    PaperArt.megaphone,
    PaperArt.wallet,
    PaperArt.calendar,
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    for (var i = 0; i < _tabPaths.length; i++) {
      if (location.startsWith(_tabPaths[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCar = ref.watch(selectedCarProvider);
    final quickActionsEnabled = ref.watch(quickActionsEnabledProvider);
    final handbookAsync = selectedCar == null
        ? const AsyncValue.data(null)
        : ref.watch(carHandbookProvider(selectedCar.id));
    final hasHandbook = handbookAsync.maybeWhen(
      data: (handbook) => handbook != null,
      orElse: () => false,
    );
    final currentIndex = _currentIndex(context);
    final l10n = AppLocalizations.of(context)!;

    final tabLabels = [
      l10n.navTripsShort,
      l10n.navExpensesShort,
      l10n.navParkingShort,
      l10n.navMessagesShort,
      l10n.navPaymentsShort,
      l10n.navBookingsShort,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (selectedCar != null) ...[
              CarAvatar(car: selectedCar, size: 36),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(selectedCar?.name ?? l10n.appTitle, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              PaperIcons.bolt,
              color: quickActionsEnabled ? null : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            tooltip: l10n.quickActionsTitle,
            onPressed: () => context.go('/quick-actions'),
          ),
          if (hasHandbook)
            IconButton(
              icon: const Icon(PaperIcons.bookOpen),
              tooltip: l10n.handbookTitle,
              onPressed: () => context.go('/handbook'),
            ),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(PaperIcons.gear),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(width: 2, color: Theme.of(context).colorScheme.onSurface)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: (index) => context.go(_tabPaths[index]),
            destinations: List.generate(
              _tabPaths.length,
              (i) => NavigationDestination(icon: _tabIcons[i].image(32), label: tabLabels[i]),
            ),
          ),
        ),
      ),
    );
  }
}
