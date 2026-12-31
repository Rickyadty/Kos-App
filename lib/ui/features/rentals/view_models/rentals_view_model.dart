import 'package:flutter/foundation.dart';

import '../../../../data/models/pagination_meta.dart';
import '../../../../data/models/rental_model.dart';
import '../../../../data/models/room_model.dart';
import '../../../../data/models/tenant_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../data/services/rental_service.dart';
import '../../../../data/services/room_service.dart';
import '../../../../data/services/tenant_service.dart';

class RentalFormOptions {
  const RentalFormOptions({
    required this.activeTenants,
    required this.availableRooms,
  });

  final List<TenantModel> activeTenants;
  final List<RoomModel> availableRooms;
}

class RentalsViewModel extends ChangeNotifier {
  RentalsViewModel({
    required this.rentalService,
    required this.tenantService,
    required this.roomService,
  });

  final RentalService rentalService;
  final TenantService tenantService;
  final RoomService roomService;

  final List<RentalModel> _rentals = [];
  PaginationMeta? _meta;
  String _statusFilter = ''; // '' | 'aktif' | 'selesai'
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  List<RentalModel> get rentals => List.unmodifiable(_rentals);
  PaginationMeta? get meta => _meta;
  String get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _meta?.hasMore ?? false;
  String? get error => _error;

  Future<void> setStatusFilter(String status) async {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
    await loadRentals();
  }

  Future<void> loadRentals() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await rentalService.getRentals(
        status: _statusFilter,
        page: 1,
      );
      _rentals
        ..clear()
        ..addAll(result.items);
      _meta = result.meta;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Gagal memuat data hunian.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = (_meta?.currentPage ?? 1) + 1;
      final result = await rentalService.getRentals(
        status: _statusFilter,
        page: nextPage,
      );
      _rentals.addAll(result.items);
      _meta = result.meta;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<RentalFormOptions> loadFormOptions() async {
    final results = await Future.wait([
      tenantService.getAllActiveTenants(),
      roomService.getRooms(),
    ]);
    final tenants = results[0] as List<TenantModel>;
    final rooms = (results[1] as List<RoomModel>)
        .where((r) => r.statusKamar != 'penuh')
        .toList();
    return RentalFormOptions(
      activeTenants: tenants,
      availableRooms: rooms,
    );
  }

  Future<RentalModel> createRental({
    required int tenantId,
    required int roomId,
    required String tanggalMasuk,
  }) async {
    final rental = await rentalService.createRental(
      tenantId: tenantId,
      roomId: roomId,
      tanggalMasuk: tanggalMasuk,
    );
    await loadRentals();
    return rental;
  }

  Future<RentalModel> checkoutRental({
    required int id,
    required String tanggalKeluar,
  }) async {
    final rental = await rentalService.checkoutRental(
      id: id,
      tanggalKeluar: tanggalKeluar,
    );
    await loadRentals();
    return rental;
  }

  Future<void> deleteRental(int id) async {
    await rentalService.deleteRental(id);
    await loadRentals();
  }
}
