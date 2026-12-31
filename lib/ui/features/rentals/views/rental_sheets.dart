import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/rental_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/toast_helper.dart';
import '../view_models/rentals_view_model.dart';

Future<bool> showCheckoutDialog({
  required BuildContext context,
  required RentalsViewModel viewModel,
  required RentalModel rental,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => _CheckoutDialog(
      viewModel: viewModel,
      rental: rental,
    ),
  );
  return result ?? false;
}

class _CheckoutDialog extends StatefulWidget {
  const _CheckoutDialog({
    required this.viewModel,
    required this.rental,
  });

  final RentalsViewModel viewModel;
  final RentalModel rental;

  @override
  State<_CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<_CheckoutDialog> {
  String _checkoutDate = getTodayString();
  bool _submitting = false;

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_checkoutDate) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _checkoutDate = formatDateIso(picked));
    }
  }

  Future<void> _confirm() async {
    setState(() => _submitting = true);
    try {
      await widget.viewModel.checkoutRental(
        id: widget.rental.id,
        tanggalKeluar: _checkoutDate,
      );
      if (!mounted) return;
      showAppToast(
        context,
        'Checkout berhasil untuk ${widget.rental.tenant?.name ?? 'penghuni'}.',
        type: ToastType.success,
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      showAppToast(context, e.message, type: ToastType.error);
      setState(() => _submitting = false);
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, 'Gagal checkout.', type: ToastType.error);
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Proses Checkout',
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.amberBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Checkout ${widget.rental.tenant?.name ?? '-'} dari Kamar ${widget.rental.room?.nomorKamar ?? '-'}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.amberText,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Tanggal Keluar',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slate600,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: _submitting ? null : _pickDate,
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
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: AppColors.slate600,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    formatDate(_checkoutDate),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.jet,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _confirm,
          style: FilledButton.styleFrom(backgroundColor: AppColors.emerald),
          child: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Konfirmasi Checkout'),
        ),
      ],
    );
  }
}

Future<void> showRentalDetailSheet({
  required BuildContext context,
  required RentalsViewModel viewModel,
  required RentalModel rental,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _RentalDetailSheet(
      viewModel: viewModel,
      rental: rental,
    ),
  );
}

class _RentalDetailSheet extends StatelessWidget {
  const _RentalDetailSheet({
    required this.viewModel,
    required this.rental,
  });

  final RentalsViewModel viewModel;
  final RentalModel rental;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetDragHandle(),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Detail Hunian',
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
          const Divider(),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: InfoTile(
                  label: 'Penghuni',
                  value: rental.tenant?.name ?? '-',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InfoTile(
                  label: 'Kamar',
                  value: 'Kamar ${rental.room?.nomorKamar ?? '-'}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InfoTile(
                  label: 'Harga Bulanan',
                  value: formatCurrency(rental.room?.hargaBulanan),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InfoTile(
                  label: 'Lantai',
                  value: rental.room != null ? 'Lantai ${rental.room!.lantai}' : '-',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InfoTile(
                  label: 'Tanggal Masuk',
                  value: formatDate(rental.tanggalMasuk),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InfoTile(
                  label: 'Tanggal Keluar',
                  value: rental.tanggalKeluar != null
                      ? formatDate(rental.tanggalKeluar)
                      : '—',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context: context,
                    title: 'Hapus Hunian',
                    message: 'Apakah Anda yakin ingin menghapus data hunian ini?',
                    confirmText: 'Ya, Hapus',
                    variant: ConfirmVariant.danger,
                  );
                  if (!ok || !context.mounted) return;
                  try {
                    await viewModel.deleteRental(rental.id);
                    if (!context.mounted) return;
                    showAppToast(
                      context,
                      'Data hunian berhasil dihapus.',
                      type: ToastType.success,
                    );
                    Navigator.of(context).pop();
                  } on ApiException catch (e) {
                    if (!context.mounted) return;
                    showAppToast(context, e.message, type: ToastType.error);
                  } catch (_) {
                    if (!context.mounted) return;
                    showAppToast(
                      context,
                      'Gagal menghapus hunian.',
                      type: ToastType.error,
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.rose,
                  side: BorderSide(
                    color: AppColors.rose.withValues(alpha: 0.35),
                  ),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Hapus'),
              ),
              if (rental.status == 'aktif') ...[
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () async {
                      final done = await showCheckoutDialog(
                        context: context,
                        viewModel: viewModel,
                        rental: rental,
                      );
                      if (done && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Checkout'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
