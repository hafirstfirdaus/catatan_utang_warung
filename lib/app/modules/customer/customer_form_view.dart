import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../main.dart';
import '../../data/models/customer_model.dart';
import 'customer_controller.dart';

class CustomerFormView extends StatefulWidget {
  const CustomerFormView({super.key});

  @override
  State<CustomerFormView> createState() => _CustomerFormViewState();
}

class _CustomerFormViewState extends State<CustomerFormView> {
  final CustomerController controller = Get.find<CustomerController>();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;

  CustomerModel? _editingCustomer;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is CustomerModel) {
      _editingCustomer = arg;
    }
    _nameCtrl = TextEditingController(text: _editingCustomer?.name ?? '');
    _phoneCtrl = TextEditingController(text: _editingCustomer?.phone ?? '');
    _addressCtrl = TextEditingController(text: _editingCustomer?.address ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickContact() async {
    final contact = await controller.importFromPhoneContacts();
    if (contact != null) {
      setState(() {
        if (contact.name.isNotEmpty) _nameCtrl.text = contact.name;
        if (contact.phone.isNotEmpty) _phoneCtrl.text = contact.phone;
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final success = await controller.saveCustomer(
      existing: _editingCustomer,
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
    );

    if (success) {
      Get.back();
      Get.snackbar(
        'Berhasil',
        _editingCustomer == null
            ? 'Pelanggan baru ditambahkan.'
            : 'Data pelanggan diperbarui.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isEdit = _editingCustomer != null;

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
                      isEdit ? 'Ubah Pelanggan' : 'Tambah Pelanggan',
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
                  children: [
                    if (!isEdit) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _pickContact,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: pastelMint,
                            foregroundColor: primaryGreen,
                          ),
                          icon: const Icon(Icons.contacts_outlined, size: 20),
                          label: const Text('Ambil dari Kontak HP'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Expanded(child: Divider(color: borderSubtle)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'atau isi data manual',
                              style: textTheme.bodyMedium,
                            ),
                          ),
                          const Expanded(child: Divider(color: borderSubtle)),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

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
                            const _RequiredFieldLabel(text: 'Nama Pelanggan'),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                hintText: 'Contoh: Bu Siti Aminah',
                                prefixIcon: Icon(
                                  Icons.person_outline_rounded,
                                  size: 20,
                                  color: textSecondary,
                                ),
                              ),
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                      ? 'Nama pelanggan wajib diisi'
                                      : null,
                            ),
                            const SizedBox(height: 16),

                            const _RequiredFieldLabel(
                              text: 'Nomor WhatsApp (08... / 628...)',
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                hintText: '081234567890',
                                prefixIcon: Icon(
                                  Icons.call_outlined,
                                  size: 20,
                                  color: textSecondary,
                                ),
                              ),
                              validator: (val) =>
                                  (val == null || val.trim().length < 9)
                                      ? 'Nomor WhatsApp tidak valid'
                                      : null,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Digunakan untuk kirim pengingat tagihan otomatis',
                              style: textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),

                            Text(
                              'Alamat / Catatan (Opsional)',
                              style: textTheme.labelMedium,
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _addressCtrl,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                hintText: 'Contoh: RT 02 / Blok C No. 4',
                                prefixIcon: Padding(
                                  padding: EdgeInsets.only(bottom: 24),
                                  child: Icon(
                                    Icons.location_on_outlined,
                                    size: 20,
                                    color: textSecondary,
                                  ),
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
                          : 'Simpan Pelanggan',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RequiredFieldLabel extends StatelessWidget {
  final String text;
  const _RequiredFieldLabel({required this.text});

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