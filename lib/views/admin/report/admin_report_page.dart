// =============================================================================
// FILE : lib/views/admin/report/admin_report_page.dart
//
// Halaman Laporan Pengaduan (Admin) — daftar pengaduan pelanggan.
// Diakses via tab "Laporan" di admin_shell.dart (IndexedStack).
// =============================================================================

import 'package:flutter/material.dart';

class AdminReportPage extends StatefulWidget {
  const AdminReportPage({super.key});

  @override
  State<AdminReportPage> createState() => _AdminReportPageState();
}

class _AdminReportPageState extends State<AdminReportPage> {
  static const Color _primaryBlue = Color(0xFF0D47A1);
  static const Color _accentBlue = Color(0xFF1565C0);
  static const Color _lightBlue = Color(0xFF1976D2);
  static const Color _scaffoldBg = Color(0xFFF0F4F8);
  static const Color _textPrimary = Color(0xFF1A2332);
  static const Color _textSecondary = Color(0xFF78909C);
  static const Color _textHint = Color(0xFF9E9E9E);

  int _activeFilter = 0;
  final TextEditingController _searchController = TextEditingController();

  final List<_ComplaintReport> _reports = const [
    _ComplaintReport(
      id: 'PGD-001',
      title: 'Air Keruh dan Berbau di Sektor C',
      customerName: 'Budi Santoso',
      category: 'Air Keruh/Kotor',
      date: '18 Feb 2026',
      status: 'Menunggu',
      statusColor: Color(0xFF6B7B8D),
      statusBg: Color(0xFFECEFF1),
      icon: Icons.water_drop_outlined,
      iconColor: Color(0xFF1976D2),
      iconBg: Color(0xFFE3F2FD),
    ),
    _ComplaintReport(
      id: 'PGD-002',
      title: 'Pipa Bocor di Depan Pagar Rumah',
      customerName: 'Siti Aminah',
      category: 'Pipa Bocor',
      date: '12 Feb 2026',
      status: 'Diproses',
      statusColor: Color(0xFFE65100),
      statusBg: Color(0xFFFFF3E0),
      icon: Icons.plumbing_outlined,
      iconColor: Color(0xFFE65100),
      iconBg: Color(0xFFFFF3E0),
    ),
    _ComplaintReport(
      id: 'PGD-003',
      title: 'Meteran Air Berputar Sangat Cepat',
      customerName: 'Agus Wijaya',
      category: 'Masalah Meteran',
      date: '05 Feb 2026',
      status: 'Selesai',
      statusColor: Color(0xFF2E7D32),
      statusBg: Color(0xFFE8F5E9),
      icon: Icons.speed_rounded,
      iconColor: Color(0xFF2E7D32),
      iconBg: Color(0xFFE8F5E9),
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_ComplaintReport> get _filteredReports {
    final query = _searchController.text.trim().toLowerCase();
    return _reports.where((report) {
      final matchesFilter = switch (_activeFilter) {
        1 => report.status == 'Menunggu',
        2 => report.status == 'Diproses',
        3 => report.status == 'Selesai',
        _ => true,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return report.title.toLowerCase().contains(query) ||
          report.customerName.toLowerCase().contains(query) ||
          report.id.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredReports;

    return Scaffold(
      backgroundColor: _scaffoldBg,
      appBar: _buildAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTopSection(),
          Expanded(child: _buildReportList(items)),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(72),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_primaryBlue, _lightBlue],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.description_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Laporan Pengaduan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Buku laporan pengaduan pelanggan',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari judul, pelanggan, atau ID laporan...',
              hintStyle: const TextStyle(color: _textHint, fontSize: 13.5),
              prefixIcon: const Icon(Icons.search_rounded, color: _textHint),
              filled: true,
              fillColor: const Color(0xFFF4F7FA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _filterChip(0, 'Semua'),
              const SizedBox(width: 8),
              _filterChip(1, 'Menunggu'),
              const SizedBox(width: 8),
              _filterChip(2, 'Diproses'),
              const SizedBox(width: 8),
              _filterChip(3, 'Selesai'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filterChip(int index, String label) {
    final active = _activeFilter == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeFilter = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? _accentBlue : const Color(0xFFF0F4F8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : _textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportList(List<_ComplaintReport> items) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inbox_outlined, size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text(
                'Tidak ada laporan pengaduan.',
                style: TextStyle(color: _textSecondary, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: items.length + 1,
      separatorBuilder: (_, index) =>
          index == 0 ? const SizedBox(height: 12) : const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Text(
            '${items.length} Laporan Pengaduan',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _textSecondary,
            ),
          );
        }
        return _buildReportCard(items[index - 1]);
      },
    );
  }

  Widget _buildReportCard(_ComplaintReport report) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: report.iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(report.icon, color: report.iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        report.title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                          height: 1.3,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: report.statusBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        report.status,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: report.statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  report.customerName,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: _textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      report.id,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _textHint,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.circle, size: 4, color: _textHint),
                    const SizedBox(width: 8),
                    Text(
                      report.date,
                      style: const TextStyle(fontSize: 11, color: _textHint),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.circle, size: 4, color: _textHint),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        report.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: _textHint),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComplaintReport {
  const _ComplaintReport({
    required this.id,
    required this.title,
    required this.customerName,
    required this.category,
    required this.date,
    required this.status,
    required this.statusColor,
    required this.statusBg,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
  });

  final String id;
  final String title;
  final String customerName;
  final String category;
  final String date;
  final String status;
  final Color statusColor;
  final Color statusBg;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
}
