import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/room_bill_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/month_picker_dialog.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/status_badge.dart';
import '../view_models/bills_view_model.dart';
import 'bill_sheets.dart';

class BillsTabView extends StatefulWidget {
  const BillsTabView({
    super.key,
    required this.viewModel,
    required this.onPayBill,
    required this.onViewPayment,
  });

  final BillsViewModel viewModel;
  final ValueChanged<int> onPayBill;
  final ValueChanged<int> onViewPayment;

  @override
  State<BillsTabView> createState() => _BillsTabViewState();
}

class _BillsTabViewState extends State<BillsTabView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadBills();
  }

  Future<void> _pickFilterPeriode() async {
    final picked = await showMonthPickerDialog(
      context: context,
      initialPeriode: widget.viewModel.periodeFilter.isNotEmpty
          ? widget.viewModel.periodeFilter
          : getCurrentPeriode(),
      title: 'Filter Periode',
    );
    if (picked != null) {
      widget.viewModel.setPeriodeFilter(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final hasFilter =
            vm.periodeFilter.isNotEmpty || vm.statusFilter.isNotEmpty;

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
                    label: vm.periodeFilter.isNotEmpty
                        ? formatPeriode(vm.periodeFilter)
                        : 'Pilih Periode',
                    icon: Icons.calendar_month_rounded,
                    selected: vm.periodeFilter.isNotEmpty,
                    onTap: _pickFilterPeriode,
                  ),
                  const SizedBox(width: 8),
                  FilterPillChip(
                    label: 'Semua Status',
                    selected: vm.statusFilter.isEmpty,
                    onTap: () => vm.setStatusFilter(''),
                  ),
                  const SizedBox(width: 8),
                  FilterPillChip(
                    label: 'Belum Bayar',
                    selected: vm.statusFilter == 'belum_bayar',
                    onTap: () => vm.setStatusFilter('belum_bayar'),
                  ),
                  const SizedBox(width: 8),
                  FilterPillChip(
                    label: 'Lunas',
                    selected: vm.statusFilter == 'lunas',
                    onTap: () => vm.setStatusFilter('lunas'),
                  ),
                  if (hasFilter) ...[
                    const SizedBox(width: 8),
                    ActionChip(
                      label: const Text(
                        'Reset',
                        style: TextStyle(fontSize: 12),
                      ),
                      onPressed: vm.resetFilters,
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: vm.isLoading && vm.bills.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : vm.error != null && vm.bills.isEmpty
                      ? ErrorView(message: vm.error!, onRetry: vm.loadBills)
                      : vm.bills.isEmpty
                          ? EmptyState(
                              icon: Icons.receipt_long_outlined,
                              title: 'Belum ada tagihan',
                              description:
                                  'Generate tagihan bulanan untuk kamar berpenghuni aktif.',
                              action: FilledButton.icon(
                                onPressed: () => showGenerateBillsDialog(
                                  context: context,
                                  viewModel: vm,
                                ),
                                icon: const Icon(Icons.autorenew_rounded),
                                label: const Text('Generate Tagihan'),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: vm.loadBills,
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
                                    vm.bills.length + (vm.hasMore ? 1 : 0),
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  if (index == vm.bills.length) {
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

                                  final bill = vm.bills[index];
                                  return _BillCard(
                                    bill: bill,
                                    onDetail: () => showBillDetailSheet(
                                      context: context,
                                      viewModel: vm,
                                      billId: bill.id,
                                      onPayBill: widget.onPayBill,
                                      onViewPayment: widget.onViewPayment,
                                    ),
                                    onPay: () => widget.onPayBill(bill.id),
                                    onViewPayment: bill.payment != null
                                        ? () => widget
                                            .onViewPayment(bill.payment!.id)
                                        : null,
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

class _BillCard extends StatelessWidget {
  const _BillCard({
    required this.bill,
    required this.onDetail,
    required this.onPay,
    this.onViewPayment,
  });

  final RoomBillModel bill;
  final VoidCallback onDetail;
  final VoidCallback onPay;
  final VoidCallback? onViewPayment;

  @override
  Widget build(BuildContext context) {
    final overdue = isBillOverdue(bill.jatuhTempo, bill.status);

    return AppCard(
      onTap: onDetail,
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kamar ${bill.room?.nomorKamar ?? '-'}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.jet,
                      ),
                    ),
                    Text(
                      formatPeriode(bill.periode),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: bill.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatCurrency(bill.jumlahTagihan),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.jet,
                ),
              ),
              Text(
                'Jatuh tempo: ${formatDate(bill.jatuhTempo)}${overdue ? ' !' : ''}',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: overdue ? FontWeight.w700 : FontWeight.w500,
                  color: overdue ? AppColors.rose : AppColors.slate500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: onDetail,
                child: const Text('Detail'),
              ),
              if (bill.status == 'belum_bayar') ...[
                const SizedBox(width: 6),
                FilledButton.tonalIcon(
                  onPressed: onPay,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emeraldBg,
                    foregroundColor: AppColors.emeraldText,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  icon: const Icon(Icons.payments_rounded, size: 15),
                  label: const Text(
                    'Bayar',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ] else if (onViewPayment != null) ...[
                const SizedBox(width: 6),
                TextButton(
                  onPressed: onViewPayment,
                  child: const Text('Lihat Bayar'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
