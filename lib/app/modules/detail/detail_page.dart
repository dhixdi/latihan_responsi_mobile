import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/content_controller.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late ContentController ctrl;
  late String type;
  late int id;

  @override
  void initState() {
    super.initState();
    ctrl = Get.find<ContentController>();
    final args = Get.arguments as Map<String, dynamic>;
    type = args['type'];
    id = args['id'];
    ctrl.fetchDetail(type, id);
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', 'Tidak bisa membuka URL',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F3A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          ctrl.getLabel(type) + ' Detail',
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: Obx(() {
        final article = ctrl.selectedArticle.value;
        if (article == null) return const SizedBox();
        return FloatingActionButton.extended(
          onPressed: () => _launchUrl(article.url),
          backgroundColor: const Color(0xFF6C63FF),
          icon: const Icon(Icons.open_in_browser, color: Colors.white),
          label: const Text('Buka Website',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        );
      }),
      body: Obx(() {
        if (ctrl.isDetailLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
          );
        }
        if (ctrl.errorMessage.value.isNotEmpty) {
          return Center(
            child: Text(ctrl.errorMessage.value,
                style: const TextStyle(color: Colors.white54)),
          );
        }
        final article = ctrl.selectedArticle.value;
        if (article == null) return const SizedBox();

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Image
              if (article.imageUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: article.imageUrl,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    height: 240,
                    color: const Color(0xFF1A1F3A),
                    child: const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF6C63FF)),
                    ),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    height: 240,
                    color: const Color(0xFF1A1F3A),
                    child: const Center(
                      child: Icon(Icons.image_outlined,
                          color: Colors.white24, size: 64),
                    ),
                  ),
                ),

              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      article.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // News Site
                    if (article.newsSite.isNotEmpty)
                      Row(
                        children: [
                          const Icon(Icons.source,
                              color: Color(0xFF6C63FF), size: 16),
                          const SizedBox(width: 6),
                          Text(
                            article.newsSite,
                            style: const TextStyle(
                              color: Color(0xFF6C63FF),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 6),

                    // Date
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            color: Colors.white38, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          article.formattedDate,
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Divider
                    const Divider(color: Color(0xFF252A4A), thickness: 1),
                    const SizedBox(height: 20),

                    // Summary
                    const Text(
                      'Ringkasan',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      article.summary.isNotEmpty
                          ? article.summary
                          : 'Tidak ada ringkasan tersedia.',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.6,
                      ),
                    ),
                    // Extra bottom padding for FAB
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}