class GenerateBillsResult {
  const GenerateBillsResult({
    required this.totalGenerated,
    required this.totalSkipped,
    this.skippedRooms = const [],
  });

  final int totalGenerated;
  final int totalSkipped;
  final List<String> skippedRooms;

  factory GenerateBillsResult.fromJson(Map<String, dynamic> json) {
    final skippedRaw = json['skipped_rooms'];
    return GenerateBillsResult(
      totalGenerated: (json['total_generated'] as num?)?.toInt() ?? 0,
      totalSkipped: (json['total_skipped'] as num?)?.toInt() ?? 0,
      skippedRooms: skippedRaw is List
          ? skippedRaw.map((e) => e.toString()).toList()
          : const [],
    );
  }
}
