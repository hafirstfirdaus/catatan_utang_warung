import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../main.dart';
import '../../routes/app_routes.dart';
import '../debt/debt_controller.dart';
import 'customer_controller.dart';

class CustomerListView extends StatefulWidget {
  const CustomerListView({super.key});

  @override
  State<CustomerListView> createState() => _CustomerListViewState();
}

class _CustomerListViewState extends State<CustomerListView> {
  final CustomerController controller = Get.find<CustomerController>();
  late final DebtController debtController;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    debtController = Get.isRegistered<DebtController>()
        ? Get.find<DebtController>()
        : Get.put(DebtController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchCustomers();
      if (debtController.debts.isEmpty) {
        debtController.fetchDebts();
      }
    });
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _formatRupiah(num amount) {
    final digits = amount.abs().round().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      if (i > 0 && reverseIndex % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return 'Rp ${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: borderSubtle),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Daftar Pelanggan',
                      style: textTheme.headlineSmall,
                    ),
                  ),
                  Obx(
                    () => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: pastelMint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${controller.customers.length}',
                        style: textTheme.labelMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search & Filter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  TextField(
                    onChanged: (val) => controller.searchQuery.value = val,
                    decoration: InputDecoration(
                      hintText: 'Cari nama pelanggan...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: textSecondary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: const BorderSide(color: borderSubtle),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: const BorderSide(color: borderSubtle),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: const BorderSide(
                          color: secondaryGreen,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() {
                    final allCount = controller.customers.length;
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _CustomerFilterChip(
                            label: 'Semua ($allCount)',
                            selected: _selectedFilter == 'all',
                            onTap: () =>
                                setState(() => _selectedFilter = 'all'),
                          ),
                          const SizedBox(width: 8),
                          _CustomerFilterChip(
                            label: 'Ada Utang',
                            selected: _selectedFilter == 'debt',
                            onTap: () =>
                                setState(() => _selectedFilter = 'debt'),
                          ),
                          const SizedBox(width: 8),
                          _CustomerFilterChip(
                            label: 'Lunas',
                            selected: _selectedFilter == 'paid',
                            onTap: () =>
                                setState(() => _selectedFilter = 'paid'),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Customer List
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.customers.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryGreen),
                  );
                }

                final list = controller.filteredCustomers.where((c) {
                  final totalDebt = debtController.totalDebtByCustomer(c.id);
                  if (_selectedFilter == 'debt') return totalDebt > 0;
                  if (_selectedFilter == 'paid') return totalDebt <= 0;
                  return true;
                }).toList();

                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'Belum ada data pelanggan',
                      style: textTheme.bodyLarge?.copyWith(color: textSecondary),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: primaryGreen,
                  onRefresh: () async {
                    await Future.wait([
                      controller.fetchCustomers(),
                      debtController.fetchDebts(),
                    ]);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final customer = list[index];
                      final totalDebt =
                          debtController.totalDebtByCustomer(customer.id);
                      final hasDebt = totalDebt > 0;
                      final cardColor =
                          hasDebt ? pastelPistachio : pastelSeafoam;

                      return InkWell(
                        onTap: () async {
                          await Get.toNamed(
                            AppRoutes.CUSTOMER_DETAIL,
                            arguments: customer,
                          );
                          controller.fetchCustomers();
                          debtController.fetchDebts();
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _initials(customer.name),
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      customer.name,
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      customer.phone,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: primaryGreen,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: hasDebt
                                            ? Colors.white
                                                .withValues(alpha: 0.85)
                                            : secondaryGreen,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        hasDebt
                                            ? 'Utang: ${_formatRupiah(totalDebt)}'
                                            : 'Lunas',
                                        style: textTheme.labelMedium?.copyWith(
                                          color: hasDebt
                                              ? primaryGreen
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: primaryGreen,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Get.toNamed(AppRoutes.CUSTOMER_FORM);
          controller.fetchCustomers();
        },
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
        label: Text(
          'Tambah',
          style: textTheme.labelMedium?.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}

class _CustomerFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CustomerFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? Colors.white : primaryGreen,
              ),
        ),
      ),
    );
  }
}