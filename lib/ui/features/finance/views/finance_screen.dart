import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../bills/view_models/bills_view_model.dart';
import '../../bills/views/bill_sheets.dart';
import '../../bills/views/bills_tab_view.dart';
import '../../payments/view_models/payments_view_model.dart';
import '../../payments/views/payment_sheets.dart';
import '../../payments/views/payments_tab_view.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({
    super.key,
    required this.activeSegment,
    required this.onSegmentChanged,
    required this.billsViewModel,
    required this.paymentsViewModel,
  });

  final int activeSegment; // 0 = Tagihan, 1 = Pembayaran
  final ValueChanged<int> onSegmentChanged;
  final BillsViewModel billsViewModel;
  final PaymentsViewModel paymentsViewModel;

  Future<void> _openCreatePayment(
    BuildContext context, {
    int? prefillBillId,
  }) async {
    final created = await showPaymentCreateSheet(
      context: context,
      viewModel: paymentsViewModel,
      prefillBillId: prefillBillId,
    );
    if (created) {
      await billsViewModel.loadBills();
    }
  }

  void _openBillDetail(BuildContext context, int billId) {
    showBillDetailSheet(
      context: context,
      viewModel: billsViewModel,
      billId: billId,
      onPayBill: (id) {
        onSegmentChanged(1);
        _openCreatePayment(context, prefillBillId: id);
      },
      onViewPayment: (paymentId) {
        onSegmentChanged(1);
        _openPaymentDetail(context, paymentId);
      },
    );
  }

  void _openPaymentDetail(BuildContext context, int paymentId) {
    showPaymentDetailSheet(
      context: context,
      viewModel: paymentsViewModel,
      paymentId: paymentId,
      onViewBill: (billId) {
        onSegmentChanged(0);
        _openBillDetail(context, billId);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (activeSegment == 0) {
            showGenerateBillsDialog(
              context: context,
              viewModel: billsViewModel,
            );
          } else {
            _openCreatePayment(context);
          }
        },
        icon: Icon(
          activeSegment == 0 ? Icons.autorenew_rounded : Icons.add_rounded,
        ),
        label: Text(
          activeSegment == 0 ? 'Generate Tagihan' : 'Catat Pembayaran',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentButton(
                      label: 'Tagihan',
                      selected: activeSegment == 0,
                      onTap: () => onSegmentChanged(0),
                    ),
                  ),
                  Expanded(
                    child: _SegmentButton(
                      label: 'Pembayaran',
                      selected: activeSegment == 1,
                      onTap: () => onSegmentChanged(1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: activeSegment,
              children: [
                BillsTabView(
                  viewModel: billsViewModel,
                  onPayBill: (billId) {
                    onSegmentChanged(1);
                    _openCreatePayment(context, prefillBillId: billId);
                  },
                  onViewPayment: (paymentId) {
                    onSegmentChanged(1);
                    _openPaymentDetail(context, paymentId);
                  },
                ),
                PaymentsTabView(
                  viewModel: paymentsViewModel,
                  onViewBill: (billId) {
                    onSegmentChanged(0);
                    _openBillDetail(context, billId);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.jet : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.slate600,
            ),
          ),
        ),
      ),
    );
  }
}
