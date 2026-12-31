import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/models/room_model.dart';
import '../../../../data/models/tenant_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/toast_helper.dart';
import '../view_models/rentals_view_model.dart';

Future<void> showRentalCreateSheet({
  required BuildContext context,
  required RentalsViewModel viewModel,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _RentalCreateSheet(viewModel: viewModel),
  );
}

class _RentalCreateSheet extends StatefulWidget {
  const _RentalCreateSheet({required this.viewModel});

  final RentalsViewModel viewModel;

  @override
  State<_RentalCreateSheet> createState() => _RentalCreateSheetState();
}

class _RentalCreateSheetState extends State<_RentalCreateSheet> {
  List<TenantModel> _tenants = const [];
  List<RoomModel> _rooms = const [];
  bool _loadingOptions = true;
  bool _saving = false;

  int? _selectedTenantId;
  int? _selectedRoomId;
  String _tanggalMasuk = getTodayString();

  String? _generalError;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    try {
      final options = await widget.viewModel.loadFormOptions();
      if (!mounted) return;
      setState(() {
        _tenants = options.activeTenants;
        _rooms = options.availableRooms;
        _loadingOptions = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _generalError = 'Gagal memuat daftar penghuni/kamar.';
        _loadingOptions = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_tanggalMasuk) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _tanggalMasuk = formatDateIso(picked));
    }
  }

  String? _fieldError(String key) {
    final list = _fieldErrors[key];
    return (list != null && list.isNotEmpty) ? list.first : null;
  }

  Future<void> _submit() async {
    final errs = <String, List<String>>{};
    if (_selectedTenantId == null) {
      errs['tenant_id'] = ['Penghuni wajib dipilih.'];
    }
    if (_selectedRoomId == null) {
      errs['room_id'] = ['Kamar wajib dipilih.'];
    }
    if (errs.isNotEmpty) {
      setState(() {
        _fieldErrors = errs;
        _generalError = null;
      });
      return;
    }

    setState(() {
      _saving = true;
      _generalError = null;
      _fieldErrors = const {};
    });

    try {
      await widget.viewModel.createRental(
        tenantId: _selectedTenantId!,
        roomId: _selectedRoomId!,
        tanggalMasuk: _tanggalMasuk,
      );
      if (!mounted) return;
      showAppToast(
        context,
        'Data hunian berhasil ditambahkan.',
        type: ToastType.success,
      );
      Navigator.of(context).pop();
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
      setState(() => _generalError = 'Gagal menyimpan data hunian.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedRoom = _rooms
        .where((r) => r.id == _selectedRoomId)
        .cast<RoomModel?>()
        .firstOrNull;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.94,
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
                        'Tambah Hunian',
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
                            initialValue: _selectedTenantId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Penghuni *',
                              hintText: 'Pilih penghuni aktif...',
                              errorText: _fieldError('tenant_id'),
                            ),
                            items: _tenants
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t.id,
                                    child: Text(
                                      '${t.name} — ${t.noHp}',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              setState(() {
                                _selectedTenantId = v;
                                _fieldErrors = Map.of(_fieldErrors)
                                  ..remove('tenant_id');
                              });
                            },
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<int>(
                            initialValue: _selectedRoomId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Kamar *',
                              hintText: 'Pilih kamar tersedia...',
                              errorText: _fieldError('room_id'),
                            ),
                            items: _rooms
                                .map(
                                  (r) => DropdownMenuItem(
                                    value: r.id,
                                    child: Text(
                                      'Kamar ${r.nomorKamar} (Lt.${r.lantai}) — ${r.jumlahPenghuniAktif}/${r.kapasitas}',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              setState(() {
                                _selectedRoomId = v;
                                _fieldErrors = Map.of(_fieldErrors)
                                  ..remove('room_id');
                              });
                            },
                          ),
                          if (selectedRoom != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.skyBg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Info Kamar ${selectedRoom.nomorKamar}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.skyText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Harga: ${formatCurrency(selectedRoom.hargaBulanan)}/bulan · Lantai ${selectedRoom.lantai}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.skyText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          const Text(
                            'Tanggal Masuk *',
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
                                    formatDate(_tanggalMasuk),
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
                        ],
                      ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed:
                          _saving ? null : () => Navigator.of(context).pop(),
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
                            : const Text('Simpan Hunian'),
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
