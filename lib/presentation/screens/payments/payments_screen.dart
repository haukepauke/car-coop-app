import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/paper_icons.dart';
import '../../../data/api/payment_api.dart';
import '../../../data/models/user_ref.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/car_provider.dart';
import '../../../providers/payment_provider.dart';
import '../../widgets/common/async_value_widget.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/friendly_empty_state.dart';
import '../../widgets/common/page_header.dart';

class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toString();
    final carId = ref.watch(selectedCarIdProvider);
    final l10n = AppLocalizations.of(context)!;

    if (carId == null) return Center(child: Text(l10n.noCarSelected));

    final paymentsAsync = ref.watch(paymentsProvider(carId));
    final members = ref.watch(selectedCarProvider)?.members ?? [];
    final currencyFmt = NumberFormat.currency(symbol: '€');
    final dateFmt = DateFormat.yMMMd(locale);

    String userName(UserRef? userRef) {
      if (userRef == null) return '?';
      final match = members.where((m) => m.id == userRef.id).firstOrNull;
      final name = match?.name ?? userRef.name;
      return name.isNotEmpty ? name : '?';
    }

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(icon: PaperArt.wallet, title: l10n.paymentsTitle),
          Expanded(
            child: AsyncValueWidget(
              value: paymentsAsync,
              data: (collection) {
                final payments = collection.members;
                if (payments.isEmpty) {
                  return FriendlyEmptyState(
                    icon: PaperArt.pigeonSleeping,
                    title: l10n.noPayments,
                    actionLabel: l10n.newPayment,
                    onAction: () => context.push('/payments/new'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: payments.length,
                  itemBuilder: (context, index) {
                    final p = payments[index];
                    return Card(
                      margin: const EdgeInsets.fromLTRB(12, 4, 16, 8),
                      child: ListTile(
                        title: Text(currencyFmt.format(p.amount)),
                        subtitle: Text(
                          '${userName(p.paidBy)} → ${userName(p.paidTo)}\n${dateFmt.format(p.date)}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(PaperIcons.penToSquare),
                          onPressed: () => context.push('/payments/${p.id}/edit'),
                        ),
                        onLongPress: () async {
                          final confirmed = await showConfirmDialog(
                            context,
                            title: l10n.deletePayment,
                            message: l10n.deletePaymentConfirm,
                            confirmLabel: l10n.delete,
                          );
                          if (confirmed) {
                            await ref.read(paymentApiProvider).deletePayment(p.id);
                            ref.invalidate(paymentsProvider(carId));
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/payments/new'),
        child: const Icon(PaperIcons.plus),
      ),
    );
  }
}
