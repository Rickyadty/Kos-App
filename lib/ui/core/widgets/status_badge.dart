import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final config = _resolve(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        config.label,
        style: TextStyle(
          color: config.fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  _BadgeConfig _resolve(String key) {
    return switch (key) {
      'kosong' => const _BadgeConfig(
          'Kosong',
          AppColors.emeraldBg,
          AppColors.emeraldText,
        ),
      'terisi' => const _BadgeConfig(
          'Terisi',
          AppColors.amberBg,
          AppColors.amberText,
        ),
      'penuh' => const _BadgeConfig(
          'Penuh',
          AppColors.roseBg,
          AppColors.roseText,
        ),
      'aktif' => const _BadgeConfig(
          'Aktif',
          AppColors.skyBg,
          AppColors.skyText,
        ),
      'tidak_aktif' => const _BadgeConfig(
          'Tidak Aktif',
          AppColors.slate100,
          AppColors.slate700,
        ),
      'selesai' => const _BadgeConfig(
          'Selesai',
          AppColors.slate100,
          AppColors.slate700,
        ),
      'belum_bayar' => const _BadgeConfig(
          'Belum Bayar',
          AppColors.roseBg,
          AppColors.roseText,
        ),
      'lunas' => const _BadgeConfig(
          'Lunas',
          AppColors.emeraldBg,
          AppColors.emeraldText,
        ),
      'admin' => const _BadgeConfig(
          'Admin',
          AppColors.jet,
          Colors.white,
        ),
      'pemilik' => const _BadgeConfig(
          'Pemilik',
          AppColors.skyBg,
          AppColors.skyText,
        ),
      _ => _BadgeConfig(
          key,
          AppColors.slate100,
          AppColors.slate700,
        ),
    };
  }
}

class _BadgeConfig {
  const _BadgeConfig(this.label, this.bg, this.fg);

  final String label;
  final Color bg;
  final Color fg;
}
