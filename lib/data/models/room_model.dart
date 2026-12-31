double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

class RoomModel {
  const RoomModel({
    required this.id,
    required this.nomorKamar,
    required this.lantai,
    required this.hargaBulanan,
    required this.kapasitas,
    this.keterangan,
    this.gambar,
    this.gambarUrl,
    required this.jumlahPenghuniAktif,
    required this.statusKamar,
    this.activeTenantNames = const [],
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String nomorKamar;
  final int lantai;
  final double hargaBulanan;
  final int kapasitas;
  final String? keterangan;
  final String? gambar;
  final String? gambarUrl;
  final int jumlahPenghuniAktif;
  final String statusKamar;
  final List<String> activeTenantNames;
  final String? createdAt;
  final String? updatedAt;

  double get occupancyRatio =>
      kapasitas > 0 ? (jumlahPenghuniAktif / kapasitas).clamp(0.0, 1.0) : 0.0;

  static String computeStatus(int activeCount) {
    if (activeCount == 0) return 'kosong';
    if (activeCount == 1) return 'terisi';
    return 'penuh';
  }

  factory RoomModel.fromJson(
    Map<String, dynamic> json, {
    String? resolvedImageUrl,
  }) {
    final rentalsRaw = json['rentals'];
    int activeCount;
    List<String> tenantNames;

    if (rentalsRaw is List) {
      final activeRentals = rentalsRaw
          .whereType<Map<String, dynamic>>()
          .where((r) => r['status'] == 'aktif')
          .toList();
      activeCount = activeRentals.length;
      tenantNames = activeRentals
          .map((r) {
            final tenant = r['tenant'];
            if (tenant is Map<String, dynamic>) {
              return tenant['name']?.toString() ?? '';
            }
            return '';
          })
          .where((name) => name.isNotEmpty)
          .toList();
    } else {
      activeCount = (json['jumlah_penghuni_aktif'] as num?)?.toInt() ?? 0;
      final namesRaw = json['active_tenant_names'];
      tenantNames = namesRaw is List
          ? namesRaw.map((e) => e.toString()).toList()
          : const <String>[];
    }

    final statusKamar = rentalsRaw is List
        ? computeStatus(activeCount)
        : (json['status_kamar'] as String?) ?? computeStatus(activeCount);

    return RoomModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nomorKamar: (json['nomor_kamar'] ?? '').toString(),
      lantai: (json['lantai'] as num?)?.toInt() ??
          int.tryParse('${json['lantai']}') ??
          1,
      hargaBulanan: _parseDouble(json['harga_bulanan']),
      kapasitas: (json['kapasitas'] as num?)?.toInt() ??
          int.tryParse('${json['kapasitas']}') ??
          2,
      keterangan: json['keterangan'] as String?,
      gambar: json['gambar'] as String?,
      gambarUrl: resolvedImageUrl ?? (json['gambar_url'] as String?),
      jumlahPenghuniAktif: activeCount,
      statusKamar: statusKamar,
      activeTenantNames: tenantNames,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }
}
