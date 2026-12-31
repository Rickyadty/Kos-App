class TenantModel {
  const TenantModel({
    required this.id,
    required this.name,
    required this.noHp,
    this.alamat,
    this.noIdentitas,
    this.pekerjaan,
    this.kontakDarurat,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String noHp;
  final String? alamat;
  final String? noIdentitas;
  final String? pekerjaan;
  final String? kontakDarurat;
  final String status;
  final String? createdAt;
  final String? updatedAt;

  factory TenantModel.fromJson(Map<String, dynamic> json) {
    return TenantModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      noHp: (json['no_hp'] ?? '').toString(),
      alamat: json['alamat'] as String?,
      noIdentitas: json['no_identitas']?.toString(),
      pekerjaan: json['pekerjaan'] as String?,
      kontakDarurat: json['kontak_darurat']?.toString(),
      status: (json['status'] as String?) ?? 'aktif',
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }
}
