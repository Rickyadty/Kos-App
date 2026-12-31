import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_tab_stack.dart';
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
    final p = context.palette;
    final isDark = context.isDark;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: p.canvas,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: kFloatingNavBottomClearance + bottomPad),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.0).animate(animation),
              child: child,
            ),
          ),
          child: FloatingActionButton.extended(
            key: ValueKey(activeSegment),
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
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: LiquidGlassLens(
              style: LiquidGlassStyle(
                shape: const LiquidGlassShape(
                  cornerStyle:
                      LiquidGlassCornerStyle.continuousRoundedRectangle,
                  cornerRadius: 100,
                ),
                specular: const LiquidGlassLight.specular(),
                color: isDark
                    ? const Color(0xA618181C)
                    : const Color(0xB8FFFFFF),
                saturation: isDark ? 1.3 : 1.4,
                blur: 3.0,
                refractionIndex: 1.12,
                refractionWidth: 12,
                shadow: LiquidGlassShadow(
                  blur: 18,
                  opacity: isDark ? 0.3 : 0.08,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final pillWidth = constraints.maxWidth / 2;
                    return Stack(
                      children: [
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          alignment: activeSegment == 0
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: Container(
                            width: pillWidth,
                            height: 40,
                            decoration: BoxDecoration(
                              color: p.accent,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: isDark ? 0.3 : 0.14),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Row(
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
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedTabStack(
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
    final p = context.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 40,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 220),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? p.onAccent : p.textSecondary,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
