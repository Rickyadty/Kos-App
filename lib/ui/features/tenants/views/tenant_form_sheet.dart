import 'package:material_ui/material_ui.dart';

import '../../../../data/models/tenant_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/toast_helper.dart';
import '../view_models/tenants_view_model.dart';

Future<void> showTenantFormSheet({
  required BuildContext context,
  required TenantsViewModel viewModel,
  TenantModel? tenant,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _TenantFormSheet(
      viewModel: viewModel,
      tenant: tenant,
    ),
  );
}

class _TenantFormSheet extends StatefulWidget {
  const _TenantFormSheet({
    required this.viewModel,
    this.tenant,
  });

  final TenantsViewModel viewModel;
  final TenantModel? tenant;

  @override
  State<_TenantFormSheet> createState() => _TenantFormSheetState();
}

class _TenantFormSheetState extends State<_TenantFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _noHpController;
  late final TextEditingController _identitasController;
  late final TextEditingController _pekerjaanController;
  late final TextEditingController _daruratController;
  late final TextEditingController _alamatController;
  late String _status;

  bool _saving = false;
  String? _generalError;
  Map<String, List<String>> _fieldErrors = const {};

  bool get _isEdit => widget.tenant != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tenant;
    _nameController = TextEditingController(text: t?.name ?? '');
    _noHpController = TextEditingController(text: t?.noHp ?? '');
    _identitasController = TextEditingController(text: t?.noIdentitas ?? '');
    _pekerjaanController = TextEditingController(text: t?.pekerjaan ?? '');
    _daruratController = TextEditingController(text: t?.kontakDarurat ?? '');
    _alamatController = TextEditingController(text: t?.alamat ?? '');
    _status = t?.status ?? 'aktif';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noHpController.dispose();
    _identitasController.dispose();
    _pekerjaanController.dispose();
    _daruratController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  String? _fieldError(String key) {
    final list = _fieldErrors[key];
    return (list != null && list.isNotEmpty) ? list.first : null;
  }

  Future<void> _submit() async {
    setState(() {
      _generalError = null;
      _fieldErrors = const {};
    });

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      await widget.viewModel.saveTenant(
        id: widget.tenant?.id,
        name: _nameController.text.trim(),
        noHp: _noHpController.text.trim(),
        alamat: _alamatController.text.trim(),
        noIdentitas: _identitasController.text.trim(),
        pekerjaan: _pekerjaanController.text.trim(),
        kontakDarurat: _daruratController.text.trim(),
        status: _status,
      );
      if (!mounted) return;
      showAppToast(
        context,
        _isEdit
            ? 'Data penghuni berhasil diperbarui.'
            : 'Data penghuni berhasil ditambahkan.',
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
      setState(() => _generalError = 'Gagal menyimpan data penghuni.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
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
                    Expanded(
                      child: Text(
                        _isEdit ? 'Edit Penghuni' : 'Tambah Penghuni',
                        style: const TextStyle(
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
                child: Form(
                  key: _formKey,
                  child: ListView(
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
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: 'Nama Lengkap *',
                          hintText: 'Budi Santoso',
                          errorText: _fieldError('name'),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama tenant wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _noHpController,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: 'No HP *',
                                hintText: '08xxxxxxxxxx',
                                errorText: _fieldError('no_hp'),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'No HP wajib diisi.'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _daruratController,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: 'Kontak Darurat *',
                                hintText: '08xxxxxxxxxx',
                                errorText: _fieldError('kontak_darurat'),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Kontak darurat wajib diisi.'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _identitasController,
                        keyboardType: TextInputType.number,
                        maxLength: 50,
                        decoration: InputDecoration(
                          labelText: 'No Identitas (KTP) *',
                          hintText: '16 digit NIK',
                          counterText: '',
                          errorText: _fieldError('no_identitas'),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nomor identitas wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _pekerjaanController,
                              decoration: InputDecoration(
                                labelText: 'Pekerjaan *',
                                hintText: 'Karyawan / Mahasiswa',
                                errorText: _fieldError('pekerjaan'),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Pekerjaan wajib diisi.'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _status,
                              decoration: InputDecoration(
                                labelText: 'Status',
                                errorText: _fieldError('status'),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'aktif',
                                  child: Text('Aktif'),
                                ),
                                DropdownMenuItem(
                                  value: 'tidak_aktif',
                                  child: Text('Tidak Aktif'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _status = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _alamatController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Alamat Asal *',
                          hintText: 'Jl. Contoh No. 1, Kota',
                          alignLabelWithHint: true,
                          errorText: _fieldError('alamat'),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Alamat wajib diisi.'
                            : null,
                      ),
                    ],
                  ),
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
                        onPressed: _saving ? null : _submit,
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isEdit ? 'Simpan Perubahan' : 'Simpan Penghuni',
                              ),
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
