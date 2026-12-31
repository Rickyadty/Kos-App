import 'package:flutter/foundation.dart';

import '../../../../data/models/room_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../data/services/room_service.dart';

class RoomFilterOption {
  const RoomFilterOption({
    required this.label,
    this.lantai,
    this.status,
  });

  final String label;
  final int? lantai;
  final String? status;
}

class RoomsViewModel extends ChangeNotifier {
  RoomsViewModel({required this.roomService});

  final RoomService roomService;

  static const List<RoomFilterOption> filters = [
    RoomFilterOption(label: 'Semua'),
    RoomFilterOption(label: 'Lantai 1', lantai: 1),
    RoomFilterOption(label: 'Lantai 2', lantai: 2),
    RoomFilterOption(label: 'Kosong', status: 'kosong'),
    RoomFilterOption(label: 'Terisi', status: 'terisi'),
    RoomFilterOption(label: 'Penuh', status: 'penuh'),
  ];

  List<RoomModel> _rooms = const [];
  int _activeFilterIndex = 0;
  bool _isLoading = false;
  String? _error;

  List<RoomModel> get rooms => _rooms;
  int get activeFilterIndex => _activeFilterIndex;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> setFilter(int index) async {
    if (_activeFilterIndex == index) return;
    _activeFilterIndex = index;
    notifyListeners();
    await loadRooms();
  }

  Future<void> loadRooms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final filter = filters[_activeFilterIndex];
    try {
      _rooms = await roomService.getRooms(
        lantai: filter.lantai,
        status: filter.status,
      );
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Gagal memuat data kamar.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<RoomModel> saveRoom({
    int? id,
    required String nomorKamar,
    required int lantai,
    required double hargaBulanan,
    required int kapasitas,
    String? keterangan,
    String? imagePath,
  }) async {
    final RoomModel saved;
    if (id != null) {
      saved = await roomService.updateRoom(
        id: id,
        nomorKamar: nomorKamar,
        lantai: lantai,
        hargaBulanan: hargaBulanan,
        kapasitas: kapasitas,
        keterangan: keterangan,
        imagePath: imagePath,
      );
    } else {
      saved = await roomService.createRoom(
        nomorKamar: nomorKamar,
        lantai: lantai,
        hargaBulanan: hargaBulanan,
        kapasitas: kapasitas,
        keterangan: keterangan,
        imagePath: imagePath,
      );
    }
    await loadRooms();
    return saved;
  }

  Future<void> deleteRoom(int id) async {
    await roomService.deleteRoom(id);
    await loadRooms();
  }
}
