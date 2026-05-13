import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/content_controller.dart';
import '../../routes/app_routes.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authCtrl = Get.find<AuthController>();
    final contentCtrl = Get.find<ContentController>();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F3A),
        elevation: 0,
        title: Obx(() => Text(
              'Hai, ${authCtrl.loggedUsername.value}!',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            )),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white70),
            onPressed: () => _showLogoutDialog(authCtrl),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Jelajahi konten\nluar angkasa 🚀',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pilih kategori yang ingin kamu baca',
              style: TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 32),

            // Menu Cards
            _buildMenuCard(
              title: 'News',
              subtitle:
                  'Dapatkan gambaran berita SpaceFlight terkini dari berbagai sumber.',
              icon: Icons.newspaper,
              color: const Color(0xFF4CAF50),
              onTap: () {
                contentCtrl.fetchList('articles');
                Get.toNamed(AppRoutes.LIST,
                    arguments: {'type': 'articles', 'label': 'Berita Terkini'});
              },
            ),
            const SizedBox(height: 16),

            _buildMenuCard(
              title: 'Blog',
              subtitle:
                  'Blog sering memberikan gambaran lebih rinci tentang peluncuran dan misi.',
              icon: Icons.article,
              color: const Color(0xFF2196F3),
              onTap: () {
                contentCtrl.fetchList('blogs');
                Get.toNamed(AppRoutes.LIST,
                    arguments: {'type': 'blogs', 'label': 'Blog'});
              },
            ),
            const SizedBox(height: 16),

            _buildMenuCard(
              title: 'Report',
              subtitle:
                  'Stasiun luar angkasa dan misi lainnya menerbitkan data mereka.',
              icon: Icons.bar_chart,
              color: const Color(0xFFFF9800),
              onTap: () {
                contentCtrl.fetchList('reports');
                Get.toNamed(AppRoutes.LIST,
                    arguments: {'type': 'reports', 'label': 'Laporan'});
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F3A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios,
                color: Colors.white38, size: 16),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(AuthController ctrl) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1A1F3A),
        title: const Text('Logout', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Apakah kamu yakin ingin keluar?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child:
                const Text('Batal', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: ctrl.logout,
            child: const Text('Logout',
                style: TextStyle(
                    color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}