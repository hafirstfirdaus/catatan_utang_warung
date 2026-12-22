import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../main.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/debt_model.dart';
import '../customer/customer_controller.dart';
import 'debt_controller.dart';

class DebtFormView extends StatefulWidget {
  const DebtFormView({super.key});

  @override
  State<DebtFormView> createState() => _DebtFormViewState();
}

class _DebtFormViewState extends State<DebtFormView> {
  final DebtController controller = Get.find<DebtController>();
  late final CustomerController customerController;
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _itemsCtrl;
  late final TextEditingController _amountCtrl;

  CustomerModel? _selectedCustomer;
  DebtModel? _editingDebt;
  late DateTime _dueDate;

  @override
  void initState() {
    super.initState();
    customerController = Get.isRegistered<CustomerController>()
        ? Get.find<CustomerController>()
        : Get.put(CustomerController());

    final arg = Get.arguments;
    if (arg is CustomerModel) {
      _selectedCustomer = arg;
    } else if (arg is DebtModel) {
      _editingDebt = arg;
    }

    _itemsCtrl = TextEditingController(text: _editingDebt?.itemsNote ?? '');
    _amountCtrl = TextEditingController(
      text: _editingDebt != null
          ? _editingDebt!.totalAmount.round().toString()
          : '',
    );
    _dueDate =
        _editingDebt?.dueDate ?? DateTime.now().add(const Duration(days: 7));

    if (_selectedCustomer == null &&
        _editingDebt == null &&
        customerController.customers.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        customerController.fetchCustomers();
      });
    }
  }

  @override
  void dispose() {
    _itemsCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  void _addNominal(int delta) {
    final current =
        int.tryParse(_amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    _amountCtrl.text = (current + delta).toString();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: primaryGreen,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final customerId = _editingDebt?.customerId ?? _selectedCustomer?.id ?? '';
    final customerName =
        _editingDebt?.customerName ?? _selectedCustomer?.name ?? '';

    if (customerId.isEmpty) {
      Get.snackbar('Validasi', 'Pilih pelanggan terlebih dahulu.');
      return;
    }

    final amount = double.tryParse(
          _amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;

    final success = await controller.saveDebt(
      existing: _editingDebt,
      customerId: customerId,
      customerName: customerName,
      itemsNote: _itemsCtrl.text.trim(),
      totalAmount: amount,
      dueDate: _dueDate,
    );

    if (success) {
      Get.back();
      Get.snackbar(
        'Berhasil',
        _editingDebt == null
            ? 'Catatan utang berhasil disimpan.'
            : 'Catatan utang diperbarui.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isEdit = _editingDebt != null;
    final activeCustomerName =
        _editingDebt?.customerName ?? _selectedCustomer?.name;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar Seragam 44x44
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
                      isEdit ? 'Ubah Catatan Utang' : 'Catat Utang Baru',
                      style: textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Header / Selector
                    if (activeCustomerName != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: pastelMint,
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
                                _initials(activeCustomerName),
                                style: textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pelanggan',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: primaryGreen,
                                    ),
                                  ),
                                  Text(
                                    activeCustomerName,
                                    style: textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Obx(() {
                        final list = customerController.customers;
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: DropdownButtonFormField<CustomerModel>(
                            initialValue: _selectedCustomer,
                            decoration: const InputDecoration(
                              labelText: 'Pilih Pelanggan *',
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                                color: textSecondary,
                              ),
                            ),
                            items: list
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setState(() => _selectedCustomer = val),
                            validator: (val) =>
                                val == null ? 'Wajib pilih pelanggan' : null,
                          ),
                        );
                      }),
                    const SizedBox(height: 16),

                    // Form Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _DebtFieldLabel(
                              text: 'Daftar Barang / Catatan Belanja',
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _itemsCtrl,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                hintText:
                                    'Contoh: Beras 5kg, Minyak Goreng 2L, Gula 1kg',
                              ),
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                      ? 'Catatan belanja wajib diisi'
                                      : null,
                            ),
                            const SizedBox(height: 16),

                            const _DebtFieldLabel(
                              text: 'Total Nominal Utang (Rp)',
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _amountCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                hintText: '50000',
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  child: Text(
                                    'Rp',
                                    style: textTheme.titleMedium,
                                  ),
                                ),
                              ),
                              validator: (val) {
                                final parsed = int.tryParse(val ?? '') ?? 0;
                                if (parsed <= 0) {
                                  return 'Masukkan nominal lebih dari 0';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 10),

                            // Quick Nominal Pills
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _QuickPill(
                                  label: '+10rb',
                                  onTap: () => _addNominal(10000),
                                ),
                                _QuickPill(
                                  label: '+25rb',
                                  onTap: () => _addNominal(25000),
                                ),
                                _QuickPill(
                                  label: '+50rb',
                                  onTap: () => _addNominal(50000),
                                ),
                                _QuickPill(
                                  label: '+100rb',
                                  onTap: () => _addNominal(100000),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            const _DebtFieldLabel(text: 'Tanggal Jatuh Tempo'),
                            const SizedBox(height: 6),
                            InkWell(
                              onTap: _pickDueDate,
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: bgCreamGreen,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: borderSubtle),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      size: 20,
                                      color: primaryGreen,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _formatDate(_dueDate),
                                        style: textTheme.bodyLarge,
                                      ),
                                    ),
                                    Text(
                                      'Ubah',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: secondaryGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Quick Due Date Presets
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _QuickPill(
                                  label: 'Besok',
                                  onTap: () => setState(
                                    () => _dueDate = DateTime.now()
                                        .add(const Duration(days: 1)),
                                  ),
                                ),
                                _QuickPill(
                                  label: '+3 Hari',
                                  onTap: () => setState(
                                    () => _dueDate = DateTime.now()
                                        .add(const Duration(days: 3)),
                                  ),
                                ),
                                _QuickPill(
                                  label: '+7 Hari',
                                  onTap: () => setState(
                                    () => _dueDate = DateTime.now()
                                        .add(const Duration(days: 7)),
                                  ),
                                ),
                                _QuickPill(
                                  label: '+30 Hari',
                                  onTap: () => setState(
                                    () => _dueDate = DateTime.now()
                                        .add(const Duration(days: 30)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: borderSubtle)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Obx(
              () => ElevatedButton.icon(
                onPressed: controller.isLoading.value ? null : _save,
                icon: controller.isLoading.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined, size: 18),
                label: Text(
                  controller.isLoading.value
                      ? 'Menyimpan...'
                      : isEdit
                          ? 'Simpan Perubahan'
                          : 'Simpan Catatan Utang',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DebtFieldLabel extends StatelessWidget {
  final String text;
  const _DebtFieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: style),
        const SizedBox(width: 4),
        Text('*', style: style?.copyWith(color: dangerRed)),
      ],
    );
  }
}

class _QuickPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickPill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: pastelMint,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ),
    );
  }
}