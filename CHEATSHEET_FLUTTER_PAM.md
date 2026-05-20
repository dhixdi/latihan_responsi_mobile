# 🚀 CHEATSHEET RESPONSI PAM — Flutter App
> Baca ini dulu sebelum mulai ngoding. Waktu 2 jam = harus tau urutan kerja.

---

## 🧠 CARA BACA SOAL RESPONSI FLUTTER (MINDSET)

Setiap soal Flutter biasanya minta ini (dalam urutan):
1. **Tampilan** → berapa halaman? ada apa di tiap halaman?
2. **Data** → dari mana datanya? API? lokal? input user?
3. **Navigasi** → halaman A ke B bawa data apa?
4. **Penyimpanan** → simpan ke mana? SQLite? SharedPreferences?
5. **Package tambahan** → perlu apa? HTTP? URL launcher?

---

## ⏱️ URUTAN NGERJAIN (2 JAM)

```
[0:00] Baca soal, catat: berapa halaman, API-nya apa, package apa yang perlu
[0:10] flutter create nama_app → setup pubspec.yaml → flutter pub get
[0:20] Buat struktur folder dulu (kosong boleh)
[0:25] Buat model dulu (sesuai response API)
[0:35] Buat database/helper (SQLite kalau ada login)
[0:45] Buat controller (logika bisnis)
[0:55] Buat UI halaman per halaman (login → home → list → detail)
[1:30] Sambungkan navigasi antar halaman
[1:40] Test di emulator, fix bug
[1:55] Push ke GitHub
```

---

## 📋 CEK SOAL — TANYA INI KE DIRI SENDIRI

- [ ] Ada halaman apa saja? → buat 1 file per halaman
- [ ] Ada login/register? → butuh SQLite + SharedPreferences
- [ ] Ada data dari API? → butuh package `http`, buat model dari JSON-nya
- [ ] Ada navigasi + kirim data antar halaman? → pakai `Get.toNamed(route, arguments: {...})`
- [ ] Ada simpan session? → SharedPreferences
- [ ] Ada buka URL? → package `url_launcher`
- [ ] Ada gambar dari internet? → package `cached_network_image`

---

## 📁 STRUKTUR FOLDER (TEMPLATE UMUM)

```
lib/
├── main.dart                        ← entry point, setup GetX + routes
├── app/
│   ├── bindings/
│   │   └── initial_binding.dart     ← daftarkan semua controller di sini
│   ├── controllers/
│   │   ├── auth_controller.dart     ← logika login/register/logout
│   │   └── content_controller.dart  ← logika fetch API
│   ├── data/
│   │   ├── database/
│   │   │   └── db_helper.dart       ← semua operasi SQLite
│   │   ├── models/
│   │   │   ├── user_model.dart      ← struktur data user
│   │   │   └── article_model.dart   ← struktur data dari API
│   │   └── providers/
│   │       └── api_provider.dart    ← semua pemanggilan HTTP
│   ├── modules/                     ← semua halaman UI
│   │   ├── auth/
│   │   │   ├── login_page.dart
│   │   │   └── register_page.dart
│   │   ├── home/
│   │   │   └── home_page.dart
│   │   ├── list/
│   │   │   └── list_page.dart
│   │   └── detail/
│   │       └── detail_page.dart
│   └── routes/
│       ├── app_routes.dart          ← nama-nama route (string konstanta)
│       └── app_pages.dart           ← pasangkan route dengan halaman
```

> **Pola pikir folder:** data (model+db+api) → controller → UI. Urutan bikin kode juga sama.

---

## STEP 1 — pubspec.yaml

```yaml
name: space_news_app
description: "Space News App - Latihan Responsi PAM"
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  get: ^4.6.6                        # State management + navigasi
  sqflite: ^2.3.3                    # Database lokal SQLite (untuk simpan user)
  shared_preferences: ^2.2.3         # Simpan data sederhana (session login)
  http: ^1.2.1                       # HTTP request ke API
  url_launcher: ^6.2.6               # Buka URL di browser
  cached_network_image: ^3.3.1       # Tampilkan gambar dari internet + cache
  path: ^1.9.0                       # Helper path untuk SQLite
  intl: ^0.19.0                      # Format tanggal
  shimmer: ^3.0.0                    # Efek loading skeleton

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
```

```bash
flutter pub get   # jalankan ini setelah edit pubspec.yaml
```

---

## STEP 2 — AndroidManifest.xml

> File ini ada di: `android/app/src/main/AndroidManifest.xml`
> Perlu diedit untuk izin internet + bisa buka URL di browser

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <!-- Izin akses internet (wajib kalau fetch API) -->
    <uses-permission android:name="android.permission.INTERNET"/>

    <!-- 
      Ini untuk url_launcher bisa buka browser.
      HARUS di luar <application>, langsung di dalam <manifest>
    -->
    <queries>
        <intent>
            <action android:name="android.intent.action.VIEW" />
            <data android:scheme="https" />
        </intent>
    </queries>

    <application
        android:label="space_news_app"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <meta-data
                android:name="io.flutter.embedding.android.NormalTheme"
                android:resource="@style/NormalTheme"/>
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>

        <meta-data
            android:name="flutterEmbedding"
            android:value="2"/>

    </application>

</manifest>
```

---

## STEP 3 — Model

### `lib/app/data/models/user_model.dart`
> Model = blueprint/cetakan data. UserModel merepresentasikan 1 baris di tabel `users` SQLite.

```dart
class UserModel {
  int? id;           // id auto dari SQLite, boleh null saat insert pertama
  String username;
  String password;

  UserModel({
    this.id,
    required this.username,
    required this.password,
  });

  // toMap() → dipakai saat INSERT ke SQLite
  // SQLite tidak bisa terima objek Dart, harus dikonversi ke Map<String, dynamic>
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
    };
  }

  // fromMap() → dipakai saat READ dari SQLite
  // SQLite mengembalikan List<Map>, kita konversi balik ke objek UserModel
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      password: map['password'],
    );
  }
}
```

---

### `lib/app/data/models/article_model.dart`
> Model ini merepresentasikan 1 artikel dari API. Field-field di sini harus sesuai dengan key JSON yang dikembalikan API.
>
> Cek dulu response API-nya: `https://api.spaceflightnewsapi.net/v4/articles/`
> Lihat key apa saja yang ada di dalam `results[0]`

```dart
class ArticleModel {
  final int id;           // dipakai untuk fetch detail: /v4/articles/{id}/
  final String title;
  final String url;       // URL artikel asli → dibuka pakai url_launcher di FAB
  final String imageUrl;  // key di JSON: "image_url"
  final String newsSite;  // key di JSON: "news_site"
  final String summary;
  final String publishedAt; // key di JSON: "published_at", format ISO 8601

  ArticleModel({
    required this.id,
    required this.title,
    required this.url,
    required this.imageUrl,
    required this.newsSite,
    required this.summary,
    required this.publishedAt,
  });

  // fromJson() → dipakai saat parsing response HTTP
  // json['key'] harus sama persis dengan key di response API
  // ?? '' artinya kalau null, pakai string kosong (hindari crash)
  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      url: json['url'] ?? '',
      imageUrl: json['image_url'] ?? '',   // ← perhatikan: underscore, bukan camelCase
      newsSite: json['news_site'] ?? '',
      summary: json['summary'] ?? '',
      publishedAt: json['published_at'] ?? '',
    );
  }

  // getter untuk format tanggal yang lebih readable
  // "2024-11-18T10:00:00Z" → "November 18, 2024"
  String get formattedDate {
    try {
      final dt = DateTime.parse(publishedAt);
      final months = [
        '', 'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];
      return '${months[dt.month]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return publishedAt; // kalau gagal parse, kembalikan string aslinya
    }
  }
}
```

---

## STEP 4 — Database Helper

### `lib/app/data/database/db_helper.dart`
> Semua operasi SQLite dikumpulkan di sini.
> Pattern: buat class dengan static methods supaya bisa dipanggil dari mana saja tanpa perlu instance.

```dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';   // untuk join path database
import '../models/user_model.dart';

class DBHelper {
  // _db private, singleton pattern
  // Singleton = hanya 1 instance database yang dibuat selama app berjalan
  static Database? _db;

  // getter: kalau _db sudah ada, langsung pakai. Kalau belum, init dulu.
  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    // getDatabasesPath() → ambil path folder database di device
    // join() → gabungkan path folder + nama file database
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'space_app.db'); // nama file bebas

    return await openDatabase(
      path,
      version: 1,           // versi database, naikkan kalau ada perubahan schema
      onCreate: _createDB,  // dipanggil hanya saat database pertama kali dibuat
    );
  }

  // Buat tabel saat database pertama kali dibuat
  static Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
    ''');
    // TEXT UNIQUE = tidak boleh ada username yang sama
    // AUTOINCREMENT = id otomatis bertambah
  }

  // INSERT user baru (dipanggil saat register)
  // Return true kalau berhasil, false kalau username sudah ada
  static Future<bool> insertUser(UserModel user) async {
    try {
      final db = await database;
      await db.insert(
        'users',
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort, // gagal kalau username duplikat
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  // Cek apakah username sudah terdaftar (dipanggil sebelum insert saat register)
  static Future<bool> usernameExists(String username) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ?',    // tanda ? = placeholder, aman dari SQL injection
      whereArgs: [username],    // nilai yang menggantikan tanda ?
    );
    return result.isNotEmpty;
  }

  // Cek username + password cocok (dipanggil saat login)
  // Return UserModel kalau cocok, null kalau tidak
  static Future<UserModel?> getUser(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (result.isNotEmpty) {
      return UserModel.fromMap(result.first); // ambil baris pertama
    }
    return null;
  }
}
```

---

## STEP 5 — API Provider

### `lib/app/data/providers/api_provider.dart`
> Semua pemanggilan HTTP ke API dikumpulkan di sini.
> Dipisah dari controller supaya kalau URL API berubah, cukup edit di sini.

```dart
import 'dart:convert';          // untuk jsonDecode
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class ApiProvider {
  // Base URL API — kalau API berubah, cukup edit di sini
  static const String _baseUrl = 'https://api.spaceflightnewsapi.net/v4';

  // Fetch list artikel
  // type = 'articles' | 'blogs' | 'reports'
  // Contoh URL hasil: https://api.spaceflightnewsapi.net/v4/articles/?limit=20
  static Future<List<ArticleModel>> fetchList(String type, {int limit = 20}) async {
    final uri = Uri.parse('$_baseUrl/$type/?limit=$limit');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // Response API berbentuk: { "count": ..., "results": [...] }
      // Kita ambil bagian "results" saja
      final results = data['results'] as List<dynamic>;
      // Map setiap item JSON ke ArticleModel menggunakan fromJson()
      return results.map((e) => ArticleModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat data: ${response.statusCode}');
  }

  // Fetch detail 1 artikel berdasarkan id
  // Contoh URL hasil: https://api.spaceflightnewsapi.net/v4/articles/27413/
  static Future<ArticleModel> fetchDetail(String type, int id) async {
    final uri = Uri.parse('$_baseUrl/$type/$id/');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      // Response detail langsung berupa object JSON (bukan array)
      return ArticleModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Gagal memuat detail: ${response.statusCode}');
  }
}
```

---

## STEP 6 — Routes

### `lib/app/routes/app_routes.dart`
> Kumpulan konstanta nama route. Tujuannya: hindari typo saat navigasi.
> Daripada nulis string '/home' di mana-mana, pakai AppRoutes.HOME.

```dart
abstract class AppRoutes {
  static const LOGIN    = '/login';
  static const REGISTER = '/register';
  static const HOME     = '/home';
  static const LIST     = '/list';
  static const DETAIL   = '/detail';
}
```

### `lib/app/routes/app_pages.dart`
> Pasangkan setiap route string dengan widget halaman yang sesuai.
> GetX akan cari di sini saat Get.toNamed('/home') dipanggil.

```dart
import 'package:get/get.dart';
import '../modules/auth/login_page.dart';
import '../modules/auth/register_page.dart';
import '../modules/home/home_page.dart';
import '../modules/list/list_page.dart';
import '../modules/detail/detail_page.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.LOGIN,    page: () => const LoginPage()),
    GetPage(name: AppRoutes.REGISTER, page: () => const RegisterPage()),
    GetPage(name: AppRoutes.HOME,     page: () => const HomePage()),
    GetPage(name: AppRoutes.LIST,     page: () => const ListPage()),
    GetPage(name: AppRoutes.DETAIL,   page: () => const DetailPage()),
  ];
}
```

---

## STEP 7 — Bindings

### `lib/app/bindings/initial_binding.dart`
> Binding = tempat mendaftarkan controller ke GetX dependency injection.
> lazyPut = controller baru dibuat saat pertama kali dibutuhkan (hemat memori).
> fenix: true = controller dibuat ulang kalau sudah di-dispose.

```dart
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/content_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<ContentController>(() => ContentController(), fenix: true);
  }
}
```

---

## STEP 8 — Controllers

### `lib/app/controllers/auth_controller.dart`
> Controller berisi semua LOGIKA (bukan UI).
> UI hanya memanggil method dari controller, controller yang kerja.

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/database/db_helper.dart';
import '../data/models/user_model.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  // TextEditingController = untuk ambil nilai dari TextField
  final loginUsernameCtrl = TextEditingController();
  final loginPasswordCtrl = TextEditingController();
  final regUsernameCtrl = TextEditingController();
  final regPasswordCtrl = TextEditingController();
  final regConfirmPasswordCtrl = TextEditingController();

  // .obs = observable, artinya UI otomatis rebuild saat nilai berubah
  // RxBool = boolean yang bisa di-observe
  final RxBool isLoginLoading = false.obs;
  final RxBool isRegisterLoading = false.obs;
  final RxBool isLoginObscure = true.obs;      // toggle show/hide password
  final RxBool isRegObscure = true.obs;
  final RxBool isRegConfirmObscure = true.obs;

  // Username yang sedang login — ditampilkan di AppBar HomePage
  final RxString loggedUsername = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUsername(); // cek apakah ada session yang tersimpan
  }

  // Ambil username dari SharedPreferences (session)
  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    loggedUsername.value = prefs.getString('username') ?? '';
  }

  Future<void> login() async {
    final username = loginUsernameCtrl.text.trim(); // .trim() = hapus spasi di awal/akhir
    final password = loginPasswordCtrl.text.trim();

    // Validasi: field tidak boleh kosong
    if (username.isEmpty || password.isEmpty) {
      Get.snackbar('Perhatian', 'Username dan password tidak boleh kosong',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white);
      return;
    }

    isLoginLoading.value = true; // tampilkan loading indicator
    try {
      // Cek ke SQLite apakah username+password cocok
      final user = await DBHelper.getUser(username, password);
      if (user != null) {
        // Simpan username ke SharedPreferences sebagai tanda sudah login
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('username', user.username);
        await prefs.setBool('isLoggedIn', true);

        loggedUsername.value = user.username;
        loginUsernameCtrl.clear();
        loginPasswordCtrl.clear();

        // offAllNamed = pindah halaman + hapus semua history (tidak bisa back ke login)
        Get.offAllNamed(AppRoutes.HOME);
      } else {
        Get.snackbar('Login Gagal', 'Username atau password salah',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoginLoading.value = false; // sembunyikan loading, apapun hasilnya
    }
  }

  Future<void> register() async {
    final username = regUsernameCtrl.text.trim();
    final password = regPasswordCtrl.text.trim();
    final confirm = regConfirmPasswordCtrl.text.trim();

    if (username.isEmpty || password.isEmpty || confirm.isEmpty) {
      Get.snackbar('Perhatian', 'Semua field harus diisi',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white);
      return;
    }

    if (password != confirm) {
      Get.snackbar('Perhatian', 'Password dan konfirmasi tidak cocok',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white);
      return;
    }

    if (password.length < 6) {
      Get.snackbar('Perhatian', 'Password minimal 6 karakter',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white);
      return;
    }

    isRegisterLoading.value = true;
    try {
      // Cek dulu apakah username sudah dipakai
      final exists = await DBHelper.usernameExists(username);
      if (exists) {
        Get.snackbar('Register Gagal', 'Username sudah digunakan',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
        return;
      }

      final success = await DBHelper.insertUser(
        UserModel(username: username, password: password),
      );

      if (success) {
        Get.snackbar('Berhasil', 'Akun berhasil dibuat, silakan login',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);
        regUsernameCtrl.clear();
        regPasswordCtrl.clear();
        regConfirmPasswordCtrl.clear();
        Get.offNamed(AppRoutes.LOGIN); // kembali ke login
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isRegisterLoading.value = false;
    }
  }

  Future<void> logout() async {
    // Hapus semua data SharedPreferences (session)
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    loggedUsername.value = '';
    Get.offAllNamed(AppRoutes.LOGIN);
  }

  @override
  void onClose() {
    // Wajib dispose TextEditingController saat controller dihapus
    // Kalau tidak di-dispose → memory leak
    loginUsernameCtrl.dispose();
    loginPasswordCtrl.dispose();
    regUsernameCtrl.dispose();
    regPasswordCtrl.dispose();
    regConfirmPasswordCtrl.dispose();
    super.onClose();
  }
}
```

---

### `lib/app/controllers/content_controller.dart`
> Mengelola state untuk list artikel dan detail artikel.
> Dipakai oleh ListPage dan DetailPage.

```dart
import 'package:get/get.dart';
import '../data/models/article_model.dart';
import '../data/providers/api_provider.dart';

class ContentController extends GetxController {
  // RxList = List yang bisa di-observe → ListView otomatis update saat data berubah
  final RxList<ArticleModel> articles = <ArticleModel>[].obs;

  // Rx<T> = wrapper untuk tipe apapun supaya bisa di-observe
  // ArticleModel? = nullable, karena belum tentu ada artikel yang dipilih
  final Rx<ArticleModel?> selectedArticle = Rx<ArticleModel?>(null);

  final RxBool isListLoading = false.obs;
  final RxBool isDetailLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString currentType = ''.obs; // untuk retry button

  // Konversi type (endpoint) ke label tampilan
  String getLabel(String type) {
    switch (type) {
      case 'articles': return 'Berita Terkini';
      case 'blogs':    return 'Blog';
      case 'reports':  return 'Laporan';
      default:         return type;
    }
  }

  // Dipanggil saat menu di HomePage diklik
  // type = 'articles' | 'blogs' | 'reports'
  Future<void> fetchList(String type) async {
    currentType.value = type;
    isListLoading.value = true;
    errorMessage.value = '';
    articles.clear(); // kosongkan dulu sebelum fetch baru

    try {
      final result = await ApiProvider.fetchList(type);
      articles.assignAll(result); // assignAll = replace semua isi list
    } catch (e) {
      errorMessage.value = 'Gagal memuat data.\nPeriksa koneksi internet Anda.';
    } finally {
      isListLoading.value = false;
    }
  }

  // Dipanggil saat item di ListPage diklik
  // type = sama seperti fetchList, id = id artikel yang dipilih
  Future<void> fetchDetail(String type, int id) async {
    isDetailLoading.value = true;
    errorMessage.value = '';
    selectedArticle.value = null; // reset dulu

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
```

---

## STEP 9 — UI Pages

### `lib/app/modules/auth/login_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get.find<T>() = ambil instance controller yang sudah didaftarkan di binding
    final ctrl = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              const Center(child: Icon(Icons.rocket_launch, size: 64, color: Color(0xFF6C63FF))),
              const SizedBox(height: 24),
              const Center(
                child: Text('Space News',
                    style: TextStyle(color: Colors.white, fontSize: 32,
                        fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              ),
              const Center(
                child: Text('Masuk ke akun Anda',
                    style: TextStyle(color: Colors.white54, fontSize: 14)),
              ),
              const SizedBox(height: 48),

              _buildLabel('Username'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: ctrl.loginUsernameCtrl,
                hint: 'Masukkan username',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 20),

              _buildLabel('Password'),
              const SizedBox(height: 8),
              // Obx() = widget yang rebuild otomatis saat nilai .obs berubah
              Obx(() => _buildTextField(
                    controller: ctrl.loginPasswordCtrl,
                    hint: 'Masukkan password',
                    icon: Icons.lock_outline,
                    isObscure: ctrl.isLoginObscure.value,
                    suffixIcon: IconButton(
                      icon: Icon(
                        ctrl.isLoginObscure.value ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white54,
                      ),
                      onPressed: () => ctrl.isLoginObscure.toggle(), // toggle true/false
                    ),
                  )),
              const SizedBox(height: 32),

              // Obx untuk loading state — saat isLoading true, tampilkan spinner
              Obx(() => SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: ctrl.isLoginLoading.value ? null : ctrl.login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: ctrl.isLoginLoading.value
                          ? const SizedBox(width: 24, height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  )),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Belum punya akun? ', style: TextStyle(color: Colors.white54)),
                  GestureDetector(
                    onTap: () => Get.toNamed(AppRoutes.REGISTER), // navigasi ke register
                    child: const Text('Daftar',
                        style: TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text,
      style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500));

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isObscure = false,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: Colors.white54),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFF1A1F3A),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
```

---

### `lib/app/modules/auth/register_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(), // kembali ke halaman sebelumnya
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const Text('Buat Akun',
                  style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Daftarkan diri Anda untuk memulai',
                  style: TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(height: 36),

              _buildLabel('Username'),
              const SizedBox(height: 8),
              _buildTextField(controller: ctrl.regUsernameCtrl,
                  hint: 'Masukkan username', icon: Icons.person_outline),
              const SizedBox(height: 20),

              _buildLabel('Password'),
              const SizedBox(height: 8),
              Obx(() => _buildTextField(
                    controller: ctrl.regPasswordCtrl,
                    hint: 'Masukkan password',
                    icon: Icons.lock_outline,
                    isObscure: ctrl.isRegObscure.value,
                    suffixIcon: IconButton(
                      icon: Icon(ctrl.isRegObscure.value ? Icons.visibility_off : Icons.visibility,
                          color: Colors.white54),
                      onPressed: () => ctrl.isRegObscure.toggle(),
                    ),
                  )),
              const SizedBox(height: 20),

              _buildLabel('Konfirmasi Password'),
              const SizedBox(height: 8),
              Obx(() => _buildTextField(
                    controller: ctrl.regConfirmPasswordCtrl,
                    hint: 'Ulangi password',
                    icon: Icons.lock_outline,
                    isObscure: ctrl.isRegConfirmObscure.value,
                    suffixIcon: IconButton(
                      icon: Icon(ctrl.isRegConfirmObscure.value ? Icons.visibility_off : Icons.visibility,
                          color: Colors.white54),
                      onPressed: () => ctrl.isRegConfirmObscure.toggle(),
                    ),
                  )),
              const SizedBox(height: 36),

              Obx(() => SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: ctrl.isRegisterLoading.value ? null : ctrl.register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: ctrl.isRegisterLoading.value
                          ? const SizedBox(width: 24, height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Daftar',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  )),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text,
      style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500));

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isObscure = false,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: Colors.white54),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFF1A1F3A),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
```

---

### `lib/app/modules/home/home_page.dart`

```dart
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
              // Ambil username dari authCtrl.loggedUsername yang tersimpan di SharedPreferences
              'Hai, ${authCtrl.loggedUsername.value}!',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
            const Text('Jelajahi konten\nluar angkasa 🚀',
                style: TextStyle(color: Colors.white, fontSize: 24,
                    fontWeight: FontWeight.bold, height: 1.3)),
            const SizedBox(height: 8),
            const Text('Pilih kategori yang ingin kamu baca',
                style: TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 32),

            // Setiap menu card:
            // 1. Panggil fetchList() di controller untuk mulai fetch API
            // 2. Navigasi ke ListPage, kirim type dan label lewat arguments
            _buildMenuCard(
              title: 'News', icon: Icons.newspaper, color: const Color(0xFF4CAF50),
              subtitle: 'Dapatkan gambaran berita SpaceFlight terkini dari berbagai sumber.',
              onTap: () {
                contentCtrl.fetchList('articles'); // mulai fetch sebelum pindah halaman
                // arguments = cara kirim data ke halaman berikutnya di GetX
                Get.toNamed(AppRoutes.LIST, arguments: {'type': 'articles', 'label': 'Berita Terkini'});
              },
            ),
            const SizedBox(height: 16),

            _buildMenuCard(
              title: 'Blog', icon: Icons.article, color: const Color(0xFF2196F3),
              subtitle: 'Blog sering memberikan gambaran lebih rinci tentang peluncuran dan misi.',
              onTap: () {
                contentCtrl.fetchList('blogs');
                Get.toNamed(AppRoutes.LIST, arguments: {'type': 'blogs', 'label': 'Blog'});
              },
            ),
            const SizedBox(height: 16),

            _buildMenuCard(
              title: 'Report', icon: Icons.bar_chart, color: const Color(0xFFFF9800),
              subtitle: 'Stasiun luar angkasa dan misi lainnya menerbitkan data mereka.',
              onTap: () {
                contentCtrl.fetchList('reports');
                Get.toNamed(AppRoutes.LIST, arguments: {'type': 'reports', 'label': 'Laporan'});
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String title, required String subtitle,
    required IconData icon, required Color color, required VoidCallback onTap,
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
              width: 56, height: 56,
              decoration: BoxDecoration(color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(AuthController ctrl) {
    Get.dialog(AlertDialog(
      backgroundColor: const Color(0xFF1A1F3A),
      title: const Text('Logout', style: TextStyle(color: Colors.white)),
      content: const Text('Apakah kamu yakin ingin keluar?',
          style: TextStyle(color: Colors.white70)),
      actions: [
        TextButton(onPressed: () => Get.back(),
            child: const Text('Batal', style: TextStyle(color: Colors.white54))),
        TextButton(onPressed: ctrl.logout,
            child: const Text('Logout',
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))),
      ],
    ));
  }
}
```

---

### `lib/app/modules/list/list_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../controllers/content_controller.dart';
import '../../data/models/article_model.dart';
import '../../routes/app_routes.dart';

class ListPage extends StatelessWidget {
  const ListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ContentController>();

    // Ambil data yang dikirim dari HomePage via Get.toNamed(..., arguments: {...})
    final args = Get.arguments as Map<String, dynamic>;
    final String type  = args['type'];   // 'articles' | 'blogs' | 'reports'
    final String label = args['label'];  // untuk judul AppBar

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F3A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      // Obx = rebuild seluruh body saat salah satu nilai .obs berubah
      body: Obx(() {
        if (ctrl.isListLoading.value) return _buildShimmerList();
        if (ctrl.errorMessage.value.isNotEmpty) return _buildError(ctrl, type);
        if (ctrl.articles.isEmpty) {
          return const Center(child: Text('Tidak ada data', style: TextStyle(color: Colors.white54)));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: ctrl.articles.length,
          // itemBuilder dipanggil untuk setiap item di list
          itemBuilder: (context, index) => _buildArticleCard(ctrl.articles[index], type),
        );
      }),
    );
  }

  Widget _buildArticleCard(ArticleModel article, String type) {
    return GestureDetector(
      onTap: () {
        // Kirim type dan id artikel ke DetailPage
        // DetailPage akan pakai ini untuk fetch detail dari API
        Get.toNamed(AppRoutes.DETAIL, arguments: {'type': type, 'id': article.id});
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
            color: const Color(0xFF1A1F3A), borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CachedNetworkImage = gambar dari URL + disimpan cache supaya tidak fetch ulang
            if (article.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: CachedNetworkImage(
                  imageUrl: article.imageUrl,
                  height: 180, width: double.infinity, fit: BoxFit.cover,
                  placeholder: (ctx, url) => _imagePlaceholder(),
                  errorWidget: (ctx, url, err) => _imagePlaceholder(),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.title,
                      style: const TextStyle(color: Colors.white, fontSize: 15,
                          fontWeight: FontWeight.bold, height: 1.4),
                      maxLines: 3, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  if (article.newsSite.isNotEmpty)
                    Text(article.newsSite,
                        style: const TextStyle(color: Color(0xFF6C63FF), fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(article.formattedDate,
                          style: const TextStyle(color: Colors.white54, fontSize: 12)),
                      const Icon(Icons.arrow_forward, color: Color(0xFF6C63FF), size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() => Container(
      height: 180, color: const Color(0xFF252A4A),
      child: const Center(child: Icon(Icons.image_outlined, color: Colors.white24, size: 48)));

  // Shimmer = efek loading skeleton (kotak abu-abu berkilap saat data belum siap)
  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: const Color(0xFF1A1F3A),
        highlightColor: const Color(0xFF252A4A),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 260,
          decoration: BoxDecoration(color: const Color(0xFF1A1F3A),
              borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget _buildError(ContentController ctrl, String type) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, color: Colors.white38, size: 64),
          const SizedBox(height: 16),
          Text(ctrl.errorMessage.value,
              style: const TextStyle(color: Colors.white54, fontSize: 14),
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => ctrl.fetchList(type), // retry → fetch ulang
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          ),
        ],
      ),
    );
  }
}
```

---

### `lib/app/modules/detail/detail_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/content_controller.dart';

// StatefulWidget karena perlu initState untuk fetch detail saat halaman pertama dibuka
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

    // Ambil arguments yang dikirim dari ListPage
    final args = Get.arguments as Map<String, dynamic>;
    type = args['type']; // untuk fetch detail dari API
    id   = args['id'];   // id artikel yang dipilih

    // Fetch detail begitu halaman terbuka
    ctrl.fetchDetail(type, id);
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      // LaunchMode.externalApplication = buka di browser eksternal (Chrome dll)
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
        title: Text('${ctrl.getLabel(type)} Detail',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),

      // FAB = Floating Action Button → tombol mengambang untuk buka URL artikel
      floatingActionButton: Obx(() {
        final article = ctrl.selectedArticle.value;
        if (article == null) return const SizedBox(); // sembunyikan kalau belum ada data
        return FloatingActionButton.extended(
          onPressed: () => _launchUrl(article.url), // buka article.url di browser
          backgroundColor: const Color(0xFF6C63FF),
          icon: const Icon(Icons.open_in_browser, color: Colors.white),
          label: const Text('Buka Website',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        );
      }),

      body: Obx(() {
        if (ctrl.isDetailLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
        }
        if (ctrl.errorMessage.value.isNotEmpty) {
          return Center(child: Text(ctrl.errorMessage.value,
              style: const TextStyle(color: Colors.white54)));
        }

        final article = ctrl.selectedArticle.value;
        if (article == null) return const SizedBox();

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar header artikel
              if (article.imageUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: article.imageUrl,
                  height: 240, width: double.infinity, fit: BoxFit.cover,
                  placeholder: (_, __) => Container(height: 240, color: const Color(0xFF1A1F3A),
                      child: const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)))),
                  errorWidget: (_, __, ___) => Container(height: 240, color: const Color(0xFF1A1F3A),
                      child: const Center(child: Icon(Icons.image_outlined, color: Colors.white24, size: 64))),
                ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul artikel
                    Text(article.title,
                        style: const TextStyle(color: Colors.white, fontSize: 20,
                            fontWeight: FontWeight.bold, height: 1.4)),
                    const SizedBox(height: 12),

                    // Sumber berita
                    if (article.newsSite.isNotEmpty)
                      Row(children: [
                        const Icon(Icons.source, color: Color(0xFF6C63FF), size: 16),
                        const SizedBox(width: 6),
                        Text(article.newsSite,
                            style: const TextStyle(color: Color(0xFF6C63FF), fontSize: 13,
                                fontWeight: FontWeight.w500)),
                      ]),
                    const SizedBox(height: 6),

                    // Tanggal publish (pakai getter formattedDate dari model)
                    Row(children: [
                      const Icon(Icons.calendar_today, color: Colors.white38, size: 14),
                      const SizedBox(width: 6),
                      Text(article.formattedDate,
                          style: const TextStyle(color: Colors.white38, fontSize: 13)),
                    ]),
                    const SizedBox(height: 20),
                    const Divider(color: Color(0xFF252A4A), thickness: 1),
                    const SizedBox(height: 20),

                    // Label section ringkasan
                    const Text('Ringkasan',
                        style: TextStyle(color: Colors.white70, fontSize: 13,
                            fontWeight: FontWeight.w600, letterSpacing: 1)),
                    const SizedBox(height: 10),

                    // Isi ringkasan artikel
                    Text(
                      article.summary.isNotEmpty ? article.summary : 'Tidak ada ringkasan tersedia.',
                      style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.6),
                    ),

                    // Padding bawah supaya konten tidak tertutup FAB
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
```

---

## STEP 10 — main.dart

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

void main() async {
  // Wajib dipanggil sebelum runApp kalau ada async di main
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // GetMaterialApp = versi GetX dari MaterialApp
    // Punya fitur tambahan: navigasi berbasis nama, dependency injection, dll
    return GetMaterialApp(
      title: 'Space News App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      initialBinding: InitialBinding(), // daftarkan semua controller di awal
      initialRoute: AppRoutes.LOGIN,    // halaman pertama yang dibuka
      getPages: AppPages.pages,         // daftar semua route yang tersedia
    );
  }
}
```

---

## 🔑 KONSEP KUNCI — WAJIB PAHAM

| Konsep | Artinya | Contoh di project ini |
|---|---|---|
| `.obs` | variabel yang bisa di-observe/dipantau | `RxBool isLoading = false.obs` |
| `Obx(()=> ...)` | widget yang rebuild otomatis saat `.obs` berubah | loading button, username di AppBar |
| `Get.find<T>()` | ambil instance controller yang sudah didaftarkan | `Get.find<AuthController>()` |
| `Get.toNamed()` | navigasi ke halaman lain | `Get.toNamed(AppRoutes.HOME)` |
| `Get.offAllNamed()` | navigasi + hapus semua history | dipakai saat login & logout |
| `arguments` | cara kirim data antar halaman di GetX | `{'type': 'articles', 'id': 123}` |
| `Get.arguments` | cara terima data di halaman tujuan | di ListPage dan DetailPage |
| `toMap()` | konversi objek → Map (untuk SQLite insert) | di UserModel |
| `fromMap()` | konversi Map → objek (untuk SQLite read) | di UserModel |
| `fromJson()` | konversi JSON → objek (untuk HTTP response) | di ArticleModel |
| `SharedPreferences` | simpan data sederhana (String, bool) | simpan username session |
| `sqflite` | database SQL lokal di device | simpan data user |

---

## 🚨 ERROR UMUM DAN SOLUSINYA

| Error | Penyebab | Solusi |
|---|---|---|
| `<queries>` error di build | Posisi salah di AndroidManifest | Taruh di luar `<application>` |
| `Null check operator` crash | Ambil arguments tapi null | Pastikan kirim arguments saat navigasi |
| `Get.find()` error | Controller belum didaftarkan | Cek InitialBinding |
| HTTP 400/404 | URL API salah | Cek endpoint dan format URL |
| Gambar tidak muncul | `image_url` null atau kosong | Pakai `if (article.imageUrl.isNotEmpty)` |
| SQLite tidak bisa buka | Path salah | Pakai package `path` untuk `join()` |

---

## ⚡ QUICK COMMANDS

```bash
flutter create nama_app        # buat project baru
flutter pub get                # install package setelah edit pubspec.yaml
flutter run                    # jalankan di emulator
flutter run --verbose          # jalankan + lihat log detail
flutter clean                  # bersihkan cache build (kalau ada error aneh)
flutter pub outdated           # cek package yang perlu update
```
