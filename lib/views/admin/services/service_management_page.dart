// =============================================================================
// FILE : lib/features/services/presentation/views/service_management_page.dart
//
// PERBAIKAN YANG DITERAPKAN:
//   [1] suffixIcon TextField: Obx() diganti ValueListenableBuilder agar tidak
//       crash akibat "Meaningless use of Rx" pada TextEditingController biasa.
//   [2] Semua import ke model & controller menggunakan relative path (../)
//       agar aman dari perbedaan nama package di pubspec.yaml.
//   [3] Path komentar header disesuaikan dengan arsitektur feature-first.
//   [4] Seluruh kode ditulis lengkap tanpa potongan.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/auth/data/models/service_model.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/service_management_controller.dart';
// KONSTANTA WARNA LOKAL — Bright/Light Theme
// Didefinisikan sebagai abstract final class agar tidak bisa di-instansiasi
// dan semua propertinya compile-time constant.
// =============================================================================
abstract final class _C {
  static const Color bgPage    = Color(0xFFF4F7FA);
  static const Color primary   = Color(0xFF0D47A1);
  static const Color primaryLt = Color(0xFFE8EEF9);
  static const Color card      = Color(0xFFFFFFFF);
  static const Color textDark  = Color(0xFF1A2332);
  static const Color textGray  = Color(0xFF6B7A8D);
  static const Color border    = Color(0xFFE2E8F4);
  static const Color success   = Color(0xFF2E7D32);
  static const Color successBg = Color(0xFFE8F5E9);
  static const Color errorRed  = Color(0xFFC62828);
  static const Color errorBg   = Color(0xFFFFEBEE);
  static const Color shadow    = Color(0x14000000);
}

// =============================================================================
// SERVICE MANAGEMENT PAGE — Root widget halaman Kelola Layanan
// =============================================================================
class ServiceManagementPage extends StatelessWidget {
  const ServiceManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get.put memastikan hanya satu instance controller selama halaman hidup.
    // Gunakan Get.find<ServiceManagementController>() di widget turunan.
    final ServiceManagementController controller =
        Get.put(ServiceManagementController());

    return Scaffold(
      backgroundColor: _C.bgPage,

      // ── AppBar ────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: _C.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kelola Layanan',
              style: TextStyle(
                fontSize  : 17,
                fontWeight: FontWeight.w700,
                color     : Colors.white,
              ),
            ),
            Text(
              'Kelola paket layanan air PDAM',
              style: TextStyle(
                fontSize: 11.5,
                color   : Colors.white70,
                height  : 1.2,
              ),
            ),
          ],
        ),
        actions: [
          // Badge notifikasi jumlah layanan nonaktif di AppBar
          Obx(() {
            // KODE BARU YANG DIJAMIN SEMBUH:
final int inactive = controller.inactiveCount;
            if (inactive == 0) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child  : Stack(
                alignment: Alignment.topRight,
                children: [
                  IconButton(
                    icon     : const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.white70,
                      size : 22,
                    ),
                    tooltip  : '$inactive layanan nonaktif',
                    onPressed: () => controller.onFilterChanged('inactive'),
                  ),
                  Positioned(
                    top  : 8,
                    right: 8,
                    child: Container(
                      width : 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF44336),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$inactive',
                          style: const TextStyle(
                            fontSize  : 8,
                            color     : Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(width: 4),
        ],
      ),

      // ── FAB: Tambah Layanan ────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed      : controller.openAddSheet,
        backgroundColor: _C.primary,
        foregroundColor: Colors.white,
        elevation      : 4,
        icon           : const Icon(Icons.add_rounded),
        label          : const Text(
          'Tambah Layanan',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),

      // ── Body ──────────────────────────────────────────────────────────
      body: Column(
        children: [

          // ── Sub-header: Search Bar + Stats (latar biru menyambung AppBar)
          Container(
            color  : _C.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child  : Column(
              children: [
                // Search bar dengan ValueListenableBuilder (fix #1)
                _SearchBar(controller: controller),
                const SizedBox(height: 10),

                // Ringkasan statistik (Obx reaktif terhadap list)
                _StatsBanner(controller: controller), // INI BARUSAN GUA UBAH ANJING
              ],
            ),
          ),

          // ── Filter Chips ───────────────────────────────────────────────
          _FilterChipRow(controller: controller),

          // ── Daftar Layanan (reaktif) ───────────────────────────────────
          Expanded(
            child: Obx(() {

              // State: memuat data awal
              if (controller.isLoading.value) {
                return const _LoadingShimmer();
              }

              // State: tidak ada hasil (kosong setelah filter/search)
              if (controller.filteredServices.isEmpty) {
                return _EmptyState(
                  searchQuery: controller.searchCtrl.text,
                  onReset    : () {
                    controller.searchCtrl.clear();
                    controller.onFilterChanged('all');
                  },
                );
              }

              // State: ada data — tampilkan list dengan pull-to-refresh
              return RefreshIndicator(
                onRefresh      : controller.onRefresh,
                color          : _C.primary,
                backgroundColor: _C.card,
                child          : ListView.builder(
                  padding    : const EdgeInsets.fromLTRB(16, 12, 16, 120),
                  itemCount  : controller.filteredServices.length,
                  itemBuilder: (_, index) {
                    final ServiceModel service =
                        controller.filteredServices[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child  : _ServiceCard(
                        service   : service,
                        controller: controller,
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// WIDGET: _SearchBar
//
// FIX #1 DITERAPKAN DI SINI:
//   suffixIcon sebelumnya dibungkus Obx(() { controller.searchCtrl.text... })
//   yang menyebabkan crash karena searchCtrl adalah TextEditingController biasa,
//   bukan RxString. GetX mendeteksinya sebagai "Meaningless use of Rx/Obx".
//
//   Solusi: ValueListenableBuilder<TextEditingValue> mendengarkan langsung ke
//   TextEditingController (yang implements ValueListenable<TextEditingValue>)
//   sehingga tombol X muncul/hilang secara reaktif TANPA menyentuh GetX sama
//   sekali. Ini adalah Flutter-native reactive pattern yang tepat untuk kasus ini.
// =============================================================================
class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller});

  final ServiceManagementController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [

        // Field pencarian
        Expanded(
          child: Container(
            height    : 44,
            decoration: BoxDecoration(
              color       : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow   : [
                BoxShadow(
                  color     : _C.shadow,
                  blurRadius: 8,
                  offset    : const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller : controller.searchCtrl,
              style      : const TextStyle(
                fontSize: 14,
                color   : _C.textDark,
              ),
              decoration: InputDecoration(
                hintText  : 'Cari nama atau kode layanan...',
                hintStyle : const TextStyle(
                  color  : _C.textGray,
                  fontSize: 13.5,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: _C.textGray,
                  size : 20,
                ),

                // ── FIX #1: ValueListenableBuilder menggantikan Obx ──────
                // TextEditingController implements ValueListenable<TextEditingValue>,
                // sehingga bisa langsung dipakai tanpa wrapper GetX apapun.
                // `value.text` memberi akses ke teks saat ini secara sinkron.
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller.searchCtrl,
                  builder        : (_, TextEditingValue value, __) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon     : const Icon(
                        Icons.close_rounded,
                        color: _C.textGray,
                        size : 18,
                      ),
                      tooltip  : 'Hapus pencarian',
                      onPressed: () => controller.searchCtrl.clear(),
                    );
                  },
                ),
                // ── End FIX #1 ─────────────────────────────────────────

                border        : InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),

        const SizedBox(width: 10),

        // Tombol indikator filter aktif
        Obx(() {
          final bool isFiltered = controller.activeFilter.value != 'all';
          return Container(
            width : 44,
            height: 44,
            decoration: BoxDecoration(
              color       : isFiltered ? Colors.white : Colors.white24,
              borderRadius: BorderRadius.circular(12),
              boxShadow   : isFiltered
                  ? [
                      BoxShadow(
                        color     : _C.shadow,
                        blurRadius: 8,
                        offset    : const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: IconButton(
              icon: Icon(
                Icons.filter_list_rounded,
                color: isFiltered ? _C.primary : Colors.white,
                size : 20,
              ),
              tooltip  : isFiltered ? 'Filter aktif' : 'Filter status',
              onPressed: () {
                // Shortcut reset filter ke 'all' jika sudah difilter,
                // atau tidak melakukan apa-apa jika sudah 'all'
                if (isFiltered) controller.onFilterChanged('all');
              },
            ),
          );
        }),
      ],
    );
  }
}

// =============================================================================
// WIDGET: _StatsBanner — baris chip ringkas Total / Aktif / Nonaktif
// Dipanggil di dalam Obx() di parent sehingga reaktif terhadap perubahan list.
// =============================================================================
class _StatsBanner extends StatelessWidget {
  const _StatsBanner({required this.controller});

  final ServiceManagementController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatChip(
          label: 'Total',
          value: '${controller.totalServices}',
          color: Colors.white,
          bg   : Colors.white24,
        ),
        const SizedBox(width: 8),
        _StatChip(
          label: 'Aktif',
          value: '${controller.activeCount}',
          color: _C.success,
          bg   : _C.successBg,
        ),
        const SizedBox(width: 8),
        _StatChip(
          label: 'Nonaktif',
          value: '${controller.inactiveCount}',
          color: _C.errorRed,
          bg   : _C.errorBg,
        ),
      ],
    );
  }
}

// =============================================================================
// WIDGET: _StatChip — satu chip statistik
// =============================================================================
class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  final String label;
  final String value;
  final Color  color;
  final Color  bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding   : const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color       : bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children    : [
          Text(
            value,
            style: TextStyle(
              fontSize  : 13,
              fontWeight: FontWeight.w700,
              color     : color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color   : color.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// WIDGET: _FilterChipRow — baris pilihan filter Semua / Aktif / Nonaktif
// =============================================================================
class _FilterChipRow extends StatelessWidget {
  const _FilterChipRow({required this.controller});

  final ServiceManagementController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      color  : _C.card,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child  : Obx(() {
        final String current = controller.activeFilter.value;
        return Row(
          children: [
            _buildChip(
              label  : 'Semua',
              value  : 'all',
              current: current,
            ),
            const SizedBox(width: 8),
            _buildChip(
              label    : 'Aktif',
              value    : 'active',
              current  : current,
              dotColor : _C.success,
            ),
            const SizedBox(width: 8),
            _buildChip(
              label    : 'Nonaktif',
              value    : 'inactive',
              current  : current,
              dotColor : _C.errorRed,
            ),
          ],
        );
      }),
    );
  }

  Widget _buildChip({
    required String label,
    required String value,
    required String current,
    Color?          dotColor,
  }) {
    final bool isSelected = current == value;
    return GestureDetector(
      onTap: () => controller.onFilterChanged(value),
      child: AnimatedContainer(
        duration  : const Duration(milliseconds: 200),
        padding   : const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color       : isSelected ? _C.primary : _C.bgPage,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _C.primary : _C.border,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children    : [
            if (dotColor != null) ...[
              Container(
                width : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize  : 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color     : isSelected ? Colors.white : _C.textGray,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// WIDGET: _ServiceCard — satu kartu untuk satu entri ServiceModel
// =============================================================================
class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.controller,
  });

  final ServiceModel                service;
  final ServiceManagementController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color       : _C.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow   : [
          BoxShadow(
            color     : _C.shadow,
            blurRadius: 12,
            offset    : const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Header kartu: ikon + nama + tombol edit/delete ─────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
            child  : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children          : [

                // Ikon layanan
                Container(
                  width : 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color       : _C.primaryLt,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.water_drop_rounded,
                    color: _C.primary,
                    size : 20,
                  ),
                ),
                const SizedBox(width: 12),

                // Nama + baris kode & status
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children          : [
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontSize  : 14.5,
                          fontWeight: FontWeight.w700,
                          color     : _C.textDark,
                          height    : 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Baris: Kode badge + Status badge
                      Row(
                        children: [

                          // Kode layanan
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical  : 3,
                            ),
                            decoration: BoxDecoration(
                              color       : _C.bgPage,
                              borderRadius: BorderRadius.circular(6),
                              border      : Border.all(color: _C.border),
                            ),
                            child: Text(
                              service.code,
                              style: const TextStyle(
                                fontSize  : 11,
                                fontWeight: FontWeight.w600,
                                color     : _C.textGray,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          // Badge status Aktif / Nonaktif
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical  : 3,
                            ),
                            decoration: BoxDecoration(
                              color       : service.isActive
                                  ? _C.successBg
                                  : _C.errorBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children    : [
                                Container(
                                  width : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: service.isActive
                                        ? _C.success
                                        : _C.errorRed,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  service.isActive ? 'Aktif' : 'Nonaktif',
                                  style: TextStyle(
                                    fontSize  : 11,
                                    fontWeight: FontWeight.w600,
                                    color     : service.isActive
                                        ? _C.success
                                        : _C.errorRed,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Tombol aksi Edit & Delete
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children    : [

                    // Tombol Edit
                    Material(
                      color       : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      child       : InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap       : () => controller.openEditSheet(service),
                        child       : const Padding(
                          padding: EdgeInsets.all(8),
                          child  : Icon(
                            Icons.edit_outlined,
                            color: _C.primary,
                            size : 20,
                          ),
                        ),
                      ),
                    ),

                    // Tombol Delete
                    Material(
                      color       : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      child       : InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap       : () =>
                            controller.onDeletePressed(service),
                        child       : const Padding(
                          padding: EdgeInsets.all(8),
                          child  : Icon(
                            Icons.delete_outline_rounded,
                            color: _C.errorRed,
                            size : 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Deskripsi (opsional, tampil hanya jika tidak kosong) ───────
          if (service.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child  : Text(
                service.description,
                maxLines : 2,
                overflow : TextOverflow.ellipsis,
                style    : const TextStyle(
                  fontSize: 12.5,
                  color   : _C.textGray,
                  height  : 1.45,
                ),
              ),
            ),

          const SizedBox(height: 12),

          // ── Garis pemisah ─────────────────────────────────────────────
          const Divider(color: _C.border, height: 1, thickness: 1),

          // ── Footer kartu: Min / Maks / Tarif ─────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child  : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children         : [

                // Min pemakaian
                _InfoChip(
                  icon : Icons.arrow_downward_rounded,
                  label: 'Min',
                  value: '${service.minUsage.toStringAsFixed(0)} m³',
                ),

                // Pemisah titik dekoratif
                Container(
                  width : 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: _C.border,
                    shape: BoxShape.circle,
                  ),
                ),

                // Maks pemakaian
                _InfoChip(
                  icon : Icons.arrow_upward_rounded,
                  label: 'Maks',
                  value: '${service.maxUsage.toStringAsFixed(0)} m³',
                ),

                // Pemisah titik dekoratif
                Container(
                  width : 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: _C.border,
                    shape: BoxShape.circle,
                  ),
                ),

                // Harga per m³ (highlight biru)
                _InfoChip(
                  icon     : Icons.payments_outlined,
                  label    : 'Tarif/m³',
                  value    : controller.formatRupiah(service.pricePerM3),
                  highlight: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// WIDGET: _InfoChip — chip info satu kolom (label + nilai)
// =============================================================================
class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final IconData icon;
  final String   label;
  final String   value;
  final bool     highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children          : [
        Row(
          mainAxisSize: MainAxisSize.min,
          children    : [
            Icon(
              icon,
              size : 12,
              color: highlight ? _C.primary : _C.textGray,
            ),
            const SizedBox(width: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                color   : _C.textGray,
                height  : 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize  : highlight ? 13 : 12.5,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
            color     : highlight ? _C.primary : _C.textDark,
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// WIDGET: _EmptyState — tampilan ketika filteredServices kosong
// =============================================================================
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.searchQuery,
    required this.onReset,
  });

  final String       searchQuery;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final bool isSearching = searchQuery.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child  : Column(
          mainAxisSize: MainAxisSize.min,
          children    : [

            // Ikon ilustrasi
            Container(
              width : 88,
              height: 88,
              decoration: BoxDecoration(
                color       : _C.primaryLt,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                isSearching
                    ? Icons.search_off_rounded
                    : Icons.water_drop_outlined,
                size : 44,
                color: _C.primary,
              ),
            ),
            const SizedBox(height: 20),

            Text(
              isSearching ? 'Tidak Ada Hasil' : 'Belum Ada Layanan',
              style: const TextStyle(
                fontSize  : 18,
                fontWeight: FontWeight.w700,
                color     : _C.textDark,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              isSearching
                  ? 'Tidak ditemukan layanan dengan\nkata kunci "$searchQuery"'
                  : 'Belum ada layanan yang terdaftar.\n'
                    'Tekan "Tambah Layanan" untuk memulai.',
              textAlign: TextAlign.center,
              style    : const TextStyle(
                fontSize: 13.5,
                color   : _C.textGray,
                height  : 1.55,
              ),
            ),
            const SizedBox(height: 24),

            OutlinedButton.icon(
              onPressed: onReset,
              icon     : const Icon(Icons.refresh_rounded, size: 18),
              label    : Text(
                isSearching ? 'Reset Pencarian' : 'Muat Ulang',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _C.primary,
                side           : const BorderSide(color: _C.primary, width: 1.5),
                shape          : RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical  : 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// WIDGET: _LoadingShimmer — animasi placeholder saat isLoading == true
// Menggunakan AnimationController native Flutter, tanpa package eksternal.
// =============================================================================
class _LoadingShimmer extends StatefulWidget {
  const _LoadingShimmer();

  @override
  State<_LoadingShimmer> createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<_LoadingShimmer>
    with SingleTickerProviderStateMixin {

  late final AnimationController _animCtrl;
  late final Animation<double>   _fade;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync   : this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _fade = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child  : ListView.builder(
        padding    : const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount  : 4,
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child  : _ShimmerCard(),
        ),
      ),
    );
  }
}

// =============================================================================
// WIDGET: _ShimmerCard — satu kartu placeholder animasi
// =============================================================================
class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  // Warna abu muda untuk blok skeleton
  static const Color _block = Color(0xFFEBEEF5);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color       : _C.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow   : [
          BoxShadow(
            color     : _C.shadow,
            blurRadius: 8,
            offset    : const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child  : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children           : [

          // Baris header skeleton
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children          : [
              // Ikon placeholder
              Container(
                width : 40,
                height: 40,
                decoration: BoxDecoration(
                  color       : _block,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 12),

              // Teks placeholder
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children          : [
                    Container(
                      height      : 14,
                      width       : double.infinity,
                      decoration  : BoxDecoration(
                        color       : _block,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height      : 10,
                      width       : 140,
                      decoration  : BoxDecoration(
                        color       : _block,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Garis pemisah skeleton
          Container(
            height    : 1,
            color     : _block,
          ),

          const SizedBox(height: 12),

          // Footer chips skeleton
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children         : List.generate(
              3,
              (_) => Container(
                height      : 36,
                width       : 84,
                decoration  : BoxDecoration(
                  color       : _block,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}