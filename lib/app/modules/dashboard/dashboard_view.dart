import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../main.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';
import 'dashboard_controller.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final DashboardController controller = Get.find<DashboardController>();
  String _selectedFilter = 'all';

  String _formatRupiah(num amount) {
    final isNegative = amount < 0;
    final digits = amount.abs().round().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      if (i > 0 && reverseIndex % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return '${isNegative ? '-' : ''}Rp ${buffer.toString()}';
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  Future<void> _handleLogout() async {
    if (Get.isRegistered<AuthController>()) {
      await Get.find<AuthController>().logout();
    } else {
      await AuthService().logout();
      Get.offAllNamed(AppRoutes.LOGIN);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryGreen,
          onRefresh: controller.refreshAll,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Bar
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: primaryGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('BukuWarung', style: textTheme.headlineSmall),
                    ),
                    Obx(() {
                      final offline = controller.isOffline.value;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: offline ? pastelPeach : pastelMint,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: offline
                                    ? const Color(0xFFB36205)
                                    : const Color(0xFF12883E),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              offline ? 'Offline' : 'Online',
                              style: textTheme.labelMedium,
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(width: 6),
                    _TopCircleIcon(
                      icon: Icons.notifications_outlined,
                      tooltip: 'Tes Notifikasi Pengingat',
                      onTap: controller.testReminderNotification,
                    ),
                    const SizedBox(width: 6),
                    _TopCircleIcon(
                      icon: Icons.logout_rounded,
                      tooltip: 'Keluar',
                      onTap: _handleLogout,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Hero KPI Card
                Obx(() {
                  final totalActive = controller.totalUnpaid;
                  final totalPaid = controller.totalPaid;
                  final grandTotal = totalActive + totalPaid;
                  final ratio = grandTotal > 0
                      ? (totalPaid / grandTotal).clamp(0.0, 1.0)
                      : 0.0;
                  final customerTotal =
                      controller.customerCtrl.customers.length;

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [pastelMint, pastelSeafoam],
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Piutang Aktif',
                              style: textTheme.bodyLarge,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$customerTotal Pelanggan',
                                style: textTheme.labelMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _formatRupiah(totalActive),
                          style: textTheme.displayMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 8,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.55),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              secondaryGreen,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Sudah Dibayar: ${_formatRupiah(totalPaid)}',
                              style: textTheme.bodyMedium?.copyWith(
                                color: primaryGreen,
                              ),
                            ),
                            Text(
                              '${(ratio * 100).round()}% Terbayar',
                              style: textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),

                // Quick Action Row
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await Get.toNamed(AppRoutes.CUSTOMERS);
                          controller.refreshAll();
                        },
                        icon: const Icon(Icons.groups_rounded, size: 18),
                        label: const Text('Daftar Pelanggan'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await Get.toNamed(AppRoutes.CUSTOMER_FORM);
                          controller.refreshAll();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: pastelMint,
                          foregroundColor: primaryGreen,
                        ),
                        icon: const Icon(
                          Icons.person_add_alt_1_rounded,
                          size: 18,
                        ),
                        label: const Text('Pelanggan Baru'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Section Header + Filter Pills
                Obx(() {
                  final activeDebts = controller.dueOrOverdueDebts;
                  final filteredList = activeDebts.where((d) {
                    if (_selectedFilter == 'overdue') return d.isOverdue;
                    if (_selectedFilter == 'upcoming') return !d.isOverdue;
                    return true;
                  }).toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Utang Aktif & Jatuh Tempo',
                            style: textTheme.titleMedium,
                          ),
                          Text(
                            '${filteredList.length} catatan',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: 'Semua (${activeDebts.length})',
                              selected: _selectedFilter == 'all',
                              onTap: () =>
                                  setState(() => _selectedFilter = 'all'),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'Lewat Tempo',
                              selected: _selectedFilter == 'overdue',
                              onTap: () =>
                                  setState(() => _selectedFilter = 'overdue'),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'Belum Tempo',
                              selected: _selectedFilter == 'upcoming',
                              onTap: () =>
                                  setState(() => _selectedFilter = 'upcoming'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (filteredList.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.receipt_long_outlined,
                                size: 36,
                                color: textSecondary,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Belum ada catatan utang pada kategori ini',
                                style: textTheme.bodyLarge,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredList.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final debt = filteredList[index];
                            final now = DateTime.now();
                            final isOverdue = debt.isOverdue;
                            final isToday = !isOverdue &&
                                debt.dueDate.year == now.year &&
                                debt.dueDate.month == now.month &&
                                debt.dueDate.day == now.day;

                            final cardColor = isOverdue
                                ? pastelPeach
                                : isToday
                                    ? pastelPistachio
                                    : pastelMint;
                            final statusLabel = isOverdue
                                ? 'LEWAT TEMPO'
                                : isToday
                                    ? 'HARI INI'
                                    : 'BELUM LUNAS';
                            final statusColor = isOverdue
                                ? dangerRed
                                : isToday
                                    ? secondaryGreen
                                    : primaryGreen;

                            return InkWell(
                              onTap: () async {
                                await Get.toNamed(
                                  AppRoutes.DEBT_DETAIL,
                                  arguments: debt,
                                );
                                controller.refreshAll();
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
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            debt.customerName,
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${debt.itemsNote} • Tempo ${_formatDate(debt.dueDate)}',
                                            style:
                                                textTheme.bodyMedium?.copyWith(
                                              color: primaryGreen,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            _formatRupiah(
                                              debt.remainingAmount,
                                            ),
                                            style: textTheme.labelMedium,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            statusLabel,
                                            style:
                                                textTheme.labelMedium?.copyWith(
                                              color: statusColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopCircleIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _TopCircleIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: primaryGreen),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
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