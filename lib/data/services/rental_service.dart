import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/pagination_meta.dart';
import '../models/rental_model.dart';
import 'api_exception.dart';

class RentalService {
  RentalService({required this.client});

  final SupabaseClient client;

  static const int _pageSize = 15;
  static const _selectWithRelations =
      '*, tenant:tenants(*), room:rooms(*)';

  Future<PaginatedResult<RentalModel>> getRentals({
    String? status,
    int? tenantId,
    int? roomId,
    int page = 1,
  }) async {
    try {
      final from = (page - 1) * _pageSize;
      final to = from + _pageSize - 1;

      var query = client.from('rentals').select(_selectWithRelations);

      if (status != null && status.isNotEmpty) {
        query = query.eq('status', status);
      }
      if (tenantId != null) {
        query = query.eq('tenant_id', tenantId);
      }
      if (roomId != null) {
        query = query.eq('room_id', roomId);
      }

      final res = await query
          .order('created_at', ascending: false)
          .range(from, to)
          .count(CountOption.exact);

      final items = res.data
          .whereType<Map<String, dynamic>>()
          .map(RentalModel.fromJson)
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

  Future<RentalModel> getRental(int id) async {
    try {
      final row = await client
          .from('rentals')
          .select(_selectWithRelations)
          .eq('id', id)
          .single();
      return RentalModel.fromJson(row);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<RentalModel> createRental({
    required int tenantId,
    required int roomId,
    required String tanggalMasuk,
  }) async {
    try {
      final rpcRes = await client.rpc(
        'create_rental_checked',
        params: {
          'p_tenant_id': tenantId,
          'p_room_id': roomId,
          'p_tanggal_masuk': tanggalMasuk,
        },
      );
      final map = rpcRes as Map<String, dynamic>;
      final id = (map['id'] as num).toInt();
      return await getRental(id);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<RentalModel> checkoutRental({
    required int id,
    required String tanggalKeluar,
  }) async {
    try {
      final existing = await client
          .from('rentals')
          .select('status')
          .eq('id', id)
          .single();
      if (existing['status'] == 'selesai') {
        throw const ApiException(
          message: 'Rental sudah selesai / sudah checkout.',
          statusCode: 422,
        );
      }

      final row = await client
          .from('rentals')
          .update({
            'status': 'selesai',
            'tanggal_keluar': tanggalKeluar,
          })
          .eq('id', id)
          .select(_selectWithRelations)
          .single();
      return RentalModel.fromJson(row);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<void> deleteRental(int id) async {
    try {
      await client.from('rentals').delete().eq('id', id);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }
}
