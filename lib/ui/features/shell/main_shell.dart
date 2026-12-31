import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/animated_tab_stack.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/section_widgets.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/toast_helper.dart';
import '../auth/view_models/auth_view_model.dart';
import '../auth/views/account_sheets.dart';
import '../bills/view_models/bills_view_model.dart';
import '../bills/views/bill_sheets.dart';
import '../dashboard/view_models/dashboard_view_model.dart';
import '../dashboard/views/dashboard_screen.dart';
import '../finance/views/finance_screen.dart';
import '../payments/view_models/payments_view_model.dart';
import '../payments/views/payment_sheets.dart';
import '../rentals/view_models/rentals_view_model.dart';
import '../rentals/views/rentals_screen.dart';
import '../rooms/view_models/rooms_view_model.dart';
import '../rooms/views/rooms_screen.dart';
import '../tenants/view_models/tenants_view_model.dart';
import '../tenants/views/tenants_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.themeController,
    required this.authViewModel,
    required this.dashboardViewModel,
    required this.roomsViewModel,
    required this.tenantsViewModel,
    required this.rentalsViewModel,
    required this.billsViewModel,
    required this.paymentsViewModel,
  });

  final ThemeController themeController;
  final AuthViewModel authViewModel;
  final DashboardViewModel dashboardViewModel;
  final RoomsViewModel roomsViewModel;
  final TenantsViewModel tenantsViewModel;
  final RentalsViewModel rentalsViewModel;
  final BillsViewModel billsViewModel;
  final PaymentsViewModel paymentsViewModel;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  int _financeSegment = 0;

  static const _titles = [
    'Kos Ricky',
    'Listing Kamar',
    'Penghuni',
    'Hunian',
    'Keuangan',
  ];

  void _openTab(int index, {int? financeSegment}) {
    setState(() {
      _currentIndex = index;
      if (financeSegment != null) {
        _financeSegment = financeSegment;
      }
    });
  }

  void _openBillDetailFromDashboard(int billId) {
    _openTab(4, financeSegment: 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showBillDetailSheet(
        context: context,
        viewModel: widget.billsViewModel,
        billId: billId,
        onPayBill: (id) {
          _openTab(4, financeSegment: 1);
          showPaymentCreateSheet(
            context: context,
            viewModel: widget.paymentsViewModel,
            prefillBillId: id,
          ).then((created) {
            if (created) widget.billsViewModel.loadBills();
          });
        },
        onViewPayment: (paymentId) {
          _openPaymentDetailFromDashboard(paymentId);
        },
      );
    });
  }

  void _openPaymentDetailFromDashboard(int paymentId) {
    _openTab(4, financeSegment: 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showPaymentDetailSheet(
        context: context,
        viewModel: widget.paymentsViewModel,
        paymentId: paymentId,
        onViewBill: (billId) {
          _openBillDetailFromDashboard(billId);
        },
      );
    });
  }

  void _showProfileSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return ListenableBuilder(
          listenable: Listenable.merge([
            widget.authViewModel,
            widget.themeController,
          ]),
          builder: (context, _) {
            final p = context.palette;
            final user = widget.authViewModel.user;
            final initial = (user?.name.isNotEmpty ?? false)
                ? user!.name[0].toUpperCase()
                : 'A';

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SheetDragHandle(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: p.accent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            initial,
                            style: TextStyle(
                              color: p.onAccent,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Administrator',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              user?.email ?? '-',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: p.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            StatusBadge(status: user?.role ?? 'admin'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'TEMA APLIKASI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: p.textMuted,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_rounded, size: 16),
                        label: Text('Sistem'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_rounded, size: 16),
                        label: Text('Terang'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_rounded, size: 16),
                        label: Text('Gelap'),
                      ),
                    ],
                    selected: {widget.themeController.themeMode},
                    onSelectionChanged: (selection) {
                      if (selection.isNotEmpty) {
                        widget.themeController.setThemeMode(selection.first);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text(
                      'Edit Profil',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'Ubah nama tampilan akun',
                      style: TextStyle(fontSize: 11.5, color: p.textMuted),
                    ),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      showEditProfileSheet(
                        context: this.context,
                        viewModel: widget.authViewModel,
                      );
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.lock_reset_rounded),
                    title: const Text(
                      'Ubah Password',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'Perbarui password akun Supabase',
                      style: TextStyle(fontSize: 11.5, color: p.textMuted),
                    ),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      showChangePasswordSheet(
                        context: this.context,
                        viewModel: widget.authViewModel,
                      );
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.cloud_done_outlined),
                    title: const Text(
                      'Database',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'Supabase Cloud (kos-ricky)',
                      style: TextStyle(fontSize: 11.5, color: p.textMuted),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.rose,
                    ),
                    title: const Text(
                      'Keluar / Logout',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.rose,
                      ),
                    ),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      final ok = await showConfirmDialog(
                        context: this.context,
                        title: 'Konfirmasi Logout',
                        message:
                            'Apakah Anda yakin ingin keluar dari Kos Ricky?',
                        confirmText: 'Ya, Logout',
                        variant: ConfirmVariant.danger,
                      );
                      if (!ok || !mounted) return;
                      await widget.authViewModel.logout();
                      if (!mounted) return;
                      showAppToast(
                        this.context,
                        'Logout berhasil. Sampai jumpa!',
                        type: ToastType.success,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = context.isDark;

    return Scaffold(
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.2),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          layoutBuilder: (currentChild, previousChildren) {
            return Stack(
              alignment: Alignment.centerLeft,
              children: [
                ...previousChildren,
                ?currentChild,
              ],
            );
          },
          child: Column(
            key: ValueKey(_currentIndex),
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_titles[_currentIndex]),
              if (_currentIndex == 0)
                Text(
                  'Manajemen Kos',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: p.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ListenableBuilder(
              listenable: widget.authViewModel,
              builder: (context, _) {
                final name = widget.authViewModel.user?.name ?? '';
                final initial = name.isNotEmpty ? name[0].toUpperCase() : 'A';
                return GestureDetector(
                  onTap: _showProfileSheet,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: p.accent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? p.surfaceMuted : Colors.white,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: TextStyle(
                          color: p.onAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedTabStack(
            index: _currentIndex,
            children: [
              DashboardScreen(
                viewModel: widget.dashboardViewModel,
                onNavigateToRooms: () => _openTab(1),
                onNavigateToTenants: () => _openTab(2),
                onNavigateToBills: () => _openTab(4, financeSegment: 0),
                onNavigateToPayments: () => _openTab(4, financeSegment: 1),
                onOpenBillDetail: _openBillDetailFromDashboard,
                onOpenPaymentDetail: _openPaymentDetailFromDashboard,
              ),
              RoomsScreen(viewModel: widget.roomsViewModel),
              TenantsScreen(viewModel: widget.tenantsViewModel),
              RentalsScreen(viewModel: widget.rentalsViewModel),
              FinanceScreen(
                activeSegment: _financeSegment,
                onSegmentChanged: (s) => setState(() => _financeSegment = s),
                billsViewModel: widget.billsViewModel,
                paymentsViewModel: widget.paymentsViewModel,
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final barWidth =
                  (constraints.maxWidth - 24).clamp(280.0, 440.0);
              return LiquidGlassTabBar(
                selectedIndex: _currentIndex,
                onChanged: (index) => _openTab(index),
                width: barWidth,
                height: 64,
                margin: const EdgeInsets.only(bottom: 12),
                itemPadding: 5,
                style: isDark
                    ? LiquidGlassTabBar.defaultDarkStyle.copyWith(
                        color: const Color(0xA618181C),
                        blur: 3.0,
                        saturation: 1.4,
                        refractionIndex: 1.18,
                        refractionWidth: 16,
                        shadow: const LiquidGlassShadow(
                          blur: 24,
                          opacity: 0.35,
                        ),
                      )
                    : LiquidGlassTabBar.defaultStyle.copyWith(
                        color: const Color(0xB8FFFFFF),
                        blur: 3.0,
                        saturation: 1.6,
                        refractionIndex: 1.18,
                        refractionWidth: 16,
                        shadow: const LiquidGlassShadow(
                          blur: 24,
                          opacity: 0.14,
                        ),
                      ),
                itemStyle: LiquidGlassTabItemStyle(
                  selectedColor: isDark ? Colors.white : AppColors.jet,
                  unselectedColor:
                      isDark ? AppColors.slate400 : AppColors.slate600,
                  iconSize: 22,
                  underGlassIconSize: 24,
                  labelFontSize: 10,
                  underGlassLabelFontSize: 10,
                  iconLabelGap: 2,
                  selectedFontWeight: FontWeight.w700,
                  unselectedFontWeight: FontWeight.w600,
                ),
                pillStyle: LiquidGlassTabPillStyle(
                  mode: LiquidGlassPillMode.impellerOnly,
                  animated: true,
                  confineToBar: true,
                  color: isDark
                      ? const Color(0x28FFFFFF)
                      : const Color(0x220F0F11),
                  growHeight: 6,
                  growWidth: 10,
                  refractionIndex: 1.02,
                  refractionWidth: 22,
                ),
                items: const [
                  LiquidGlassTabBarItem(
                    icon: Icons.dashboard_outlined,
                    selectedIcon: Icons.dashboard_rounded,
                    label: 'Dashboard',
                  ),
                  LiquidGlassTabBarItem(
                    icon: Icons.bed_outlined,
                    selectedIcon: Icons.bed_rounded,
                    label: 'Kamar',
                  ),
                  LiquidGlassTabBarItem(
                    icon: Icons.people_outline_rounded,
                    selectedIcon: Icons.people_rounded,
                    label: 'Penghuni',
                  ),
                  LiquidGlassTabBarItem(
                    icon: Icons.key_outlined,
                    selectedIcon: Icons.key_rounded,
                    label: 'Hunian',
                  ),
                  LiquidGlassTabBarItem(
                    icon: Icons.account_balance_wallet_outlined,
                    selectedIcon: Icons.account_balance_wallet_rounded,
                    label: 'Keuangan',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
