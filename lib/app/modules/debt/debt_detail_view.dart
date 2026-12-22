import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../main.dart';
import '../../data/models/debt_model.dart';
import '../../data/services/device_service.dart';
import '../../routes/app_routes.dart';
import '../customer/customer_controller.dart';
import 'debt_controller.dart';

class DebtDetailView extends StatefulWidget {
  const DebtDetailView({super.key});

  @override
  State<DebtDetailView> createState() => _DebtDetailViewState();
}

class _DebtDetailViewState extends State<DebtDetailView> {
  final DebtController controller = Get.find<DebtController>();
  late final CustomerController customerController;
  final DeviceService _deviceService = DeviceService();
  late DebtModel _initialDebt;

  @override
  void initState() {
    super.initState();
    _initialDebt = Get.arguments as DebtModel;
    customerController = Get.isRegistered<CustomerController>()
        ? Get.find<CustomerController>()
        : Get.put(CustomerController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchPayments(_initialDebt.id);
      if (customerController.customers.isEmpty) {
        customerController.fetchCustomers();
      }
    });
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

  String _formatDateTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${_formatDate(dt)} • $h:$min';
  }

  Future<void> _sendWhatsAppReminder(DebtModel debt) async {
    final customer = customerController.customers.firstWhereOrNull(
      (c) => c.id == debt.customerId,
    );

    if (customer == null || customer.phone.isEmpty) {
      Get.snackbar('Info', 'Nomor WhatsApp pelanggan tidak ditemukan.');
      return;
    }

    final launched = await _deviceService.sendWhatsAppReminder(
      phoneNumber: customer.phone,
      customerName: debt.customerName,
      itemsNote: debt.itemsNote,
      remainingAmount: debt.remainingAmount,
      dueDate: debt.dueDate,
    );

    if (!launched) {
      Get.snackbar(
        'Gagal',
        'Tidak dapat membuka WhatsApp. Pastikan WhatsApp terpasang.',
      );
    }
  }

  void _confirmDelete(DebtModel debt) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus Catatan Utang?'),
        content: Text(
          'Catatan utang "${debt.itemsNote}" milik ${debt.customerName} akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteDebt(debt.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: dangerRed),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showInstallmentSheet(DebtModel debt) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: borderSubtle,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Catat Cicilan / Pelunasan',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Sisa utang saat ini: ${_formatRupiah(debt.remainingAmount)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),

                // Quick Fill Pills
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      backgroundColor: pastelMint,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      label: Text(
                        '50% (${_formatRupiah(debt.remainingAmount / 2)})',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      onPressed: () {
                        amountCtrl.text =
                            (debt.remainingAmount / 2).round().toString();
                      },
                    ),
                    ActionChip(
                      backgroundColor: pastelPistachio,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      label: Text(
                        'Lunasi Semua (${_formatRupiah(debt.remainingAmount)})',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      onPressed: () {
                        amountCtrl.text =
                            debt.remainingAmount.round().toString();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Text(
                  'Nominal Bayar (Rp)',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    hintText: 'Masukkan nominal bayar',
                  ),
                  validator: (val) {
                    final parsed = double.tryParse(val ?? '') ?? 0;
                    if (parsed <= 0) return 'Nominal harus lebih dari 0';
                    if (parsed > debt.remainingAmount) {
                      return 'Nominal melebihi sisa utang';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                Text(
                  'Catatan Pembayaran (Opsional)',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Cicilan ke-1 tunai',
                  ),
                ),
                const SizedBox(height: 18),

                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: controller.isLoading.value
                          ? null
                          : () async {
                              if (!(formKey.currentState?.validate() ??
                                  false)) {
                                return;
                              }
                              final amount =
                                  double.parse(amountCtrl.text.trim());
                              final ok = await controller.addInstallment(
                                debt: debt,
                                amount: amount,
                                note: noteCtrl.text,
                              );
                              if (ok) {
                                Get.back();
                                Get.snackbar(
                                  'Berhasil',
                                  'Pembayaran cicilan berhasil dicatat.',
                                );
                              }
                            },
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: Text(
                        controller.isLoading.value
                            ? 'Menyimpan...'
                            : 'Simpan Pembayaran',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final debt = controller.debts.firstWhereOrNull(
            (d) => d.id == _initialDebt.id,
          ) ??
          _initialDebt;
      final isPaid = debt.status == 'LUNAS' || debt.remainingAmount <= 0;
      final isOverdue = !isPaid && debt.isOverdue;
      final progress = debt.totalAmount > 0
          ? (debt.paidAmount / debt.totalAmount).clamp(0.0, 1.0)
          : 0.0;

      final heroColor = isPaid
          ? pastelSeafoam
          : isOverdue
              ? pastelPeach
              : pastelMint;

      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    _DetailCircleBtn(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Get.back(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Detail Utang',
                        style: textTheme.headlineSmall,
                      ),
                    ),
                    _DetailCircleBtn(
                      icon: Icons.edit_outlined,
                      onTap: () async {
                        await Get.toNamed(
                          AppRoutes.DEBT_FORM,
                          arguments: debt,
                        );
                        controller.fetchDebts();
                      },
                    ),
                    const SizedBox(width: 6),
                    _DetailCircleBtn(
                      icon: Icons.delete_outline_rounded,
                      iconColor: dangerRed,
                      onTap: () => _confirmDelete(debt),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Summary Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: heroColor,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    debt.customerName,
                                    style: textTheme.titleMedium,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isPaid
                                        ? secondaryGreen
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    isPaid
                                        ? 'LUNAS'
                                        : isOverdue
                                            ? 'LEWAT TEMPO'
                                            : 'BELUM LUNAS',
                                    style: textTheme.labelMedium?.copyWith(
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
                            const SizedBox(height: 6),
                            Text(
                              debt.itemsNote,
                              style: textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 16),

                            Text(
                              'Sisa Tagihan',
                              style: textTheme.bodyMedium?.copyWith(
                                color: primaryGreen,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatRupiah(debt.remainingAmount),
                              style: textTheme.displayMedium?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),

                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.6),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  secondaryGreen,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total: ${_formatRupiah(debt.totalAmount)}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: primaryGreen,
                                  ),
                                ),
                                Text(
                                  'Dibayar: ${_formatRupiah(debt.paidAmount)}',
                                  style: textTheme.labelMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.event_available_rounded,
                                    size: 16,
                                    color: primaryGreen,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Jatuh Tempo: ${_formatDate(debt.dueDate)}',
                                    style: textTheme.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Action Buttons
                      if (!isPaid) ...[
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: ElevatedButton.icon(
                                onPressed: () => _showInstallmentSheet(debt),
                                icon: const Icon(
                                  Icons.payments_outlined,
                                  size: 18,
                                ),
                                label: const Text('Catat Cicilan'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                onPressed: () => _sendWhatsAppReminder(debt),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: whatsappGreen,
                                  foregroundColor: const Color(0xFF052E16),
                                ),
                                icon: const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 18,
                                ),
                                label: const Text('Tagih WA'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],

                      Text(
                        'Riwayat Cicilan (${controller.payments.length})',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),

                      if (controller.payments.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Belum ada pembayaran cicilan tercatat',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium,
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.payments.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final payment = controller.payments[index];
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: pastelSeafoam,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check_rounded,
                                      color: secondaryGreen,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          payment.note,
                                          style: textTheme.bodyLarge,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _formatDateTime(payment.paidAt),
                                          style: textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '+ ${_formatRupiah(payment.amount)}',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: secondaryGreen,
                                    ),
                                  ),
                                ],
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
      );
    });
  }
}

class _DetailCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  const _DetailCircleBtn({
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