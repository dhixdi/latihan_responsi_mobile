import 'package:get/get.dart';
import '../data/models/article_model.dart';
import '../data/providers/api_provider.dart';

class ContentController extends GetxController {
  final RxList<ArticleModel> articles = <ArticleModel>[].obs;
  final Rx<ArticleModel?> selectedArticle = Rx<ArticleModel?>(null);
  final RxBool isListLoading = false.obs;
  final RxBool isDetailLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString currentType = ''.obs;

  // Map endpoint ke label tampilan
  String getLabel(String type) {
    switch (type) {
      case 'articles':
        return 'Berita Terkini';
      case 'blogs':
        return 'Blog';
      case 'reports':
        return 'Laporan';
      default:
        return type;
    }
  }

  Future<void> fetchList(String type) async {
    currentType.value = type;
    isListLoading.value = true;
    errorMessage.value = '';
    articles.clear();
    try {
      final result = await ApiProvider.fetchList(type);
      articles.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Gagal memuat data.\nPeriksa koneksi internet Anda.';
    } finally {
      isListLoading.value = false;
    }
  }

  Future<void> fetchDetail(String type, int id) async {
    isDetailLoading.value = true;
    errorMessage.value = '';
    selectedArticle.value = null;
    try {
      final result = await ApiProvider.fetchDetail(type, id);
      selectedArticle.value = result;
    } catch (e) {
      errorMessage.value = 'Gagal memuat detail.';
    } finally {
      isDetailLoading.value = false;
    }
  }
}