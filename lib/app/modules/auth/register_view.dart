import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  int _passwordStrength(String val) {
    if (val.isEmpty) return 0;
    int score = 0;
    if (val.length >= 6) score++;
    if (val.length >= 8 && RegExp(r'[A-Z]').hasMatch(val)) score++;
    if (val.length >= 8 && RegExp(r'[0-9]').hasMatch(val)) score++;
    return score;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();
    final strength = _passwordStrength(_passCtrl.text);
    final isMatched =
        _confirmCtrl.text.isNotEmpty && _confirmCtrl.text == _passCtrl.text;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun Warung')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Buat akun pemilik warung agar data pelanggan dan utang tersimpan aman di cloud maupun perangkat.',
                style: TextStyle(fontSize: 14, color: Color(0xFF5C6B62)),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8E4)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x08000000),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RichText(
                      text: const TextSpan(
                        text: 'Email Pemilik Warung ',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111814),
                        ),
                        children: [
                          TextSpan(
                            text: '*',
                            style: TextStyle(color: Color(0xFFDC2626)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'contoh@warungmaju.id',
                        prefixIcon: Icon(Icons.mail_outline,
                            size: 18, color: Color(0xFF5C6B62)),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email wajib diisi';
                        }
                        if (!v.contains('@')) return 'Format email tidak valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    RichText(
                      text: const TextSpan(
                        text: 'Kata Sandi (Min. 6 Karakter) ',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111814),
                        ),
                        children: [
                          TextSpan(
                            text: '*',
                            style: TextStyle(color: Color(0xFFDC2626)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: _obscurePassword,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Minimal 6 karakter',
                        prefixIcon: const Icon(Icons.lock_outline,
                            size: 18, color: Color(0xFF5C6B62)),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 18,
                            color: const Color(0xFF5C6B62),
                          ),
                          onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.length < 6) {
                          return 'Kata sandi minimal 6 karakter';
                        }
                        return null;
                      },
                    ),
                    // 3-Segment Password Strength Indicator Bar
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: List.generate(3, (i) {
                                Color segColor = const Color(0xFFE2E8E4);
                                if (strength >= 3) {
                                  segColor = const Color(0xFF16A34A);
                                } else if (strength == 2 && i < 2) {
                                  segColor = const Color(0xFFD97706);
                                } else if (strength == 1 && i == 0) {
                                  segColor = const Color(0xFFDC2626);
                                }
                                return Expanded(
                                  child: Container(
                                    height: 6,
                                    margin: EdgeInsets.only(right: i < 2 ? 4 : 0),
                                    decoration: BoxDecoration(
                                      color: segColor,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            strength >= 3
                                ? 'Kuat'
                                : strength == 2
                                    ? 'Sedang'
                                    : 'Lemah',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: strength >= 3
                                  ? const Color(0xFF14532D)
                                  : strength == 2
                                      ? const Color(0xFF92400E)
                                      : const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: const TextSpan(
                            text: 'Ulangi Kata Sandi ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF111814),
                            ),
                            children: [
                              TextSpan(
                                text: '*',
                                style: TextStyle(color: Color(0xFFDC2626)),
                              ),
                            ],
                          ),
                        ),
                        if (_confirmCtrl.text.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isMatched
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isMatched ? Icons.check_circle : Icons.error,
                                  size: 13,
                                  color: isMatched
                                      ? const Color(0xFF16A34A)
                                      : const Color(0xFFDC2626),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isMatched ? 'Cocok' : 'Belum cocok',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: isMatched
                                        ? const Color(0xFF14532D)
                                        : const Color(0xFF991B1B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _confirmCtrl,
                      obscureText: _obscurePassword,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Ketik ulang kata sandi',
                        prefixIcon: const Icon(Icons.lock_reset,
                            size: 18, color: Color(0xFF5C6B62)),
                        suffixIcon: isMatched
                            ? const Icon(Icons.verified,
                                size: 18, color: Color(0xFF16A34A))
                            : null,
                      ),
                      validator: (v) {
                        if (v != _passCtrl.text) {
                          return 'Konfirmasi kata sandi tidak cocok';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    Obx(() {
                      if (controller.errorMessage.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          controller.errorMessage.value,
                          style: const TextStyle(
                            color: Color(0xFF991B1B),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }),
                    Obx(() => ElevatedButton(
                          onPressed: controller.isLoading.value
                              ? null
                              : () {
                                  if (_formKey.currentState!.validate()) {
                                    controller.register(
                                        _emailCtrl.text, _passCtrl.text);
                                  }
                                },
                          child: controller.isLoading.value
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Daftar Sekarang'),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: Get.back,
                child: const Text(
                  'Sudah punya akun? Masuk di sini',
                  style: TextStyle(
                    color: Color(0xFF1B5E20),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}