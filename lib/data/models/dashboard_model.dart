import 'payment_model.dart';
import 'room_bill_model.dart';

double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

class DashboardModel {
  const DashboardModel({
    required this.totalKamar,
    required this.kamarKosong,
    required this.kamarTerisi,
    required this.kamarPenuh,
    required this.totalTenantAktif,
    required this.tagihanBelumLunas,
    required this.tagihanLunas,
    required this.totalPembayaranBulanIni,
    this.recentPayments = const [],
    this.unpaidBills = const [],
  });

  final int totalKamar;
  final int kamarKosong;
  final int kamarTerisi;
  final int kamarPenuh;
  final int totalTenantAktif;
  final int tagihanBelumLunas;
  final int tagihanLunas;
  final double totalPembayaranBulanIni;
  final List<PaymentModel> recentPayments;
  final List<RoomBillModel> unpaidBills;

  int get occupiedRoomsCount => kamarTerisi + kamarPenuh;
  int get totalTagihan => tagihanLunas + tagihanBelumLunas;

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final paymentsRaw = json['recent_payments'];
    final billsRaw = json['unpaid_bills'];

    return DashboardModel(
      totalKamar: (json['total_kamar'] as num?)?.toInt() ?? 0,
      kamarKosong: (json['kamar_kosong'] as num?)?.toInt() ?? 0,
      kamarTerisi: (json['kamar_terisi'] as num?)?.toInt() ?? 0,
      kamarPenuh: (json['kamar_penuh'] as num?)?.toInt() ?? 0,
      totalTenantAktif: (json['total_tenant_aktif'] as num?)?.toInt() ?? 0,
      tagihanBelumLunas: (json['tagihan_belum_lunas'] as num?)?.toInt() ?? 0,
      tagihanLunas: (json['tagihan_lunas'] as num?)?.toInt() ?? 0,
      totalPembayaranBulanIni: _parseDouble(json['total_pembayaran_bulan_ini']),
      recentPayments: paymentsRaw is List
          ? paymentsRaw
              .whereType<Map<String, dynamic>>()
              .map(PaymentModel.fromJson)
              .toList()
          : const [],
      unpaidBills: billsRaw is List
          ? billsRaw
              .whereType<Map<String, dynamic>>()
              .map(RoomBillModel.fromJson)
              .toList()
          : const [],
    );
  }
}
