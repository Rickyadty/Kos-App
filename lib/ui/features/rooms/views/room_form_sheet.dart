import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/models/room_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/toast_helper.dart';
import '../view_models/rooms_view_model.dart';

Future<void> showRoomFormSheet({
  required BuildContext context,
  required RoomsViewModel viewModel,
  RoomModel? room,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _RoomFormSheet(
      viewModel: viewModel,
      room: room,
    ),
  );
}

class _RoomFormSheet extends StatefulWidget {
  const _RoomFormSheet({
    required this.viewModel,
    this.room,
  });

  final RoomsViewModel viewModel;
  final RoomModel? room;

  @override
  State<_RoomFormSheet> createState() => _RoomFormSheetState();
}

class _RoomFormSheetState extends State<_RoomFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nomorController;
  late final TextEditingController _hargaController;
  late final TextEditingController _keteranganController;
  late int _lantai;
  late int _kapasitas;

  XFile? _pickedImage;
  bool _saving = false;
  String? _generalError;
  Map<String, List<String>> _fieldErrors = const {};

  bool get _isEdit => widget.room != null;

  @override
  void initState() {
    super.initState();
    final room = widget.room;
    _nomorController = TextEditingController(text: room?.nomorKamar ?? '');
    _hargaController = TextEditingController(
      text: room != null ? room.hargaBulanan.toStringAsFixed(0) : '',
    );
    _keteranganController = TextEditingController(text: room?.keterangan ?? '');
    _lantai = room?.lantai ?? 1;
    _kapasitas = room?.kapasitas ?? 2;
  }

  @override
  void dispose() {
    _nomorController.dispose();
    _hargaController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  String? _fieldError(String key) {
    final list = _fieldErrors[key];
    return (list != null && list.isNotEmpty) ? list.first : null;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() {
          _pickedImage = file;
          _fieldErrors = Map.of(_fieldErrors)..remove('gambar');
        });
      }
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        'Gagal memilih gambar. Periksa izin aplikasi.',
        type: ToastType.error,
      );
    }
  }

  Future<void> _submit() async {
    setState(() {
      _generalError = null;
      _fieldErrors = const {};
    });

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final harga = double.tryParse(_hargaController.text.trim()) ?? -1;
    if (harga < 0) return;

    setState(() => _saving = true);
    try {
      await widget.viewModel.saveRoom(
        id: widget.room?.id,
        nomorKamar: _nomorController.text.trim(),
        lantai: _lantai,
        hargaBulanan: harga,
        kapasitas: _kapasitas,
        keterangan: _keteranganController.text.trim(),
        imagePath: _pickedImage?.path,
      );
      if (!mounted) return;
      showAppToast(
        context,
        _isEdit ? 'Kamar berhasil diperbarui.' : 'Kamar berhasil ditambahkan.',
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
      setState(() => _generalError = 'Gagal menyimpan kamar.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final existingUrl = widget.room?.gambarUrl;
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
                    Expanded(
                      child: Text(
                        _isEdit
                            ? 'Edit Kamar ${widget.room!.nomorKamar}'
                            : 'Tambah Kamar Baru',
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
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _nomorController,
                              decoration: InputDecoration(
                                labelText: 'Nomor Kamar *',
                                hintText: '101',
                                errorText: _fieldError('nomor_kamar'),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Nomor kamar wajib diisi.';
                                }
                                if (v.trim().length > 10) {
                                  return 'Maksimal 10 karakter.';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: _lantai,
                              decoration: InputDecoration(
                                labelText: 'Lantai *',
                                errorText: _fieldError('lantai'),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 1,
                                  child: Text('Lantai 1'),
                                ),
                                DropdownMenuItem(
                                  value: 2,
                                  child: Text('Lantai 2'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _lantai = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _hargaController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Harga Bulanan (Rp) *',
                                hintText: '1000000',
                                errorText: _fieldError('harga_bulanan'),
                              ),
                              validator: (v) {
                                final parsed = double.tryParse(v?.trim() ?? '');
                                if (parsed == null || parsed < 0) {
                                  return 'Harga tidak valid.';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: _kapasitas,
                              decoration: InputDecoration(
                                labelText: 'Kapasitas *',
                                errorText: _fieldError('kapasitas'),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 1,
                                  child: Text('1 Orang'),
                                ),
                                DropdownMenuItem(
                                  value: 2,
                                  child: Text('2 Orang'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _kapasitas = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _keteranganController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Keterangan',
                          hintText: 'Fasilitas atau keterangan tambahan...',
                          alignLabelWithHint: true,
                          errorText: _fieldError('keterangan'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isEdit ? 'Ubah Foto Kamar' : 'Foto Kamar (Opsional)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_pickedImage != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(
                            File(_pickedImage!.path),
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ] else if (existingUrl != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            existingUrl,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickImage(ImageSource.gallery),
                              icon: const Icon(
                                Icons.photo_library_outlined,
                                size: 18,
                              ),
                              label: const Text('Galeri'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickImage(ImageSource.camera),
                              icon: const Icon(
                                Icons.camera_alt_outlined,
                                size: 18,
                              ),
                              label: const Text('Kamera'),
                            ),
                          ),
                        ],
                      ),
                      if (_fieldError('gambar') != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _fieldError('gambar')!,
                          style: const TextStyle(
                            color: AppColors.rose,
                            fontSize: 12,
                          ),
                        ),
                      ],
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
                                _isEdit ? 'Simpan Perubahan' : 'Simpan Kamar',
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
