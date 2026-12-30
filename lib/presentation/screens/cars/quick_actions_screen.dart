import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/exception_extensions.dart';
import '../../../core/theme/paper_icons.dart';
import '../../../data/models/car.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/car_handbook_provider.dart';
import '../../../providers/car_provider.dart';
import '../../widgets/common/car_avatar.dart';
import '../../widgets/common/app_message_dialog.dart';
import '../trips/trip_form_screen.dart';

class QuickActionsScreen extends ConsumerStatefulWidget {
  const QuickActionsScreen({super.key});

  @override
  ConsumerState<QuickActionsScreen> createState() => _QuickActionsScreenState();
}

class _QuickActionsScreenState extends ConsumerState<QuickActionsScreen> {
  bool _isCheckingMileage = false;

  void _navigateAfterDialog(VoidCallback navigation) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      navigation();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final car = ref.watch(selectedCarProvider);
    final carId = ref.watch(selectedCarIdProvider);
    final handbookAsync = carId == null
        ? const AsyncValue.data(null)
        : ref.watch(carHandbookProvider(carId));
    final hasHandbook = handbookAsync.maybeWhen(
      data: (handbook) => handbook != null,
      orElse: () => false,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.quickActionsTitle),
        actions: [
          PopupMenuButton<String>(
            icon: PaperArt.menu.image(32),
            onSelected: (path) {
              if (path == '/settings') {
                context.push(path);
              } else {
                context.go(path);
              }
            },
            itemBuilder: (context) => [
              for (final (path, icon, label) in [
                if (hasHandbook) ('/handbook', PaperArt.handbook, l10n.handbookTitle),
                ('/trips', PaperArt.trip, l10n.navTrips),
                ('/expenses', PaperArt.receipt, l10n.navExpenses),
                ('/parking', PaperArt.parking, l10n.navParking),
                ('/messages', PaperArt.megaphone, l10n.navMessages),
                ('/payments', PaperArt.wallet, l10n.navPayments),
                ('/bookings', PaperArt.calendar, l10n.navBookings),
                ('/settings', PaperArt.settings, l10n.settings),
              ])
                PopupMenuItem(
                  value: path,
                  child: ListTile(
                    leading: icon.image(32),
                    title: Text(label),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isCheckingMileage
              ? _buildMileageCheck(car?.mileage ?? 0, l10n)
              : RefreshIndicator(
                  onRefresh: () async {
                    try {
                      ref.invalidate(carsProvider);
                      await ref.read(carsProvider.future);
                    } catch (error) {
                      if (!context.mounted) return;
                      await showAppMessageDialog(
                        context,
                        message: error.toLocalizedMessage(context),
                        type: AppMessageType.error,
                      );
                    }
                  },
                  child: _buildActionsList(l10n, car, hasHandbook),
                ),
        ),
      ),
    );
  }

  Widget _buildActionsList(AppLocalizations l10n, Car? car, bool hasHandbook) {
    final licensePlate = car?.licensePlate;
    final mileage = car?.mileage;
    final scheme = Theme.of(context).colorScheme;

    final actions = [
      _QuickActionCard(
        label: l10n.findVehicle,
        icon: PaperArt.pigeonMap,
        onPressed: () => context.go('/parking'),
      ),
      _QuickActionCard(
        label: l10n.startTrip,
        icon: PaperArt.trip,
        onPressed: () => setState(() => _isCheckingMileage = true),
      ),
      _QuickActionCard(
        label: l10n.addExpense,
        icon: PaperArt.receipt,
        onPressed: () => context.go('/expenses/new'),
      ),
      _QuickActionCard(
        label: l10n.parkCar,
        icon: PaperArt.parking,
        onPressed: () => context.go('/parking'),
      ),
      if (hasHandbook)
        _QuickActionCard(
          label: l10n.handbookTitle,
          icon: PaperArt.handbook,
          onPressed: () => context.go('/handbook'),
        ),
      _QuickActionCard(
        label: l10n.finishTrip,
        icon: PaperArt.pigeonCelebrating,
        onPressed: () => context.go('/trips/new'),
      ),
    ];
    return ListView(
      key: const ValueKey('actions_list'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CarAvatar(car: car, size: 68),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        car?.name ?? l10n.quickActionsTitle,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (licensePlate != null && licensePlate.isNotEmpty)
                        Text(licensePlate, style: Theme.of(context).textTheme.titleMedium),
                      if (mileage != null)
                        Row(
                          children: [
                            PaperArt.speedometer.image(24),
                            const SizedBox(width: 6),
                            Flexible(child: Text('$mileage ${car?.milageUnit ?? 'km'}')),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = (constraints.maxWidth / MediaQuery.textScalerOf(context).scale(140))
                .floor()
                .clamp(1, 3);
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final action in actions)
                  SizedBox(
                    width: (constraints.maxWidth - 10 * (columns - 1)) / columns,
                    child: action,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildMileageCheck(int mileage, AppLocalizations l10n) {
    return Center(
      key: const ValueKey('mileage_check'),
      child: SingleChildScrollView(
        child: Column(
          children: [
            PaperArt.speedometer.image(96),
            const SizedBox(height: 24),
            Text(
              l10n.mileageCheck(mileage),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await showAppMessageDialog(
                        context,
                        message: l10n.tempTripNotice,
                        type: AppMessageType.info,
                      );
                      if (!mounted) return;
                      _navigateAfterDialog(
                        () => context.push(
                          '/trips/new',
                          extra: TripFormPreset(
                            type: 'placeholder_free',
                            comment: l10n.tripPlaceholderComment,
                          ),
                        ),
                      );
                    },
                    child: Text(l10n.no),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      await showAppMessageDialog(
                        context,
                        message: l10n.haveNiceTrip,
                        type: AppMessageType.success,
                      );
                      if (!mounted) return;
                      _navigateAfterDialog(() => context.go('/messages'));
                    },
                    child: Text(l10n.yes),
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () => setState(() => _isCheckingMileage = false),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.label, required this.icon, required this.onPressed});

  final String label;
  final PaperArt icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  icon.image(54),
                  const Spacer(),
                  Icon(PaperIcons.arrowRight, size: 18, color: theme.colorScheme.primary),
                ],
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: MediaQuery.textScalerOf(context).scale(46)),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(label, style: theme.textTheme.titleMedium),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
