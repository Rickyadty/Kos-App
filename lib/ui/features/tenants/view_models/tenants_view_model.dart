import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../data/models/pagination_meta.dart';
import '../../../../data/models/tenant_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../data/services/tenant_service.dart';

class TenantsViewModel extends ChangeNotifier {
  TenantsViewModel({required this.tenantService});

  final TenantService tenantService;

  final List<TenantModel> _tenants = [];
  PaginationMeta? _meta;
  String _search = '';
  String _statusFilter = ''; // '' | 'aktif' | 'tidak_aktif'
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  Timer? _debounce;

  List<TenantModel> get tenants => List.unmodifiable(_tenants);
  PaginationMeta? get meta => _meta;
  String get search => _search;
  String get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _meta?.hasMore ?? false;
  String? get error => _error;

  void onSearchChanged(String query) {
    _search = query;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      loadTenants();
    });
  }

  Future<void> setStatusFilter(String status) async {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
    await loadTenants();
  }

  Future<void> loadTenants() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await tenantService.getTenants(
        search: _search,
        status: _statusFilter,
        page: 1,
      );
      _tenants
        ..clear()
        ..addAll(result.items);
      _meta = result.meta;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Gagal memuat data penghuni.';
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
      final result = await tenantService.getTenants(
        search: _search,
        status: _statusFilter,
        page: nextPage,
      );
      _tenants.addAll(result.items);
      _meta = result.meta;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<TenantModel> getTenantDetail(int id) => tenantService.getTenant(id);

  Future<TenantModel> saveTenant({
    int? id,
    required String name,
    required String noHp,
    required String alamat,
    required String noIdentitas,
    required String pekerjaan,
    required String kontakDarurat,
    required String status,
  }) async {
    final TenantModel saved;
    if (id != null) {
      saved = await tenantService.updateTenant(
        id: id,
        name: name,
        noHp: noHp,
        alamat: alamat,
        noIdentitas: noIdentitas,
        pekerjaan: pekerjaan,
        kontakDarurat: kontakDarurat,
        status: status,
      );
    } else {
      saved = await tenantService.createTenant(
        name: name,
        noHp: noHp,
        alamat: alamat,
        noIdentitas: noIdentitas,
        pekerjaan: pekerjaan,
        kontakDarurat: kontakDarurat,
        status: status,
      );
    }
    await loadTenants();
    return saved;
  }

  Future<void> deleteTenant(int id) async {
    await tenantService.deleteTenant(id);
    await loadTenants();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
