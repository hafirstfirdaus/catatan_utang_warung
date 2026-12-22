import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../main.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/debt_model.dart';
import '../../data/services/device_service.dart';
import '../../routes/app_routes.dart';
import '../debt/debt_controller.dart';
import 'customer_controller.dart';

class CustomerDetailView extends StatefulWidget {
  const CustomerDetailView({super.key});

  @override
  State<CustomerDetailView> createState() => _CustomerDetailViewState();
}

class _CustomerDetailViewState extends State<CustomerDetailView> {
  final CustomerController controller = Get.find<CustomerController>();
  late final DebtController debtController;
  final DeviceService _deviceService = DeviceService();
  late CustomerModel _initialCustomer;

  @override
  void initState() {
    super.initState();
    _initialCustomer = Get.arguments as CustomerModel;
    debtController = Get.isRegistered<DebtController>()
        ? Get.find<DebtController>()
        : Get.put(DebtController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debtController.fetchDebts();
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

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  Future<void> _sendWhatsAppReminder(
    CustomerModel customer,
    List<DebtModel> customerDebts,
    double totalActiveDebt,
  ) async {
    final activeDebts =
        customerDebts.where((d) => d.status != 'LUNAS').toList();

    if (activeDebts.isEmpty || totalActiveDebt <= 0) {
      Get.snackbar('Info', 'Pelanggan ini tidak memiliki utang aktif.');
      return;
    }

    final itemsSummary = activeDebts.map((d) => d.itemsNote).join(', ');
    activeDebts.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final earliestDue = activeDebts.first.dueDate;

    final launched = await _deviceService.sendWhatsAppReminder(
      phoneNumber: customer.phone,
      customerName: customer.name,
      itemsNote: itemsSummary,
      remainingAmount: totalActiveDebt,
      dueDate: earliestDue,
    );

    if (!launched) {
      Get.snackbar(
        'Gagal',
        'Tidak dapat membuka WhatsApp. Pastikan WhatsApp terpasang.',
      );
    }
  }

  void _confirmDelete(CustomerModel customer) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus Pelanggan?'),
        content: Text(
          'Data pelanggan "${customer.name}" akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteCustomer(customer.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: dangerRed),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final customer = controller.customers.firstWhereOrNull(
            (c) => c.id == _initialCustomer.id,
          ) ??
          _initialCustomer;
      final customerDebts = debtController.debtsByCustomer(customer.id);
      final totalActiveDebt = debtController.totalDebtByCustomer(customer.id);

      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    _CircleActionBtn(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Get.back(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        customer.name,
                        style: textTheme.headlineSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _CircleActionBtn(
                      icon: Icons.edit_outlined,
                      onTap: () async {
                        await Get.toNamed(
                          AppRoutes.CUSTOMER_FORM,
                          arguments: customer,
                        );
                        controller.fetchCustomers();
                      },
                    ),
                    const SizedBox(width: 6),
                    _CircleActionBtn(
                      icon: Icons.delete_outline_rounded,
                      iconColor: dangerRed,
                      onTap: () => _confirmDelete(customer),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Container(
                              height: 96,
                              width: double.infinity,
                              color: pastelMint,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.storefront_rounded,
                                size: 48,
                                color: primaryGreen.withValues(alpha: 0.25),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(0, -32),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        color: pastelPistachio,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 4,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        _initials(customer.name),
                                        style: textTheme.headlineSmall,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      customer.name,
                                      style: textTheme.headlineSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      spacing: 12,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.call_outlined,
                                              size: 16,
                                              color: textSecondary,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              customer.phone,
                                              style: textTheme.bodyMedium,
                                            ),
                                          ],
                                        ),
                                        if (customer.address.isNotEmpty)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.location_on_outlined,
                                                size: 16,
                                                color: textSecondary,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                customer.address,
                                                style: textTheme.bodyMedium,
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),

                                    // Total Sisa Utang Highlight
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: totalActiveDebt > 0
                                            ? pastelPeach
                                            : pastelSeafoam,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Total Sisa Utang Aktif',
                                            style:
                                                textTheme.bodyMedium?.copyWith(
                                              color: primaryGreen,
                                            ),
                                          ),
                                          Text(
                                            _formatRupiah(totalActiveDebt),
                                            style: textTheme.headlineSmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 14),

                                    // WhatsApp CTA
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () => _sendWhatsAppReminder(
                                          customer,
                                          customerDebts,
                                          totalActiveDebt,
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: whatsappGreen,
                                          foregroundColor:
                                              const Color(0xFF052E16),
                                        ),
                                        icon: const Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          size: 18,
                                        ),
                                        label:
                                            const Text('Tagih via WhatsApp'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        'Riwayat Utang Pelanggan',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),

                      // History List
                      if (customerDebts.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Belum ada riwayat utang',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium,
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: customerDebts.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final debt = customerDebts[index];
                            final isPaid = debt.status == 'LUNAS' ||
                                debt.remainingAmount <= 0;
                            final isOverdue = !isPaid && debt.isOverdue;

                            return InkWell(
                              onTap: () async {
                                await Get.toNamed(
                                  AppRoutes.DEBT_DETAIL,
                                  arguments: debt,
                                );
                                debtController.fetchDebts();
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isPaid
                                      ? pastelSeafoam
                                      : isOverdue
                                          ? pastelPeach
                                          : pastelMint,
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
                                            debt.itemsNote,
                                            style: textTheme.bodyLarge,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Jatuh tempo: ${_formatDate(debt.dueDate)}',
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
                                        Text(
                                          _formatRupiah(debt.remainingAmount),
                                          style: textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isPaid
                                                ? secondaryGreen
                                                : Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            isPaid
                                                ? 'LUNAS'
                                                : isOverdue
                                                    ? 'LEWAT TEMPO'
                                                    : 'BELUM LUNAS',
                                            style:
                                                textTheme.labelMedium?.copyWith(
                                              color: isPaid
                                                  ? Colors.white
                                                  : isOverdue
                                                      ? dangerRed
                                                      : primaryGreen,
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
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            await Get.toNamed(
              AppRoutes.DEBT_FORM,
              arguments: customer,
            );
            debtController.fetchDebts();
          },
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(
            'Catat Utang',
            style: textTheme.labelMedium?.copyWith(color: Colors.white),
          ),
        ),
      );
    });
  }
}

class _CircleActionBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  const _CircleActionBtn({
    required this.icon,
    required this.onTap,
    this.iconColor = primaryGreen,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: borderSubtle),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }
}