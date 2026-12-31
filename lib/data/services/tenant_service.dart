import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/pagination_meta.dart';
import '../models/tenant_model.dart';
import 'api_exception.dart';

class TenantService {
  TenantService({required this.client});

  final SupabaseClient client;

  static const int _pageSize = 15;

  Future<PaginatedResult<TenantModel>> getTenants({
    String? search,
    String? status,
    int page = 1,
  }) async {
    try {
      final from = (page - 1) * _pageSize;
      final to = from + _pageSize - 1;

      var query = client.from('tenants').select();

      if (search != null && search.trim().isNotEmpty) {
        final q = search.trim();
        query = query.or(
          'name.ilike.%$q%,no_hp.ilike.%$q%,no_identitas.ilike.%$q%,pekerjaan.ilike.%$q%',
        );
      }
      if (status != null && status.isNotEmpty) {
        query = query.eq('status', status);
      }

      final res = await query
          .order('created_at', ascending: false)
          .range(from, to)
          .count(CountOption.exact);

      final items = res.data
          .whereType<Map<String, dynamic>>()
          .map(TenantModel.fromJson)
          .toList();
      final total = res.count;
      final lastPage = total > 0 ? ((total + _pageSize - 1) ~/ _pageSize) : 1;

      return PaginatedResult(
        items: items,
        meta: PaginationMeta(
          currentPage: page,
          lastPage: lastPage,
          perPage: _pageSize,
          total: total,
        ),
      );
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<List<TenantModel>> getAllActiveTenants() async {
    try {
      final rows = await client
          .from('tenants')
          .select()
          .eq('status', 'aktif')
          .order('name', ascending: true);

      return rows
          .whereType<Map<String, dynamic>>()
          .map(TenantModel.fromJson)
          .toList();
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<TenantModel> getTenant(int id) async {
    try {
      final row = await client.from('tenants').select().eq('id', id).single();
      return TenantModel.fromJson(row);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<TenantModel> createTenant({
    required String name,
    required String noHp,
    required String alamat,
    required String noIdentitas,
    required String pekerjaan,
    required String kontakDarurat,
    String status = 'aktif',
  }) async {
    try {
      final row = await client
          .from('tenants')
          .insert({
            'name': name,
            'no_hp': noHp,
            'alamat': alamat,
            'no_identitas': noIdentitas,
            'pekerjaan': pekerjaan,
            'kontak_darurat': kontakDarurat,
            'status': status,
          })
          .select()
          .single();
      return TenantModel.fromJson(row);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<TenantModel> updateTenant({
    required int id,
    required String name,
    required String noHp,
    required String alamat,
    required String noIdentitas,
    required String pekerjaan,
    required String kontakDarurat,
    required String status,
  }) async {
    try {
      final row = await client
          .from('tenants')
          .update({
            'name': name,
            'no_hp': noHp,
            'alamat': alamat,
            'no_identitas': noIdentitas,
            'pekerjaan': pekerjaan,
            'kontak_darurat': kontakDarurat,
            'status': status,
          })
          .eq('id', id)
          .select()
          .single();
      return TenantModel.fromJson(row);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<void> deleteTenant(int id) async {
    try {
      await client.from('tenants').delete().eq('id', id);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }
}
