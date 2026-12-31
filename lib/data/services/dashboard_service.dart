import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../core/utils/formatters.dart';
import '../models/dashboard_model.dart';
import '../models/payment_model.dart';
import '../models/room_bill_model.dart';
import 'api_exception.dart';

class DashboardService {
  DashboardService({required this.client});

  final SupabaseClient client;

  Future<DashboardModel> getDashboard() async {
    try {
      final results = await Future.wait<dynamic>([
        client.from('rooms').select('id, rentals(id, status)').then((v) => v),
        client
            .from('tenants')
            .select('id')
            .eq('status', 'aktif')
            .count(CountOption.exact)
            .then((v) => v),
        client
            .from('room_bills')
            .select(
              '*, room:rooms(*, rentals(id, status, tenant:tenants(name)))',
            )
            .order('created_at', ascending: false)
            .then((v) => v),
        client
            .from('payments')
            .select(
              '*, room_bill:room_bills(*, room:rooms(*)), payer:tenants(*), receiver:profiles(*)',
            )
            .order('created_at', ascending: false)
            .then((v) => v),
      ]);

      final roomsRaw = (results[0] as List).whereType<Map<String, dynamic>>().toList();
      final tenantCountRes = results[1] as PostgrestResponse<List<Map<String, dynamic>>>;
      final billsRaw = (results[2] as List).whereType<Map<String, dynamic>>().toList();
      final paymentsRaw = (results[3] as List).whereType<Map<String, dynamic>>().toList();

      // Room occupancy counts
      final totalKamar = roomsRaw.length;
      var kamarKosong = 0;
      var kamarTerisi = 0;
      var kamarPenuh = 0;
      final activeRoomIds = <int>{};

      for (final r in roomsRaw) {
        final roomId = (r['id'] as num?)?.toInt() ?? 0;
        final rentals = (r['rentals'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .where((ren) => ren['status'] == 'aktif')
                .toList() ??
            const [];
        final count = rentals.length;
        if (count > 0) activeRoomIds.add(roomId);
        if (count == 0) {
          kamarKosong++;
        } else if (count == 1) {
          kamarTerisi++;
        } else {
          kamarPenuh++;
        }
      }

      // Bills summary (unpaid only counts rooms with active rentals)
      var tagihanLunas = 0;
      final unpaidActiveBills = <RoomBillModel>[];
      for (final b in billsRaw) {
        final status = (b['status'] as String?) ?? 'belum_bayar';
        if (status == 'lunas') {
          tagihanLunas++;
        } else {
          final roomId = (b['room_id'] as num?)?.toInt() ?? 0;
          if (activeRoomIds.contains(roomId)) {
            final roomMap = b['room'] as Map<String, dynamic>?;
            final resolvedUrl = SupabaseConfig.resolveRoomImageUrl(
              client,
              roomMap?['gambar'] as String?,
            );
            final adjusted = Map<String, dynamic>.from(b);
            if (roomMap != null && resolvedUrl != null) {
              adjusted['room'] = {
                ...roomMap,
                'gambar_url': resolvedUrl,
              };
            }
            unpaidActiveBills.add(RoomBillModel.fromJson(adjusted));
          }
        }
      }

      // Payments parsing & current month total
      final currentPeriode = getCurrentPeriode();
      var totalPembayaranBulanIni = 0.0;
      final allPayments = <PaymentModel>[];
      for (final p in paymentsRaw) {
        final payment = PaymentModel.fromJson(p);
        allPayments.add(payment);
        if (payment.roomBill?.periode == currentPeriode) {
          totalPembayaranBulanIni += payment.jumlahBayar;
        }
      }

      return DashboardModel(
        totalKamar: totalKamar,
        kamarKosong: kamarKosong,
        kamarTerisi: kamarTerisi,
        kamarPenuh: kamarPenuh,
        totalTenantAktif: tenantCountRes.count,
        tagihanBelumLunas: unpaidActiveBills.length,
        tagihanLunas: tagihanLunas,
        totalPembayaranBulanIni: totalPembayaranBulanIni,
        recentPayments: allPayments.take(5).toList(),
        unpaidBills: unpaidActiveBills.take(5).toList(),
      );
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }
}
