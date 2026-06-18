import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'theme_helper.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  String _selectedFilter = 'Semua'; // 'Semua', 'Menunggu', 'Diproses', 'Selesai'

  /// FUNGSI HAPUS DATA
  void _hapusPengaduan(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
            SizedBox(width: 8),
            Text("Hapus Laporan?", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text("Apakah Anda yakin ingin menghapus laporan pengaduan ini secara permanen?"),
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
              await FirebaseFirestore.instance.collection('pengaduan').doc(docId).delete();
              
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Laporan berhasil dihapus"),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// FUNGSI MUNCULKAN DIALOG EDIT DATA
  void _editPengaduan(BuildContext context, String docId, String dusunLama, String kelurahanLama, String isiLama) {
    final dusunCtrl = TextEditingController(text: dusunLama);
    final kelurahanCtrl = TextEditingController(text: kelurahanLama);
    final isiCtrl = TextEditingController(text: isiLama);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.edit_note_rounded, color: AppColors.primaryLight, size: 28),
            SizedBox(width: 8),
            Text("Edit Laporan", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dusunCtrl,
                decoration: InputDecoration(
                  labelText: "Dusun",
                  labelStyle: const TextStyle(color: AppColors.textSecondary),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.primaryLight, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: kelurahanCtrl,
                decoration: InputDecoration(
                  labelText: "Kelurahan",
                  labelStyle: const TextStyle(color: AppColors.textSecondary),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.primaryLight, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: isiCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: "Isi Laporan",
                  alignLabelWithHint: true,
                  labelStyle: const TextStyle(color: AppColors.textSecondary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primaryLight, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              if (dusunCtrl.text.trim().isEmpty ||
                  kelurahanCtrl.text.trim().isEmpty ||
                  isiCtrl.text.trim().isEmpty) {
                return;
              }

              await FirebaseFirestore.instance.collection('pengaduan').doc(docId).update({
                'dusun': dusunCtrl.text.trim(),
                'kelurahan': kelurahanCtrl.text.trim(),
                'isi_laporan': isiCtrl.text.trim(),
              });
              
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Laporan berhasil diperbarui"),
                  backgroundColor: AppColors.primaryLight,
                ),
              );
            },
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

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
                padding: const EdgeInsets.only(left: 10, right: 24, top: 10, bottom: 24),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Riwayat Pengaduan",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Daftar pengaduan warga yang dikirim",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Filters Section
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

          // List Area
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('pengaduan')
                  .where('user_email', isEqualTo: user?.email)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primaryLight));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                // Apply dynamic client-side filtering to avoid composite indexes
                final allDocs = snapshot.data!.docs;
                final dataPengaduan = allDocs.where((doc) {
                  if (_selectedFilter == 'Semua') return true;
                  final data = doc.data() as Map<String, dynamic>;
                  return data['status'] == _selectedFilter;
                }).toList();

                if (dataPengaduan.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: dataPengaduan.length,
                  itemBuilder: (context, index) {
                    final docId = dataPengaduan[index].id;
                    final data = dataPengaduan[index].data() as Map<String, dynamic>;
                    
                    final dusun = data['dusun'] ?? '';
                    final kelurahan = data['kelurahan'] ?? '';
                    final isiLaporan = data['isi_laporan'] ?? 'Tidak ada deskripsi';
                    final status = data['status'] ?? 'Menunggu';
                    final createdAt = data['created_at'];

                    return PengaduanCard(
                      title: "Dsn. $dusun, Kel. $kelurahan",
                      description: isiLaporan,
                      status: status,
                      dateStr: AppStyles.formatDate(createdAt),
                      onEdit: () => _editPengaduan(context, docId, dusun, kelurahan, isiLaporan),
                      onDelete: () => _hapusPengaduan(context, docId),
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

/// CARD ITEM (Redesigned with Premium details)
class PengaduanCard extends StatelessWidget {
  final String title;
  final String description;
  final String status;
  final String dateStr;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PengaduanCard({
    super.key,
    required this.title,
    required this.description,
    required this.status,
    required this.dateStr,
    required this.onEdit,
    required this.onDelete,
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
              // Accent status bar left indicator
              Container(
                width: 6,
                color: isSelesai 
                    ? AppColors.primaryLight 
                    : (isDiproses ? Colors.blue.shade600 : Colors.amber.shade600),
              ),
              const SizedBox(width: 14),
              
              // Main content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Date and status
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
                      
                      // Title
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      
                      // Description
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              
              // Actions on the right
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
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent, size: 20),
                      onPressed: onEdit,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(8),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                      onPressed: onDelete,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(8),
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