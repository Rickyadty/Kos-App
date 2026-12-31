import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/payment_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/month_picker_dialog.dart';
import '../../../core/widgets/section_widgets.dart';
import '../view_models/payments_view_model.dart';
import 'payment_sheets.dart';

class PaymentsTabView extends StatefulWidget {
  const PaymentsTabView({
    super.key,
    required this.viewModel,
    required this.onViewBill,
  });

  final PaymentsViewModel viewModel;
  final ValueChanged<int> onViewBill;

  @override
  State<PaymentsTabView> createState() => _PaymentsTabViewState();
}

class _PaymentsTabViewState extends State<PaymentsTabView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadPayments();
  }

  Future<void> _pickBulan() async {
    final picked = await showMonthPickerDialog(
      context: context,
      initialPeriode: widget.viewModel.bulanFilter.isNotEmpty
          ? widget.viewModel.bulanFilter
          : getCurrentPeriode(),
      title: 'Filter Bulan Pembayaran',
    );
    if (picked != null) {
      widget.viewModel.setBulanFilter(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Column(
          children: [
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                children: [
                  FilterPillChip(
                    label: vm.bulanFilter.isNotEmpty
                        ? formatPeriode(vm.bulanFilter)
                        : 'Filter Bulan',
                    icon: Icons.calendar_month_rounded,
                    selected: vm.bulanFilter.isNotEmpty,
                    onTap: _pickBulan,
                  ),
                  if (vm.bulanFilter.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    ActionChip(
                      label: const Text(
                        'Reset',
                        style: TextStyle(fontSize: 12),
                      ),
                      onPressed: () => vm.setBulanFilter(''),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: vm.isLoading && vm.payments.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : vm.error != null && vm.payments.isEmpty
                      ? ErrorView(
                          message: vm.error!,
                          onRetry: vm.loadPayments,
                        )
                      : vm.payments.isEmpty
                          ? const EmptyState(
                              icon: Icons.payments_outlined,
                              title: 'Belum ada pembayaran',
                              description:
                                  'Belum ada riwayat pembayaran tagihan.',
                            )
                          : RefreshIndicator(
                              onRefresh: vm.loadPayments,
                              color: AppColors.jet,
                              child: ListView.separated(
                                padding: EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  kFloatingNavBottomClearance +
                                      MediaQuery.paddingOf(context).bottom +
                                      84,
                                ),
                                itemCount:
                                    vm.payments.length + (vm.hasMore ? 1 : 0),
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  if (index == vm.payments.length) {
                                    return Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        child: OutlinedButton(
                                          onPressed: vm.isLoadingMore
                                              ? null
                                              : vm.loadMore,
                                          child: vm.isLoadingMore
                                              ? const SizedBox(
                                                  width: 16,
                                                  height: 16,
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                  ),
                                                )
                                              : const Text('Muat Lebih Banyak'),
                                        ),
                                      ),
                                    );
                                  }

                                  final p = vm.payments[index];
                                  return _PaymentCard(
                                    payment: p,
                                    onTap: () => showPaymentDetailSheet(
                                      context: context,
                                      viewModel: vm,
                                      paymentId: p.id,
                                      onViewBill: widget.onViewBill,
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        );
      },
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.payment,
    required this.onTap,
  });

  final PaymentModel payment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.emeraldBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.emeraldText,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kamar ${payment.roomBill?.room?.nomorKamar ?? '-'} · ${payment.payer?.name ?? '-'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.jet,
                  ),
                ),
                Text(
                  '${formatPeriode(payment.roomBill?.periode)} · ${formatDate(payment.tanggalBayar)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.slate500,
                  ),
                ),
                Text(
                  'Diterima: ${payment.receiver?.name ?? '-'}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.slate400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatCurrency(payment.jumlahBayar),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColors.emeraldText,
            ),
          ),
        ],
      ),
    );
  }
}
