import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/room_bill_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/month_picker_dialog.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/toast_helper.dart';
import '../view_models/bills_view_model.dart';

Future<void> showGenerateBillsDialog({
  required BuildContext context,
  required BillsViewModel viewModel,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _GenerateBillsDialog(viewModel: viewModel),
  );
}

class _GenerateBillsDialog extends StatefulWidget {
  const _GenerateBillsDialog({required this.viewModel});

  final BillsViewModel viewModel;

  @override
  State<_GenerateBillsDialog> createState() => _GenerateBillsDialogState();
}

class _GenerateBillsDialogState extends State<_GenerateBillsDialog> {
  String _periode = getCurrentPeriode();
  bool _generating = false;

  Future<void> _pickPeriode() async {
    final picked = await showMonthPickerDialog(
      context: context,
      initialPeriode: _periode,
      title: 'Pilih Periode Tagihan',
    );
    if (picked != null && mounted) {
      setState(() => _periode = picked);
    }
  }

  Future<void> _submit() async {
    setState(() => _generating = true);
    try {
      final result = await widget.viewModel.generateBills(_periode);
      if (!mounted) return;
      showAppToast(
        context,
        'Generate berhasil! ${result.totalGenerated} tagihan dibuat, ${result.totalSkipped} dilewati.',
        type: ToastType.success,
      );
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      showAppToast(context, e.message, type: ToastType.error);
      setState(() => _generating = false);
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        'Gagal generate tagihan.',
        type: ToastType.error,
      );
      setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Generate Tagihan Bulanan',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: AppColors.jet,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Generate tagihan untuk semua kamar yang memiliki penghuni aktif pada periode yang dipilih. Kamar kosong dan tagihan yang sudah ada akan dilewati otomatis.',
            style: TextStyle(fontSize: 13, color: AppColors.slate600),
          ),
          const SizedBox(height: 16),
          const Text(
            'Periode *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slate600,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: _generating ? null : _pickPeriode,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.black.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_rounded,
                    size: 18,
                    color: AppColors.slate600,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      formatPeriode(_periode),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.jet,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_drop_down_rounded,
                    color: AppColors.slate500,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: _generating ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _generating ? null : _submit,
          child: _generating
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Generate'),
        ),
      ],
    );
  }
}

Future<void> showBillDetailSheet({
  required BuildContext context,
  required BillsViewModel viewModel,
  required int billId,
  required ValueChanged<int> onPayBill,
  required ValueChanged<int> onViewPayment,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _BillDetailSheet(
      viewModel: viewModel,
      billId: billId,
      onPayBill: (id) {
        Navigator.of(ctx).pop();
        onPayBill(id);
      },
      onViewPayment: (pid) {
        Navigator.of(ctx).pop();
        onViewPayment(pid);
      },
    ),
  );
}

class _BillDetailSheet extends StatefulWidget {
  const _BillDetailSheet({
    required this.viewModel,
    required this.billId,
    required this.onPayBill,
    required this.onViewPayment,
  });

  final BillsViewModel viewModel;
  final int billId;
  final ValueChanged<int> onPayBill;
  final ValueChanged<int> onViewPayment;

  @override
  State<_BillDetailSheet> createState() => _BillDetailSheetState();
}

class _BillDetailSheetState extends State<_BillDetailSheet> {
  RoomBillModel? _bill;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final bill = await widget.viewModel.getBillDetail(widget.billId);
      if (!mounted) return;
      setState(() {
        _bill = bill;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat detail tagihan.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        if (_loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_error != null || _bill == null) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetDragHandle(),
                const SizedBox(height: 16),
                Text(
                  _error ?? 'Data tagihan tidak ditemukan.',
                  style: const TextStyle(color: AppColors.roseText),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          );
        }

        final bill = _bill!;
        final overdue = isBillOverdue(bill.jatuhTempo, bill.status);
        final payment = bill.payment;

        return Column(
          children: [
            const SheetDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Detail Tagihan',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.jet,
                      ),
                    ),
                  ),
                  StatusBadge(status: bill.status),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: InfoTile(
                          label: 'Kamar',
                          value: 'Kamar ${bill.room?.nomorKamar ?? '-'}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InfoTile(
                          label: 'Periode',
                          value: formatPeriode(bill.periode),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: InfoTile(
                          label: 'Jumlah Tagihan',
                          value: formatCurrency(bill.jumlahTagihan),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InfoTile(
                          label: 'Jatuh Tempo',
                          value:
                              '${formatDate(bill.jatuhTempo)}${overdue ? ' (Terlambat)' : ''}',
                          valueColor: overdue ? AppColors.rose : AppColors.jet,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (payment != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldBg.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.emerald.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.emeraldText,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Sudah Dibayar',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.emeraldText,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Pembayar: ${payment.payer?.name ?? '-'}',
                            style: const TextStyle(fontSize: 13),
                          ),
                          Text(
                            'Jumlah Bayar: ${formatCurrency(payment.jumlahBayar)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.emeraldText,
                            ),
                          ),
                          Text(
                            'Tanggal Bayar: ${formatDate(payment.tanggalBayar)}',
                            style: const TextStyle(fontSize: 13),
                          ),
                          Text(
                            'Diterima Oleh: ${payment.receiver?.name ?? '-'}',
                            style: const TextStyle(fontSize: 13),
                          ),
                          if (payment.keterangan != null &&
                              payment.keterangan!.isNotEmpty)
                            Text(
                              'Keterangan: ${payment.keterangan}',
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => widget.onViewPayment(payment.id),
                            icon: const Icon(Icons.receipt_rounded, size: 16),
                            label: const Text('Lihat Detail Pembayaran'),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Tagihan belum dibayar.',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.slate600,
                              ),
                            ),
                          ),
                          FilledButton(
                            onPressed: () => widget.onPayBill(bill.id),
                            child: const Text('Catat Pembayaran'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
