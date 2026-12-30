import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/extensions/exception_extensions.dart';
import '../../../core/theme/paper_icons.dart';
import '../../../data/api/booking_api.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/car_blackout.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/booking_provider.dart';
import '../../../providers/car_provider.dart';
import '../../widgets/common/async_value_widget.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/friendly_empty_state.dart';
import '../../widgets/common/page_header.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final carId = ref.watch(selectedCarIdProvider);
    final l10n = AppLocalizations.of(context)!;

    if (carId == null) {
      return Center(child: Text(l10n.noCarSelected));
    }

    final bookingsAsync = ref.watch(bookingsProvider(carId));

    return Scaffold(
      body: Column(
        children: [
          PageHeader(icon: PaperArt.calendar, title: l10n.bookingsTitle),
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(icon: const Icon(PaperIcons.calendarDays), text: l10n.bookingsCalendar),
              Tab(icon: const Icon(PaperIcons.list), text: l10n.bookingsList),
            ],
          ),
          Expanded(
            child: AsyncValueWidget(
              value: bookingsAsync,
              data: (collection) {
                final bookings = collection.members;
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _CalendarTab(
                      bookings: bookings,
                      carId: carId,
                      focusedDay: _focusedDay,
                      selectedDay: _selectedDay,
                      onDaySelected: (selected, focused) {
                        setState(() {
                          _selectedDay = selected;
                          _focusedDay = focused;
                        });
                      },
                    ),
                    _ListTab(bookings: bookings, carId: carId),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/bookings/new'),
        child: const Icon(PaperIcons.plus),
      ),
    );
  }
}

class _CalendarTab extends ConsumerWidget {
  const _CalendarTab({
    required this.bookings,
    required this.carId,
    required this.focusedDay,
    required this.selectedDay,
    required this.onDaySelected,
  });

  final List<Booking> bookings;
  final int carId;
  final DateTime focusedDay;
  final DateTime? selectedDay;
  final void Function(DateTime, DateTime) onDaySelected;

  List<Booking> _eventsForDay(DateTime day) {
    return bookings.where((b) {
      return (b.startTime.isBefore(day.add(const Duration(days: 1))) && b.endTime.isAfter(day));
    }).toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availability = ref.watch(carBlackoutsProvider(carId));
    final blackouts = availability.value ?? const <CarBlackout>[];
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();

    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: TableCalendar<Booking>(
              headerStyle: HeaderStyle(
                leftChevronIcon: const Icon(PaperIcons.chevronLeft, size: 16),
                rightChevronIcon: const Icon(PaperIcons.chevronRight, size: 16),
                titleTextStyle: Theme.of(context).textTheme.titleMedium!,
                formatButtonVisible: false,
                titleCentered: true,
              ),
              daysOfWeekHeight: 26,
              rowHeight: 44,
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(color: colors.primary, fontWeight: FontWeight.bold),
                weekendStyle: TextStyle(color: colors.secondary, fontWeight: FontWeight.bold),
              ),
              firstDay: DateTime.utc(2020),
              lastDay: DateTime.utc(2030),
              focusedDay: focusedDay,
              locale: locale,
              selectedDayPredicate: (day) => isSameDay(selectedDay, day),
              eventLoader: _eventsForDay,
              calendarBuilders: CalendarBuilders<Booking>(
                rangeHighlightBuilder: (context, day, _) {
                  if (!blackouts.any((period) => period.contains(day))) {
                    return null;
                  }
                  return Container(
                    color: colors.surfaceContainerHighest,
                    alignment: AlignmentDirectional.topEnd,
                    child: Icon(
                      PaperIcons.lock,
                      size: 12,
                      color: colors.onSurfaceVariant,
                      semanticLabel: l10n.carUnavailable,
                    ),
                  );
                },
              ),
              onDaySelected: onDaySelected,
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: colors.tertiaryContainer,
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(
                  color: colors.onTertiaryContainer,
                  fontWeight: FontWeight.bold,
                ),
                selectedDecoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                selectedTextStyle: TextStyle(color: colors.onPrimary, fontWeight: FontWeight.bold),
                outsideTextStyle: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
                weekendTextStyle: TextStyle(color: colors.secondary),
                markerDecoration: BoxDecoration(color: colors.secondary, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
        if (availability.isLoading) const LinearProgressIndicator(),
        if (availability.hasError)
          ListTile(
            title: Text(availability.error!.toLocalizedMessage(context)),
            trailing: TextButton(
              onPressed: () => ref.invalidate(carBlackoutsProvider(carId)),
              child: Text(l10n.retry),
            ),
          ),
        if (selectedDay != null) ...[
          const Divider(),
          for (final period in blackouts.where((p) => p.contains(selectedDay!)))
            Card(
              color: colors.surfaceContainerHighest,
              child: ListTile(
                leading: const Icon(PaperIcons.lock),
                title: Text(l10n.carUnavailable),
                subtitle: period.reason == null ? null : Text(period.reason!),
              ),
            ),
          ..._eventsForDay(selectedDay!).map((b) {
            return Card(
              margin: const EdgeInsets.fromLTRB(12, 4, 16, 8),
              child: ListTile(
                title: Text(b.purpose ?? 'Booking'),
                subtitle: Text(
                  '${DateFormat.Hm(locale).format(b.startTime)} – '
                  '${DateFormat.Hm(locale).format(b.endTime)}',
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _ListTab extends ConsumerWidget {
  const _ListTab({required this.bookings, required this.carId});

  final List<Booking> bookings;
  final int carId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    if (bookings.isEmpty) {
      return FriendlyEmptyState(
        icon: PaperArt.pigeonSleeping,
        title: l10n.noBookings,
        actionLabel: l10n.newBooking,
        onAction: () => context.push('/bookings/new'),
      );
    }
    final locale = Localizations.localeOf(context).toString();
    final fmt = DateFormat.MMMd(locale).add_Hm();
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final b = bookings[index];
        return Card(
          margin: const EdgeInsets.fromLTRB(12, 4, 16, 8),
          child: ListTile(
            title: Text(b.purpose ?? 'Booking by ${b.user?.name ?? 'Unknown'}'),
            subtitle: Text('${fmt.format(b.startTime)} – ${fmt.format(b.endTime)}'),
            trailing: IconButton(
              icon: const Icon(PaperIcons.penToSquare),
              onPressed: () => context.push('/bookings/${b.id}/edit'),
            ),
            onLongPress: () async {
              final confirmed = await showConfirmDialog(
                context,
                title: l10n.deleteBooking,
                message: l10n.deleteBookingConfirm,
                confirmLabel: l10n.delete,
              );
              if (confirmed) {
                await ref.read(bookingApiProvider).deleteBooking(b.id);
                ref.invalidate(bookingsProvider(carId));
              }
            },
          ),
        );
      },
    );
  }
}
