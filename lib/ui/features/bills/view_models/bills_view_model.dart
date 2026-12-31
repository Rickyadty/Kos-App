import 'package:flutter/foundation.dart';

import '../../../../data/models/generate_bills_result.dart';
import '../../../../data/models/pagination_meta.dart';
import '../../../../data/models/room_bill_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../data/services/bill_service.dart';

class BillsViewModel extends ChangeNotifier {
  BillsViewModel({required this.billService});

  final BillService billService;

  final List<RoomBillModel> _bills = [];
  PaginationMeta? _meta;
  String _periodeFilter = '';
  String _statusFilter = ''; // '' | 'belum_bayar' | 'lunas'
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  List<RoomBillModel> get bills => List.unmodifiable(_bills);
  PaginationMeta? get meta => _meta;
  String get periodeFilter => _periodeFilter;
  String get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _meta?.hasMore ?? false;
  String? get error => _error;

  Future<void> setPeriodeFilter(String periode) async {
    if (_periodeFilter == periode) return;
    _periodeFilter = periode;
    notifyListeners();
    await loadBills();
  }

  Future<void> setStatusFilter(String status) async {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
    await loadBills();
  }

  Future<void> resetFilters() async {
    _periodeFilter = '';
    _statusFilter = '';
    notifyListeners();
    await loadBills();
  }

  Future<void> loadBills() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await billService.getBills(
        periode: _periodeFilter,
        status: _statusFilter,
        page: 1,
      );
      _bills
        ..clear()
        ..addAll(result.items);
      _meta = result.meta;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Gagal memuat data tagihan.';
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
      final result = await billService.getBills(
        periode: _periodeFilter,
        status: _statusFilter,
        page: nextPage,
      );
      _bills.addAll(result.items);
      _meta = result.meta;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<RoomBillModel> getBillDetail(int id) => billService.getBill(id);

  Future<GenerateBillsResult> generateBills(String periode) async {
    final result = await billService.generateBills(periode);
    await loadBills();
    return result;
  }
}
