import 'package:material_ui/material_ui.dart';

import '../../../../data/models/tenant_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/section_widgets.dart';
import '../../../core/widgets/status_badge.dart';
import '../view_models/tenants_view_model.dart';
import 'tenant_detail_sheet.dart';
import 'tenant_form_sheet.dart';

class TenantsScreen extends StatefulWidget {
  const TenantsScreen({super.key, required this.viewModel});

  final TenantsViewModel viewModel;

  @override
  State<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends State<TenantsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.viewModel.loadTenants();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: kFloatingNavBottomClearance + bottomPad),
        child: FloatingActionButton.extended(
          onPressed: () => showTenantFormSheet(
            context: context,
            viewModel: widget.viewModel,
          ),
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('Tambah Penghuni'),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari nama, no HP, identitas...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 19),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  vm.onSearchChanged('');
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close_rounded, size: 18),
                              )
                            : null,
                      ),
                      onChanged: (v) {
                        vm.onSearchChanged(v);
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterPillChip(
                            label: 'Semua Status',
                            selected: vm.statusFilter.isEmpty,
                            onTap: () => vm.setStatusFilter(''),
                          ),
                          const SizedBox(width: 8),
                          FilterPillChip(
                            label: 'Aktif',
                            selected: vm.statusFilter == 'aktif',
                            onTap: () => vm.setStatusFilter('aktif'),
                          ),
                          const SizedBox(width: 8),
                          FilterPillChip(
                            label: 'Tidak Aktif',
                            selected: vm.statusFilter == 'tidak_aktif',
                            onTap: () => vm.setStatusFilter('tidak_aktif'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: vm.isLoading && vm.tenants.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : vm.error != null && vm.tenants.isEmpty
                        ? ErrorView(
                            message: vm.error!,
                            onRetry: vm.loadTenants,
                          )
                        : vm.tenants.isEmpty
                            ? EmptyState(
                                icon: Icons.people_outline_rounded,
                                title: 'Belum ada penghuni',
                                description: vm.search.isNotEmpty
                                    ? 'Tidak ada hasil untuk "${vm.search}".'
                                    : 'Tambahkan penghuni kos pertama Anda.',
                                action: vm.search.isEmpty
                                    ? FilledButton.icon(
                                        onPressed: () => showTenantFormSheet(
                                          context: context,
                                          viewModel: vm,
                                        ),
                                        icon: const Icon(Icons.add_rounded),
                                        label: const Text('Tambah Penghuni'),
                                      )
                                    : null,
                              )
                            : RefreshIndicator(
                                onRefresh: vm.loadTenants,
                                color: AppColors.jet,
                                child: ListView.separated(
                                  padding: EdgeInsets.fromLTRB(
                                    16,
                                    4,
                                    16,
                                    kFloatingNavBottomClearance +
                                        bottomPad +
                                        84,
                                  ),
                                  itemCount: vm.tenants.length +
                                      (vm.hasMore ? 1 : 0),
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    if (index == vm.tenants.length) {
                                      return Center(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          child: OutlinedButton(
                                            onPressed: vm.isLoadingMore
                                                ? null
                                                : vm.loadMore,
                                            child: vm.isLoadingMore
                                                ? const SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : const Text('Muat Lebih Banyak'),
                                          ),
                                        ),
                                      );
                                    }

                                    final tenant = vm.tenants[index];
                                    return _TenantCard(
                                      tenant: tenant,
                                      onTap: () => showTenantDetailSheet(
                                        context: context,
                                        viewModel: vm,
                                        initialTenant: tenant,
                                        onEdit: (t) => showTenantFormSheet(
                                          context: context,
                                          viewModel: vm,
                                          tenant: t,
                                        ),
                                        onDeleted: () {},
                                      ),
                                    );
                                  },
                                ),
                              ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TenantCard extends StatelessWidget {
  const _TenantCard({required this.tenant, required this.onTap});

  final TenantModel tenant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final initial =
        tenant.name.isNotEmpty ? tenant.name[0].toUpperCase() : '?';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.jet,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tenant.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.jet,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${tenant.noHp}${tenant.pekerjaan != null ? ' · ${tenant.pekerjaan}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.slate500,
                  ),
                ),
                if (tenant.noIdentitas != null &&
                    tenant.noIdentitas!.isNotEmpty)
                  Text(
                    'NIK: ${tenant.noIdentitas}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.slate400,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(status: tenant.status),
              const SizedBox(height: 6),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.slate400,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
