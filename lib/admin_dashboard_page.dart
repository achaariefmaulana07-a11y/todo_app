import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_page.dart';
import 'theme_helper.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  String _selectedFilter = 'Semua'; // 'Semua', 'Menunggu', 'Diproses', 'Selesai'

  /// Fungsi untuk mengubah status pengaduan di Firestore
  Future<void> _updateStatus(BuildContext context, String docId, String statusBaru) async {
    try {
      await FirebaseFirestore.instance.collection('pengaduan').doc(docId).update({
        'status': statusBaru,
      });
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Status berhasil diubah menjadi $statusBaru"),
          backgroundColor: AppColors.primaryLight,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal mengubah status: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  /// Fungsi Konfirmasi Keluar (Logout)
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.power_settings_new_rounded, color: Colors.redAccent),
            SizedBox(width: 8),
            Text("Keluar Admin", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text("Apakah Anda yakin ingin keluar dari sesi Admin HalloDesa ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text("Keluar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Stream untuk menghitung statistik laporan di sistem
    final Stream<QuerySnapshot> allComplaintsStream = FirebaseFirestore.instance
        .collection('pengaduan')
        .snapshots();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Elegant Header Section
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppColors.greenGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
              boxShadow: AppColors.softShadow,
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "HalloDesa Admin",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Panel Kontrol Aspirasi Warga",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => _confirmLogout(context),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white24, width: 2),
                            ),
                            child: const CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.logout_rounded,
                                color: Colors.redAccent,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Stats Summary
                    StreamBuilder<QuerySnapshot>(
                      stream: allComplaintsStream,
                      builder: (context, snapshot) {
                        final docs = snapshot.data?.docs ?? [];
                        final total = docs.length;
                        final pending = docs.where((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return data['status'] == 'Menunggu';
                        }).length;
                        final processing = docs.where((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return data['status'] == 'Diproses';
                        }).length;
                        final done = docs.where((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return data['status'] == 'Selesai';
                        }).length;

                        return Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                "Semua", 
                                total.toString(), 
                                Icons.description_outlined,
                                Colors.blue.shade700,
                                Colors.blue.shade50,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildStatCard(
                                "Menunggu", 
                                pending.toString(), 
                                Icons.pending_actions_rounded,
                                Colors.orange.shade700,
                                Colors.orange.shade50,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildStatCard(
                                "Diproses", 
                                processing.toString(), 
                                Icons.sync_rounded,
                                Colors.cyan.shade700,
                                Colors.cyan.shade50,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildStatCard(
                                "Selesai", 
                                done.toString(), 
                                Icons.check_circle_outline_rounded,
                                Colors.green.shade700,
                                Colors.green.shade50,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Filters Section (ChoiceChips)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Semua', 'Menunggu', 'Diproses', 'Selesai'].map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        filter,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primaryLight,
                      backgroundColor: Colors.white,
                      checkmarkColor: Colors.white,
                      elevation: isSelected ? 2 : 0,
                      side: BorderSide(
                        color: isSelected ? Colors.transparent : Colors.black.withValues(alpha: 0.08),
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedFilter = filter;
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // StreamBuilder untuk Daftar Pengaduan Warga
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('pengaduan')
                  .orderBy('created_at', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primaryLight));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                // Filter data secara lokal agar tidak membutuhkan indeks komposit
                final allDocs = snapshot.data!.docs;
                final filteredDocs = allDocs.where((doc) {
                  if (_selectedFilter == 'Semua') return true;
                  final data = doc.data() as Map<String, dynamic>;
                  return data['status'] == _selectedFilter;
                }).toList();

                if (filteredDocs.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final docId = filteredDocs[index].id;
                    final data = filteredDocs[index].data() as Map<String, dynamic>;
                    
                    final dusun = data['dusun'] ?? '-';
                    final kelurahan = data['kelurahan'] ?? '-';
                    final isiLaporan = data['isi_laporan'] ?? '-';
                    final status = data['status'] ?? 'Menunggu';
                    final pengirim = data['user_email'] ?? 'Unknown';
                    final createdAt = data['created_at'];

                    return AdminPengaduanCard(
                      sender: pengirim,
                      location: "Dsn. $dusun, Kel. $kelurahan",
                      description: isiLaporan,
                      status: status,
                      dateStr: AppStyles.formatDate(createdAt),
                      onStatusChanged: (newStatus) => _updateStatus(context, docId, newStatus),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk kartu indikator statistik di header
  Widget _buildStatCard(
    String title, 
    String value, 
    IconData icon, 
    Color color,
    Color bg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.softShadow,
        border: Border.all(color: Colors.black.withValues(alpha: 0.04), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk status kosong (empty state)
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.speaker_notes_off_rounded,
            size: 64,
            color: AppColors.textSecondary.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          Text(
            "Tidak ada laporan ${_selectedFilter == 'Semua' ? '' : 'dengan status $_selectedFilter'}",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu Laporan Custom Admin (Tata Letak Premium)
class AdminPengaduanCard extends StatelessWidget {
  final String sender;
  final String location;
  final String description;
  final String status;
  final String dateStr;
  final Function(String) onStatusChanged;

  const AdminPengaduanCard({
    super.key,
    required this.sender,
    required this.location,
    required this.description,
    required this.status,
    required this.dateStr,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSelesai = status == "Selesai";
    final bool isDiproses = status == "Diproses";
    final Color badgeBg = isSelesai 
        ? AppColors.statusDoneBg 
        : (isDiproses ? AppColors.statusProcessingBg : AppColors.statusWaitingBg);
    final Color badgeText = isSelesai 
        ? AppColors.statusDoneText 
        : (isDiproses ? AppColors.statusProcessingText : AppColors.statusWaitingText);
    final IconData statusIcon = isSelesai 
        ? Icons.check_circle_rounded 
        : (isDiproses ? Icons.sync_rounded : Icons.hourglass_empty_rounded);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softShadow,
        border: Border.all(color: Colors.black.withValues(alpha: 0.04), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Indikator warna status di sebelah kiri kartu
              Container(
                width: 6,
                color: isSelesai 
                    ? AppColors.primaryLight 
                    : (isDiproses ? Colors.blue.shade600 : Colors.amber.shade600),
              ),
              const SizedBox(width: 14),
              
              // Konten Utama
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tanggal dan Badge Status
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, color: badgeText, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  status,
                                  style: TextStyle(
                                    color: badgeText,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            dateStr,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      
                      // Informasi Pengirim & Lokasi
                      Text(
                        "Dari: $sender",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        location,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      
                      // Deskripsi Laporan
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Bagian Aksi di sebelah kanan (Popup Menu Button elegan untuk ubah status)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: Colors.black.withValues(alpha: 0.04),
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Ubah",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.pending_actions_rounded,
                        color: AppColors.primary,
                        size: 26,
                      ),
                      tooltip: "Perbarui Status Laporan",
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      onSelected: onStatusChanged,
                      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(
                          value: 'Menunggu',
                          child: Row(
                            children: [
                              Icon(Icons.hourglass_empty_rounded, color: Colors.amber, size: 20),
                              SizedBox(width: 8),
                              Text('Menunggu'),
                            ],
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'Diproses',
                          child: Row(
                            children: [
                              Icon(Icons.sync_rounded, color: Colors.blue, size: 20),
                              SizedBox(width: 8),
                              Text('Diproses'),
                            ],
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'Selesai',
                          child: Row(
                            children: [
                              Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                              SizedBox(width: 8),
                              Text('Selesai'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}