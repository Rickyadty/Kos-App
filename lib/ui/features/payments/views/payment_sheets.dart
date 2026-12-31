import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/payment_model.dart';
import '../../../../data/models/room_bill_model.dart';
import '../../../../data/models/tenant_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/toast_helper.dart';
import '../view_models/payments_view_model.dart';

Future<bool> showPaymentCreateSheet({
  required BuildContext context,
  required PaymentsViewModel viewModel,
  int? prefillBillId,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _PaymentCreateSheet(
      viewModel: viewModel,
      prefillBillId: prefillBillId,
    ),
  );
  return result ?? false;
}

class _PaymentCreateSheet extends StatefulWidget {
  const _PaymentCreateSheet({
    required this.viewModel,
    this.prefillBillId,
  });

  final PaymentsViewModel viewModel;
  final int? prefillBillId;

  @override
  State<_PaymentCreateSheet> createState() => _PaymentCreateSheetState();
}

class _PaymentCreateSheetState extends State<_PaymentCreateSheet> {
  final _keteranganController = TextEditingController();

  List<RoomBillModel> _bills = const [];
  List<TenantModel> _tenants = const [];
  Set<int> _roomResidentIds = const {};

  bool _loadingOptions = true;
  bool _saving = false;

  int? _selectedBillId;
  int? _selectedTenantId;
  String _tanggalBayar = getTodayString();

  String? _generalError;
  Map<String, List<String>> _fieldErrors = const {};

  RoomBillModel? get _selectedBill =>
      _bills.where((b) => b.id == _selectedBillId).cast<RoomBillModel?>().firstOrNull;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    try {
      final options = await widget.viewModel.loadFormOptions();
      if (!mounted) return;
      setState(() {
        _bills = options.unpaidBills;
        _tenants = options.activeTenants;
        _loadingOptions = false;
      });

      if (widget.prefillBillId != null) {
        final exists = _bills.any((b) => b.id == widget.prefillBillId);
        if (exists) {
          await _onBillSelected(widget.prefillBillId);
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _generalError = 'Gagal memuat data pilihan.';
        _loadingOptions = false;
      });
    }
  }

  Future<void> _onBillSelected(int? billId) async {
    final bill =
        _bills.where((b) => b.id == billId).cast<RoomBillModel?>().firstOrNull;

    setState(() {
      _selectedBillId = billId;
      _fieldErrors = Map.of(_fieldErrors)..remove('room_bill_id');
      _roomResidentIds = const {};
      _selectedTenantId = null;
      _keteranganController.text =
          bill != null ? 'Pembayaran kos ${formatPeriode(bill.periode)}' : '';
    });

    if (bill != null) {
      final residents =
          await widget.viewModel.getActiveResidentIdsForRoom(bill.roomId);
      if (!mounted || _selectedBillId != billId) return;
      setState(() {
        _roomResidentIds = residents;
        final matching = _tenants.where((t) => residents.contains(t.id)).toList();
        if (matching.length == 1) {
          _selectedTenantId = matching.first.id;
        }
      });
    }
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_tanggalBayar) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _tanggalBayar = formatDateIso(picked));
    }
  }

  String? _fieldError(String key) {
    final list = _fieldErrors[key];
    return (list != null && list.isNotEmpty) ? list.first : null;
  }

  List<TenantModel> get _sortedTenants {
    if (_roomResidentIds.isEmpty) return _tenants;
    final residents =
        _tenants.where((t) => _roomResidentIds.contains(t.id)).toList();
    final others =
        _tenants.where((t) => !_roomResidentIds.contains(t.id)).toList();
    return [...residents, ...others];
  }

  Future<void> _submit() async {
    final errs = <String, List<String>>{};
    final bill = _selectedBill;
    if (bill == null) {
      errs['room_bill_id'] = ['Tagihan wajib dipilih.'];
    }
    if (_selectedTenantId == null) {
      errs['payer_tenant_id'] = ['Tenant pembayar wajib dipilih.'];
    }
    if (errs.isNotEmpty) {
      setState(() {
        _fieldErrors = errs;
        _generalError = null;
      });
      return;
    }

    final tenant = _tenants
        .where((t) => t.id == _selectedTenantId)
        .cast<TenantModel?>()
        .firstOrNull;

    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Konfirmasi Pembayaran Tunai',
      message:
          'Kamar: Kamar ${bill!.room?.nomorKamar ?? '-'}\n'
          'Penghuni: ${tenant?.name ?? '-'}\n'
          'Periode: ${formatPeriode(bill.periode)}\n'
          'Nominal: ${formatCurrency(bill.jumlahTagihan)}\n'
          'Tanggal: ${formatDate(_tanggalBayar)}\n\n'
          'Catat pembayaran tunai sekarang?',
      confirmText: 'Ya, Bayar Tunai',
      variant: ConfirmVariant.success,
    );

    if (!confirmed || !mounted) return;

    setState(() {
      _saving = true;
      _generalError = null;
      _fieldErrors = const {};
    });

    try {
      await widget.viewModel.createPayment(
        roomBillId: bill.id,
        payerTenantId: _selectedTenantId!,
        jumlahBayar: bill.jumlahTagihan,
        tanggalBayar: _tanggalBayar,
        keterangan: _keteranganController.text.trim(),
      );
      if (!mounted) return;
      showAppToast(
        context,
        'Pembayaran berhasil dicatat.',
        type: ToastType.success,
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 422) {
        setState(() {
          _fieldErrors = e.fieldErrors;
          _generalError = e.fieldErrors.isEmpty ? e.message : null;
        });
      } else {
        setState(() => _generalError = e.message);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _generalError = 'Gagal mencatat pembayaran.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bill = _selectedBill;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        builder: (context, scrollController) {
          return Column(
            children: [
              const SheetDragHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Catat Pembayaran',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.jet,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: _loadingOptions
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(20),
                        children: [
                          if (_generalError != null) ...[
                            Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.roseBg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                _generalError!,
                                style: const TextStyle(
                                  color: AppColors.roseText,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          DropdownButtonFormField<int>(
                            initialValue: _selectedBillId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Pilih Tagihan Belum Lunas *',
                              errorText: _fieldError('room_bill_id'),
                            ),
                            items: _bills
                                .map(
                                  (b) => DropdownMenuItem(
                                    value: b.id,
                                    child: Text(
                                      'Kamar ${b.room?.nomorKamar ?? b.roomId} · ${formatPeriode(b.periode)} (${formatCurrency(b.jumlahTagihan)})',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: _onBillSelected,
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<int>(
                            initialValue: _selectedTenantId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Tenant Pembayar *',
                              helperText: _roomResidentIds.isNotEmpty
                                  ? 'Penghuni aktif kamar ditampilkan paling atas.'
                                  : null,
                              errorText: _fieldError('payer_tenant_id'),
                            ),
                            items: _sortedTenants.map((t) {
                              final isResident = _roomResidentIds.contains(t.id);
                              return DropdownMenuItem(
                                value: t.id,
                                child: Text(
                                  '${isResident ? '★ ' : ''}${t.name} (${t.noHp})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (v) {
                              setState(() {
                                _selectedTenantId = v;
                                _fieldErrors = Map.of(_fieldErrors)
                                  ..remove('payer_tenant_id');
                              });
                            },
                          ),
                          const SizedBox(height: 14),
                          InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Jumlah Bayar (Otomatis)',
                              fillColor: AppColors.slate100,
                              helperText:
                                  'Nominal terkunci otomatis sesuai tagihan.',
                              errorText: _fieldError('jumlah_bayar'),
                            ),
                            child: Text(
                              bill != null
                                  ? formatCurrency(bill.jumlahTagihan)
                                  : 'Rp 0',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.jet,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Tanggal Bayar *',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: _pickDate,
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.black.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 17,
                                    color: AppColors.slate600,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    formatDate(_tanggalBayar),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.jet,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _keteranganController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Keterangan',
                              hintText: 'Catatan tambahan (opsional)...',
                              alignLabelWithHint: true,
                            ),
                          ),
                        ],
                      ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed:
                            (_saving || _loadingOptions) ? null : _submit,
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Lanjutkan Pembayaran'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> showPaymentDetailSheet({
  required BuildContext context,
  required PaymentsViewModel viewModel,
  required int paymentId,
  required ValueChanged<int> onViewBill,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _PaymentDetailSheet(
      viewModel: viewModel,
      paymentId: paymentId,
      onViewBill: (billId) {
        Navigator.of(ctx).pop();
        onViewBill(billId);
      },
    ),
  );
}

class _PaymentDetailSheet extends StatefulWidget {
  const _PaymentDetailSheet({
    required this.viewModel,
    required this.paymentId,
    required this.onViewBill,
  });

  final PaymentsViewModel viewModel;
  final int paymentId;
  final ValueChanged<int> onViewBill;

  @override
  State<_PaymentDetailSheet> createState() => _PaymentDetailSheetState();
}

class _PaymentDetailSheetState extends State<_PaymentDetailSheet> {
  PaymentModel? _payment;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await widget.viewModel.getPaymentDetail(widget.paymentId);
      if (!mounted) return;
      setState(() {
        _payment = p;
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
        _error = 'Gagal memuat detail pembayaran.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.68,
      minChildSize: 0.45,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        if (_loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_error != null || _payment == null) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetDragHandle(),
                const SizedBox(height: 16),
                Text(
                  _error ?? 'Data pembayaran tidak ditemukan.',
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

        final p = _payment!;
        return Column(
          children: [
            const SheetDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Detail Pembayaran',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.jet,
                      ),
                    ),
                  ),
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
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.emeraldBg.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    color: AppColors.emeraldText,
                                    size: 16,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'PEMBAYARAN DITERIMA',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.emeraldText,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                formatCurrency(p.jumlahBayar),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.jet,
                                ),
                              ),
                              Text(
                                'Tanggal: ${formatDate(p.tanggalBayar)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.slate600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'ID Transaksi',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: AppColors.slate500,
                              ),
                            ),
                            Text(
                              '#PAY-${p.id}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.jet,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: InfoTile(
                          label: 'Kamar',
                          value:
                              'Kamar ${p.roomBill?.room?.nomorKamar ?? '-'}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InfoTile(
                          label: 'Periode Tagihan',
                          value: formatPeriode(p.roomBill?.periode),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: InfoTile(
                          label: 'Pembayar (Tenant)',
                          value: p.payer?.name ?? '-',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InfoTile(
                          label: 'Diterima Oleh',
                          value: p.receiver?.name ?? '-',
                        ),
                      ),
                    ],
                  ),
                  if (p.keterangan != null && p.keterangan!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    InfoTile(label: 'Keterangan', value: p.keterangan!),
                  ],
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => widget.onViewBill(p.roomBillId),
                  icon: const Icon(Icons.receipt_long_rounded, size: 18),
                  label: const Text('Lihat Tagihan Terkait'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
