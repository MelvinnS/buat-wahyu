// =============================================================================
// FILE : lib/views/admin/billing/admin_add_bill_sheet.dart
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/auth/data/models/customer_model.dart';
import 'package:ukl_pdam/features/billing/presentation/controllers/admin_billing_controller.dart';

class AdminAddBillSheet extends StatelessWidget {
  const AdminAddBillSheet({super.key, required this.controller});

  final AdminBillingController controller;

  static const Color _primaryBlue = Color(0xFF0D47A1);
  static const Color _textPrimary = Color(0xFF1A2332);
  static const Color _textSecondary = Color(0xFF78909C);
  static const Color _scaffoldBg = Color(0xFFF0F4F8);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Form(
            key: controller.formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDE3EA),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _primaryBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: _primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tambah Tagihan',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: _textPrimary,
                            ),
                          ),
                          Text(
                            'Buat tagihan baru untuk pelanggan',
                            style: TextStyle(
                              fontSize: 12,
                              color: _textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                      color: _textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),
                _label('Pelanggan'),
                const SizedBox(height: 6),
                Obx(() {
                  if (controller.customers.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _scaffoldBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Daftar pelanggan kosong. Muat ulang halaman atau tambah pelanggan terlebih dahulu.',
                        style: TextStyle(fontSize: 12, color: _textSecondary),
                      ),
                    );
                  }

                  return DropdownButtonFormField<CustomerModel>(
                    value: controller.selectedCustomer.value,
                    isExpanded: true,
                    decoration: _fieldDecoration(
                      hint: 'Pilih pelanggan',
                      icon: Icons.person_outline_rounded,
                    ),
                    items: controller.customers
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              '${c.name} · ${c.customerNumber}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (c) => controller.selectedCustomer.value = c,
                    validator: (v) =>
                        v == null ? 'Pilih pelanggan terlebih dahulu' : null,
                  );
                }),
                Obx(() {
                  final preview = controller.measurementNumberPreview(
                    controller.selectedCustomer.value,
                  );
                  if (preview == null || preview.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _primaryBlue.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _primaryBlue.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.speed_outlined,
                            size: 18,
                            color: _primaryBlue.withOpacity(0.85),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'measurement_number: $preview',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: _primaryBlue.withOpacity(0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 14),
                _label('Bulan / Periode Tagihan'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: controller.periodController,
                  validator: controller.validatePeriod,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _fieldDecoration(
                    hint: 'Contoh: Juni 2026',
                    icon: Icons.calendar_month_outlined,
                  ),
                ),
                const SizedBox(height: 14),
                _label('Pemakaian Air — usage_value (m³)'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: controller.usageController,
                  validator: controller.validateUsage,
                  onChanged: controller.onUsageInputChanged,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: _fieldDecoration(
                    hint: 'Minimal 0,01 — contoh: 25',
                    icon: Icons.water_drop_outlined,
                  ),
                ),
                const SizedBox(height: 14),
                _buildEstimatedTotalInfo(),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: controller.isSubmitting.value
                            ? null
                            : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _textSecondary,
                          side: const BorderSide(color: Color(0xFFDDE3EA)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Obx(
                        () => ElevatedButton.icon(
                          onPressed: controller.isSubmitting.value
                              ? null
                              : controller.submitCreateBill,
                          icon: controller.isSubmitting.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_rounded, size: 18),
                          label: const Text(
                            'Simpan',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryBlue,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                _primaryBlue.withOpacity(0.5),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEstimatedTotalInfo() {
    final tariff = controller.estimatedTariffPerM3;

    return Obx(() {
      final usage = controller.previewUsageM3.value;
      final hasUsage = usage >= 0.01;
      final totalLabel = controller.estimatedTotalLabel;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF81C784).withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: _primaryBlue.withOpacity(0.9),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Total tagihan (otomatis backend)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Nominal resmi dihitung server: usage_value × tarif paket layanan di database. '
              'Admin tidak perlu mengisi total Rupiah manual.',
              style: TextStyle(
                fontSize: 11.5,
                color: _textSecondary.withOpacity(0.95),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Perkiraan lokal (acuan Rp ${tariff.toStringAsFixed(0)}/m³):',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hasUsage
                  ? '${usage == usage.roundToDouble() ? usage.toInt() : usage.toStringAsFixed(1)} m³ × Rp ${tariff.toStringAsFixed(0)} ≈ $totalLabel'
                  : 'Isi pemakaian air untuk melihat perkiraan total.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: hasUsage ? _primaryBlue : _textSecondary,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: _textPrimary,
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: _textSecondary.withOpacity(0.7),
        fontSize: 13,
      ),
      prefixIcon: Icon(icon, color: _textSecondary, size: 20),
      filled: true,
      fillColor: _scaffoldBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFDDE3EA)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFDDE3EA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _primaryBlue, width: 1.5),
      ),
      errorStyle: const TextStyle(fontSize: 11),
    );
  }
}
