// =============================================================================
// FILE : lib/views/admin/billing/admin_review_payment_sheet.dart
// Bottom sheet tinjau bukti transfer + setujui / tolak pembayaran.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/billing/data/models/bill_model.dart';
import 'package:ukl_pdam/features/billing/presentation/controllers/admin_billing_controller.dart';

class AdminReviewPaymentSheet extends StatelessWidget {
  const AdminReviewPaymentSheet({
    super.key,
    required this.controller,
    required this.bill,
  });

  final AdminBillingController controller;
  final BillModel bill;

  static const Color _primaryBlue = Color(0xFF1565C0);
  static const Color _textDark = Color(0xFF1A2332);
  static const Color _textGrey = Color(0xFF8A97A8);

  @override
  Widget build(BuildContext context) {
    final proofUrl = controller.paymentProofImageUrl(bill);
    final customerName = controller.displayCustomerName(bill);

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tinjau Pembayaran',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$customerName · ${bill.periodLabel}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: _textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Text(
                      'Total: ${controller.displayTotal(bill)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: proofUrl.isNotEmpty
                          ? Image.network(
                              proofUrl,
                              width: double.infinity,
                              height: 280,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return Container(
                                  height: 280,
                                  color: const Color(0xFFF0F4FA),
                                  alignment: Alignment.center,
                                  child: const CircularProgressIndicator(),
                                );
                              },
                              errorBuilder: (_, __, ___) => _proofPlaceholder(
                                'Gagal memuat gambar bukti dari server.',
                              ),
                            )
                          : _proofPlaceholder(
                              'Bukti transfer belum tersedia di server.',
                            ),
                    ),
                    const SizedBox(height: 24),
                    Obx(() {
                      final busy = controller.isReviewingPayment.value;
                      return Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: busy
                                  ? null
                                  : () => controller.rejectPayment(bill),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFC62828),
                                side: const BorderSide(
                                  color: Color(0xFFC62828),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: busy
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Tolak Pembayaran',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: busy
                                  ? null
                                  : () => controller.approvePayment(bill),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: busy
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Setujui Pembayaran',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _proofPlaceholder(String message) {
    return Container(
      width: double.infinity,
      height: 220,
      color: const Color(0xFFF0F4FA),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported_outlined,
              size: 40, color: Colors.grey.shade500),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
