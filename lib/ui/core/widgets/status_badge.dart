import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final config = _resolve(status, p);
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

  _BadgeConfig _resolve(String key, AppPalette p) {
    return switch (key) {
      'kosong' => _BadgeConfig('Kosong', p.emeraldBg, p.emeraldText),
      'terisi' => _BadgeConfig('Terisi', p.amberBg, p.amberText),
      'penuh' => _BadgeConfig('Penuh', p.roseBg, p.roseText),
      'aktif' => _BadgeConfig('Aktif', p.skyBg, p.skyText),
      'tidak_aktif' =>
        _BadgeConfig('Tidak Aktif', p.surfaceMuted, p.textSecondary),
      'selesai' => _BadgeConfig('Selesai', p.surfaceMuted, p.textSecondary),
      'belum_bayar' => _BadgeConfig('Belum Bayar', p.roseBg, p.roseText),
      'lunas' => _BadgeConfig('Lunas', p.emeraldBg, p.emeraldText),
      'admin' => _BadgeConfig('Admin', p.accent, p.onAccent),
      'pemilik' => _BadgeConfig('Pemilik', p.skyBg, p.skyText),
      _ => _BadgeConfig(key, p.surfaceMuted, p.textSecondary),
    };
  }
}

class _BadgeConfig {
  const _BadgeConfig(this.label, this.bg, this.fg);

  final String label;
  final Color bg;
  final Color fg;
}
