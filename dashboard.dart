import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_popup/flutter_map_marker_popup.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
// import 'package:word_cloud/word_cloud.dart';
import 'dart:convert';
import 'package:bank_review_ai/services/ollama_service.dart';

void main() {
  runApp(const MyApp());
}

// === HELPER FUNCTION: NORMALIZE NAME ===
// Normalizes a string to have its first letter capitalized.
String normalizeName(String s) {
  final trimmed = s.trim();
  if (trimmed.isEmpty) return '';
  final lower = trimmed.toLowerCase();
  // Handle acronyms like 'BCA' which might become 'Bca'
  if (lower == 'bca' || lower == 'bri' || lower == 'bni' || lower == 'btn') {
    return lower.toUpperCase();
  }
  return lower[0].toUpperCase() + lower.substring(1);
}

// === DAFTAR STOP WORDS ===
const Set<String> stopWords = {
  'ada', 'adalah', 'adanya', 'adapun', 'agak', 'agaknya', 'agar', 'akan', 'akankah', 'akhir', 'akhiri', 'akhirnya', 'aku', 'akulah', 'amat', 'amatlah', 'anda', 'andalah', 'antar', 'antara', 'antaranya', 'apa', 'apaan', 'apabila', 'apakah', 'apalagi', 'apatah', 'artinya', 'asal', 'asalkan', 'atas', 'atau', 'ataukah', 'ataupun', 'awal', 'awalnya', 'bagai', 'bagaikan', 'bagaimana', 'bagaimanakah', 'bagaimanapun', 'bagi', 'bagian', 'bahkan', 'bahwa', 'bahwasanya', 'baik', 'bakal', 'bakalan', 'balik', 'banyak', 'bapak', 'baru', 'bawah', 'beberapa', 'begini', 'beginian', 'beginikah', 'beginilah', 'begitu', 'begitukah', 'begitulah', 'begitupun', 'bekerja', 'belakang', 'belakangan', 'belum', 'belumlah', 'benar', 'benarkah', 'benarlah', 'berada', 'berakhir', 'berakhirlah', 'berakhirnya', 'berapa', 'berapakah', 'berapalah', 'berapapun', 'berarti', 'berawal', 'berbagai', 'berdatangan', 'beri', 'berikan', 'berikut', 'berikutnya', 'berjumlah', 'berkali-kali', 'berkata', 'berkehendak', 'berkeinginan', 'berkenaan', 'berlainan', 'berlalu', 'berlangsung', 'berlebihan', 'bermacam', 'bermacam-macam', 'bermaksud', 'bermula', 'bersama', 'bersama-sama', 'bersiap', 'bersiap-siap', 'bertanya', 'bertanya-tanya', 'berturut', 'berturut-turut', 'bertutur', 'berujar', 'berupa', 'besar', 'betul', 'betulkah', 'biasa', 'biasanya', 'bila', 'bilakah', 'bisa', 'bisakah', 'boleh', 'bolehkah', 'bolehlah', 'buat', 'bukan', 'bukankah', 'bukanlah', 'bukannya', 'bulan', 'bung', 'cara', 'caranya', 'cukup', 'cukupkah', 'cukuplah', 'cuma', 'dahulu', 'dalam', 'dan', 'dapat', 'dari', 'daripada', 'datang', 'demi', 'demikian', 'demikianlah', 'dengan', 'depan', 'di', 'dia', 'diakhiri', 'diakhirinya', 'dialah', 'diantara', 'diantaranya', 'diberi', 'diberikan', 'diberikannya', 'dibuat', 'dibuatnya', 'didapat', 'didatangkan', 'digunakan', 'diibaratkan', 'diibaratkannya', 'diingat', 'diingatkan', 'diinginkan', 'dijawab', 'dijelaskan', 'dijelaskannya', 'dikarenakan', 'dikatakan', 'dikatakannya', 'diketahui', 'diketahuinya', 'dikerjakan', 'dikirim', 'dilakukan', 'dilalui', 'dilihat', 'dimaksud', 'dimaksudkan', 'dimaksudkannya', 'dimaksudnya', 'diminta', 'dimintai', 'dimisalkan', 'dimulai', 'dimulailah', 'dimulainya', 'dimungkinkan', 'dini', 'dipastikan', 'diperbuat', 'diperbuatnya', 'dipergunakan', 'diperkirakan', 'diperlihatkan', 'diperlukan', 'diperlukannya', 'dipersoalkan', 'dipertanyakan', 'dipunyai', 'diri', 'dirinya', 'disampaikan', 'disebut', 'disebutkan', 'disebutkannya', 'disini', 'disinilah', 'ditambahkan', 'ditambahkannya', 'ditanya', 'ditanyai', 'ditanyakan', 'ditegaskan', 'ditujukan', 'ditunjuk', 'ditunjuki', 'ditunjukkan', 'ditunjukkannya', 'dituntun', 'diturunkan', 'ditya', 'ditzy', 'dong', 'dulu', 'empat', 'enggak', 'enggaknya', 'entah', 'entahlah', 'guna', 'gunakan', 'hal', 'hampir', 'hanya', 'hanyalah', 'hari', 'harus', 'haruslah', 'harusnya', 'hendak', 'hendaklah', 'hendaknya', 'hingga', 'ia', 'ialah', 'ibarat', 'ibaratkan', 'ibaratnya', 'ibu', 'ikut', 'ingat', 'ingat-ingat', 'ingin', 'inginkah', 'inginkan', 'ini', 'inikah', 'inilah', 'itu', 'itukah', 'itulah', 'jadi', 'jadilah', 'jadinya', 'jangan', 'jangankan', 'janganlah', 'jauh', 'jawab', 'jawaban', 'jawabnya', 'jelas', 'jelaskan', 'jelaslah', 'jelasnya', 'jika', 'jikalau', 'juga', 'jumlah', 'jumlahnya', 'justru', 'kala', 'kalau', 'kalaulah', 'kalaupun', 'kalian', 'kami', 'kamilah', 'kamu', 'kamulah', 'kan', 'kapan', 'kapankah', 'kapanpun', 'karena', 'karenanya', 'kasus', 'kata', 'katakan', 'katakanlah', 'katanya', 'ke', 'keadaan', 'kebetulan', 'kecil', 'kedua', 'keduanya', 'keinginan', 'kelamaan', 'kelihatan', 'kelihatannya', 'kelima', 'keluar', 'kembali', 'kemudian', 'kemungkinan', 'kemungkinannya', 'kenapa', 'kepada', 'kepadanya', 'kesampaian', 'keseluruhan', 'keseluruhannya', 'keterlaluan', 'ketika', 'khususnya', 'kini', 'kinilah', 'kira', 'kira-kira', 'kiranya', 'kita', 'kitalah', 'kok', 'kurang', 'lagi', 'lagian', 'lah', 'lain', 'lainnya', 'lalu', 'lama', 'lamanya', 'lanjut', 'lanjutnya', 'lebih', 'lewat', 'lima', 'luar', 'macam', 'maka', 'makanya', 'makin', 'malah', 'malahan', 'mampu', 'mampukah', 'mana', 'manakala', 'manalagi', 'masa', 'masalah', 'masalahnya', 'masih', 'masihkah', 'masing', 'masing-masing', 'mau', 'maupun', 'melainkan', 'melakukan', 'melalui', 'melihat', 'melihatnya', 'memang', 'memastikan', 'memberi', 'memberikan', 'membuat', 'memerlukan', 'memihak', 'meminta', 'memintakan', 'memisalkan', 'memperbuat', 'mempergunakan', 'memperkirakan', 'memperlihatkan', 'mempersiapkan', 'mempersoalkan', 'mempertanyakan', 'mempunyai', 'memulai', 'memungkinkan', 'menjadi', 'menjawab', 'menjelaskan', 'menuju', 'menurut', 'menuturkan', 'menyampaikan', 'menyangkut', 'menyatakan', 'menyebutkan', 'menyeluruh', 'menyiapkan', 'merasa', 'mereka', 'merekalah', 'merupakan', 'meski', 'meskipun', 'meyakini', 'meyakinkan', 'minta', 'mirip', 'misal', 'misalkan', 'misalnya', 'mula', 'mulai', 'mulailah', 'mulanya', 'mungkin', 'mungkinkah', 'nah', 'naik', 'namun', 'nanti', 'nantinya', 'nyaris', 'nyatanya', 'oleh', 'olehnya', 'pada', 'padahal', 'padanya', 'pak', 'paling', 'panjang', 'pantas', 'para', 'pasti', 'pastilah', 'penting', 'pentingnya', 'per', 'percuma', 'perlu', 'perlukah', 'perlunya', 'pernah', 'persoalan', 'pertama', 'pertama-tama', 'pertanyaan', 'pertanyakan', 'pihak', 'pihaknya', 'pukul', 'pula', 'pun', 'punya', 'rasa', 'rasanya', 'rata', 'rata-rata', 'rupanya', 'saat', 'saatnya', 'saja', 'sajalah', 'saling', 'sama', 'sama-sama', 'sambil', 'sampai', 'sampai-sampai', 'sampaikan', 'sana', 'sangat', 'sangatlah', 'sangkut', 'satu', 'saya', 'sayalah', 'se', 'sebab', 'sebabnya', 'sebagai', 'sebagaimana', 'sebagainya', 'sebagian', 'sebaik', 'sebaik-baiknya', 'sebaiknya', 'sebaliknya', 'sebanyak', 'sebelum', 'sebelumnya', 'sebenarnya', 'seberapa', 'sebesar', 'sebetulnya', 'sebisanya', 'sebuah', 'sebut', 'sebutlah', 'sebutnya', 'secara', 'secukupnya', 'sedang', 'sedangkan', 'sedemikian', 'sedikit', 'sedikitnya', 'seenaknya', 'segala', 'segalanya', 'segera', 'seharusnya', 'sehingga', 'seingat', 'sejak', 'sejauh', 'sejenak', 'sejumlah', 'sekadar', 'sekadarnya', 'sekali', 'sekali-kali', 'sekalian', 'sekaligus', 'sekalipun', 'sekarang', 'sekaranglah', 'sekecil', 'seketika', 'sekiranya', 'sekitar', 'sekitarnya', 'sekurang-kurangnya', 'sekurangnya', 'sela', 'selain', 'selaku', 'selalu', 'selama', 'selama-lamanya', 'selamanya', 'selanjutnya', 'seluruh', 'seluruhnya', 'semacam', 'semakin', 'semampu', 'semampunya', 'semasa', 'semasih', 'semata', 'semata-mata', 'semaunya', 'sementara', 'semisal', 'semisalnya', 'sempat', 'semua', 'semuanya', 'semula', 'sendiri', 'sendirian', 'sendirinya', 'seolah', 'seolah-olah', 'seorang', 'sepanjang', 'sepantasnya', 'sepantasnyalah', 'seperlunya', 'seperti', 'sepertinya', 'sepeserpun', 'sering', 'seringnya', 'serta', 'serupa', 'sesaat', 'sesampai', 'sesegera', 'sesekali', 'seseorang', 'sesuatu', 'sesuatunya', 'sesudah', 'sesudahnya', 'setelah', 'setempat', 'setengah', 'seterusnya', 'setiap', 'setiba', 'setibanya', 'setidak-tidaknya', 'setidaknya', 'setinggi', 'seusai', 'siapa', 'siapakah', 'siapapun', 'sini', 'sinilah', 'suatu', 'sudah', 'sudahkah', 'sudahlah', 'supaya', 'tadi', 'tadonya', 'tahu', 'tahun', 'tak', 'tambah', 'tambahnya', 'tampak', 'tampaknya', 'tandas', 'tandasnya', 'tanpa', 'tanya', 'tanyakan', 'tanyanya', 'tapi', 'tegas', 'tegasnya', 'telah', 'tempat', 'tengah', 'tentang', 'tentu', 'tentulah', 'tentunya', 'tepat', 'terakhir', 'terasa', 'terbanyak', 'terdahulu', 'terdapat', 'terdiri', 'terhadap', 'terhadapnya', 'teringat', 'teringat-ingat', 'terjadi', 'terjadilah', 'terjadinya', 'terkira', 'terlalu', 'terlebih', 'terlihat', 'termasuk', 'ternyata', 'tersampaikan', 'tersebut', 'tersebutlah', 'tertentu', 'tertuju', 'terus', 'terutama', 'tetap', 'tetapi', 'tiap', 'tiba', 'tiba-tiba', 'tidak', 'tidakkah', 'tidaklah', 'tiga', 'toh', 'turut', 'untuk', 'usah', 'usai', 'waduh', 'wah', 'wahai', 'waktu', 'waktunya', 'walau', 'walaupun', 'ya', 'yaitu', 'yakin', 'yakni', 'yang',
};

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dashboard Aplikasi',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        fontFamily: 'PlusJakartaSans',
      ),
      home: const DashboardPage(),
    );
  }
}

class Review {
  final String bankName;
  final String branchName;
  final String text;
  final String sentiment;
  final double rating;
  final LatLng location;
  final DateTime date;
  final String address;

  Review({
    required this.bankName,
    required this.branchName,
    required this.text,
    required this.sentiment,
    required this.rating,
    required this.location,
    required this.date,
    required this.address,
  });
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isLoading = true;
  String _errorMessage = '';
  List<Review> _allReviews = [];
  List<Review> _filteredReviews = [];

  // State for filters
  String _selectedBank = 'BCA';
  String _selectedBranch = 'Semua Cabang';
  String _selectedTime = 'Semua';
  String _selectedSentiment = 'Semua';

  List<String> _bankOptions = []; 

  // State for dynamic dropdown options
  // dashboard.dart (sekitar baris 109)
  final List<String> allowedBanks = ['BRI', 'BNI', 'BCA', 'MANDIRI', 'BTN'];
  List<String> _branchOptions = ['Semua Cabang'];

  final List<String> _sentiments = ['Semua', 'Positif', 'Netral', 'Negatif'];
  
  // Map warna: pakai key UPPERCASE agar gampang dicocokkan
  final Map<String, Color> _bankColors = {
    'BRI': Colors.red,
    'BNI': Colors.orange,
    'BCA': Colors.blue,
    'MANDIRI': Colors.yellow,
    'BTN': Colors.green,
  };

  final MapController _mapController = MapController();
  final PopupController _popupLayerController = PopupController();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final files = [
        'assets/review_bank_bca.json',
        'assets/review_bank_bni.json',
        'assets/review_bank_bri.json',
        'assets/review_bank_btn.json',
        'assets/review_bank_mandiri.json',
      ];

      List<Review> loadedReviews = [];

      for (var file in files) {
        final String jsonString = await rootBundle.loadString(file);
        final List<dynamic> jsonData = jsonDecode(jsonString);

        loadedReviews.addAll(jsonData.map((item) {
          final double rating = (item['place_rating'] as num?)?.toDouble() ?? 0.0;

          // Tentukan sentimen berdasarkan rating
          String sentiment;
          if (rating >= 4.0) {
            sentiment = "Positif";
          } else if (rating < 3.0) {
            sentiment = "Negatif";
          } else {
            sentiment = "Netral";
          }

          // === PERBAIKAN: Normalisasi nama bank dan cabang ===
          String bankName = normalizeName((item['Bankname'] ?? '').toString());
          // Handle multiple possible keys for branch name
          String branchName = normalizeName((item['name'] ?? item['Cabang'] ?? '').toString());

          return Review(
            bankName: bankName,
            branchName: branchName,
            text: item['review_text'] ?? 'Tidak ada review tertulis',
            sentiment: sentiment,
            rating: rating,
            location: LatLng(
              (item['lat'] as num).toDouble(),
              (item['lng'] as num).toDouble(),
            ),
            date: DateTime.tryParse(item['review_time'] ?? '') ?? DateTime.now(),
            address: item['formatted_address'] ?? '',
          );
        }));
      }

      _allReviews = loadedReviews;
      // === PERBAIKAN: Bangun opsi filter setelah data dimuat ===
      _buildFilterOptions();
      _applyFilters();
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat data JSON: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // === BARU: Membangun opsi filter Bank dari data yang ada ===
  void _buildFilterOptions() {
    final banks = <String>{};
    for (var r in _allReviews) {
      if (r.bankName.isNotEmpty) {
        banks.add(r.bankName);
      }
    }
    // Buat daftar yang sudah diurutkan
    final bankList = banks.toList()..sort();
    
    setState(() {
      _bankOptions = bankList;
      _buildBranchOptions(); // Panggil ini untuk inisialisasi
    });
  }

  // === BARU: Membangun opsi filter Cabang berdasarkan Bank yang dipilih ===
  void _buildBranchOptions() {
    final branches = <String>{};
    if (_selectedBank == 'Semua Bank') {
      // Jika 'Semua Bank', tampilkan semua cabang unik
      for (var r in _allReviews) {
         if (r.branchName.isNotEmpty) branches.add(r.branchName);
      }
    } else {
      // Jika bank tertentu dipilih, tampilkan cabang dari bank itu saja
      for (var r in _allReviews) {
        if (r.bankName.toLowerCase() == _selectedBank.toLowerCase()) {
           if (r.branchName.isNotEmpty) branches.add(r.branchName);
        }
      }
    }
    final branchList = ['Semua Cabang', ...branches.toList()..sort()];
    
    setState(() {
      _branchOptions = branchList;
      // Jika cabang yang terpilih sebelumnya tidak ada di list baru, reset
      if (!branchList.contains(_selectedBranch)) {
        _selectedBranch = 'Semua Cabang';
      }
    });
  }

  // === BARU: Fungsi untuk membatasi koordinat hanya di Jawa Timur ===
  bool _isInsideEastJava(LatLng location) {
    const double minLat = -8.8;  // Batas Selatan
    const double maxLat = -6.7;  // Batas Utara
    const double minLng = 110.8; // Batas Barat (Ngawi/Pacitan)
    const double maxLng = 114.6; // Batas Timur (Banyuwangi)
    
    return location.latitude >= minLat && 
           location.latitude <= maxLat && 
           location.longitude >= minLng && 
           location.longitude <= maxLng;
  }

  void _applyFilters() {
    _popupLayerController.hideAllPopups();
    setState(() {
      _filteredReviews = _allReviews.where((review) {
        // === PERBAIKAN: Saring data agar hanya menampilkan koordinat Pulau Jawa ===
        if (!_isInsideEastJava(review.location)) {
          return false; // Abaikan marker jika di luar Jawa
        }

        // === PERBAIKAN: Perbandingan case-insensitive ===
        final bankMatch = review.bankName.toLowerCase() == _selectedBank.toLowerCase();
        
        final branchMatch = _selectedBranch == 'Semua Cabang' ||
            review.branchName.toLowerCase() == _selectedBranch.toLowerCase();
            
        final sentimentMatch = _selectedSentiment == 'Semua' || review.sentiment == _selectedSentiment;

        bool timeMatch = true;
        final now = DateTime.now();
        if (_selectedTime == 'Minggu ini') {
          final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
          timeMatch = !review.date.isBefore(startOfWeek);
        } else if (_selectedTime == 'Bulan ini') {
          final startOfMonth = DateTime(now.year, now.month, 1);
          timeMatch = !review.date.isBefore(startOfMonth);
        } else if (_selectedTime == '1 Tahun') {
          final startOfYear = DateTime(now.year - 1, now.month, now.day);
          timeMatch = !review.date.isBefore(startOfYear);
        }

        return bankMatch && branchMatch && sentimentMatch && timeMatch;
      }).toList();
    });
  }

  // Map Zoom
  void _zoomIn() {
    _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1);
  }

  void _zoomOut() {
    _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1);
  }


  void _resetFilters() {
    _popupLayerController.hideAllPopups();
    setState(() {
      _selectedBank = 'BCA';
      _selectedBranch = 'Semua Cabang';
      _selectedTime = 'Semua';
      _selectedSentiment = 'Semua';
      // === PERBAIKAN: Bangun ulang opsi cabang setelah reset ===
      _buildBranchOptions(); 
    });
    _applyFilters();
  }
  
  // === BARU: Helper untuk mendapatkan warna berdasarkan nama bank ===
  Color _getColorForReview(Review r) {
    return _bankColors[r.bankName.toUpperCase()] ?? Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Scaffold(
        body: Center(
          child: Text(
            _errorMessage,
            style: const TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: LayoutBuilder(
          builder: (context, constraints) {
            const double desktopBreakpoint = 1000.0;
            final bool isDesktop = constraints.maxWidth > desktopBreakpoint;

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: _buildFilterSection(),
                  ),
                  const SizedBox(height: 24),
                  isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: _buildBranchDistributionMap()),
                            const SizedBox(width: 24),
                            Expanded(
                                flex: 1,
                                child: _buildRatingDistributionChart(_filteredReviews)),
                          ],
                        )
                      : Column(
                          children: [
                            _buildBranchDistributionMap(),
                            const SizedBox(height: 24),
                            _buildRatingDistributionChart(_filteredReviews),
                          ],
                        ),
                  const SizedBox(height: 24),
                  isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: _buildRatingTrendChart(_filteredReviews)),
                            const SizedBox(width: 24),
                            Expanded(flex: 1, child: _buildReviewSummary(_filteredReviews)),
                          ],
                        )
                      : Column(
                          children: [
                            _buildRatingTrendChart(_filteredReviews),
                            const SizedBox(height: 24),
                            _buildReviewSummary(_filteredReviews),
                          ],
                        ),
                  const SizedBox(height: 24),
                  _buildSummarySection(_filteredReviews),
                  _buildRecentReviewsTable(_filteredReviews),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    InputDecoration buildInputDecoration(String label, IconData icon) {
      return InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      );
    }

    Widget buildDropdown(
        String value, String label, IconData icon,
        List<String> items, ValueChanged<String?> onChanged) {
      return DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        decoration: buildInputDecoration(label, icon),
        onChanged: onChanged,
        selectedItemBuilder: (context) => items.map((itemValue) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Text(
              itemValue,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          );
        }).toList(),
        items: items.map<DropdownMenuItem<String>>((String itemValue) {
          return DropdownMenuItem<String>(
            value: itemValue,
            child: Text(
              itemValue,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          );
        }).toList(),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            children: [
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 12,
                childAspectRatio: 3.2,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  buildDropdown(_selectedBank, 'Bank', Icons.account_balance,
                      _bankOptions, // Menggunakan state
                      (newValue) {
                    setState(() {
                      _selectedBank = newValue!;
                      _selectedBranch = 'Semua Cabang'; // Reset cabang
                      _buildBranchOptions(); // Bangun ulang opsi cabang
                      _applyFilters();
                    });
                  }),
                  buildDropdown(_selectedBranch, 'Cabang',
                      Icons.store_mall_directory, _branchOptions, (newValue) { // Menggunakan state
                    setState(() {
                      _selectedBranch = newValue!;
                      _applyFilters();
                    });
                  }),
                  buildDropdown(_selectedTime, 'Waktu', Icons.calendar_today,
                      ['Semua', 'Minggu ini', 'Bulan ini', '1 Tahun'], (newValue) {
                    setState(() {
                      _selectedTime = newValue!;
                      _applyFilters();
                    });
                  }),
                  buildDropdown(_selectedSentiment, 'Sentimen',
                      Icons.sentiment_satisfied, _sentiments, (newValue) {
                    setState(() {
                      _selectedSentiment = newValue!;
                      _applyFilters();
                    });
                  }),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: OutlinedButton.icon(
                  onPressed: _resetFilters,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Bersihkan'),
                ),
              ),
            ],
          );
        } else {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: buildDropdown(_selectedBank, 'Bank', Icons.account_balance,
                    _bankOptions, // Menggunakan state
                    (newValue) {
                  setState(() {
                    _selectedBank = newValue!;
                    _selectedBranch = 'Semua Cabang'; // Reset cabang
                    _buildBranchOptions(); // Bangun ulang opsi cabang
                    _applyFilters();
                  });
                }),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: buildDropdown(
                    _selectedBranch, 'Cabang', Icons.store_mall_directory,
                    _branchOptions, (newValue) { // Menggunakan state
                  setState(() {
                    _selectedBranch = newValue!;
                    _applyFilters();
                  });
                }),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: buildDropdown(_selectedTime, 'Waktu', Icons.calendar_today,
                    ['Semua', 'Minggu ini', 'Bulan ini', '1 Tahun'], (newValue) {
                  setState(() {
                    _selectedTime = newValue!;
                    _applyFilters();
                  });
                }),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: buildDropdown(_selectedSentiment, 'Sentimen',
                    Icons.sentiment_satisfied, _sentiments, (newValue) {
                  setState(() {
                    _selectedSentiment = newValue!;
                    _applyFilters();
                  });
                }),
              ),
              const SizedBox(width: 16),
              Padding(
                padding: const EdgeInsets.only(top: 6.0), // Align button better
                child: OutlinedButton.icon(
                  onPressed: _resetFilters,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Bersihkan'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
                  ),
                ),
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildBranchDistributionMap() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Branch Distribution Map',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: _bankColors.entries.map((entry) {
              return _buildMapLegend(entry.key, entry.value);
            }).toList(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 400,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: const LatLng(-7.275445, 112.728845),
                      // === PERBAIKAN 1: Naikkan zoom agar layar muat ke dalam bounding box ===
                      initialZoom: 12.5, 
                      cameraConstraint: CameraConstraint.contain(
                        bounds: LatLngBounds(
                          // === PERBAIKAN 2: Perluas sedikit batas wilayahnya ===
                          const LatLng(-7.70, 112.40), // Batas Barat Daya
                          const LatLng(-7.00, 113.00), // Batas Timur Laut
                        ),
                      ),
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                      onTap: (_, __) => _popupLayerController.hideAllPopups(),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.app',
                      ),
                      PopupMarkerLayer(
                        options: PopupMarkerLayerOptions(
                          popupController: _popupLayerController,
                          markers: _filteredReviews.map((review) {
                            return Marker(
                              point: review.location,
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.location_on,
                                // === PERBAIKAN: Gunakan helper function untuk warna ===
                                color: _getColorForReview(review),
                                size: 40.0,
                              ),
                            );
                          }).toList(),
                          popupDisplayOptions: PopupDisplayOptions(
                            builder: (BuildContext context, Marker marker) {
                              Review? review;
                              try {
                                review = _filteredReviews.firstWhere(
                                    (r) => r.location == marker.point);
                              } catch (e) {
                                review = null;
                              }

                              if (review != null) {
                                return _buildPopupWidget(review);
                              }
                              return const SizedBox.shrink();
                            },
                            snap: PopupSnap.markerTop,
                            animation: const PopupAnimation.fade(
                                duration: Duration(milliseconds: 300)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: Column(
                      children: [
                        FloatingActionButton.small(
                          heroTag: 'zoom_in',
                          onPressed: _zoomIn,
                          child: const Icon(Icons.add),
                        ),
                        const SizedBox(height: 8),
                        FloatingActionButton.small(
                          heroTag: 'zoom_out',
                          onPressed: _zoomOut,
                          child: const Icon(Icons.remove),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // (Sisa widget lainnya tidak berubah dan tetap sama seperti kode asli Anda)
  // ... _buildPopupWidget, _buildMapLegend, _buildRatingDistributionChart, etc.
  
  // -- PASTE SISA WIDGET BUILDER DI SINI DARI KODE ASLI --
  
  Widget _buildPopupWidget(Review review) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${review.bankName} - ${review.branchName}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const Divider(),
          Text(
            review.address,
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              icon: const Icon(Icons.copy, size: 16),
              label: const Text('Salin Alamat'),
              style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8)),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: review.address))
                    .then((_) {
                  Fluttertoast.showToast(
                    msg: "Alamat berhasil disalin!",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: Colors.green,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                  _popupLayerController.hideAllPopups();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  // Map Legend
  Widget _buildMapLegend(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
  //;;;;;

  Widget _buildRatingDistributionChart(List<Review> reviews) {
    final Map<int, int> ratingCount = {};
    for (var review in reviews) {
      final rating = review.rating.toInt();
      ratingCount[rating] = (ratingCount[rating] ?? 0) + 1;
    }
    final List<BarChartGroupData> barGroups = [];
    for (int i = 1; i <= 5; i++) {
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: (ratingCount[i] ?? 0).toDouble(),
              color: Colors.blue.shade400,
              width: 15,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }
    return Container(
      height: 480,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rating Distribution',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: BarChart(
              BarChartData(
                barGroups: barGroups,
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    bottom: BorderSide(color: Colors.grey, width: 1),
                    left: BorderSide(color: Colors.grey, width: 1),
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          space: 4,
                          child: Text(value.toInt().toString()),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      getTitlesWidget: (value, meta) {
                        return Text(value.toInt().toString(), style: const TextStyle(fontSize: 14));
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(
                  show: true,
                  drawVerticalLine: false,
              
                ),
                groupsSpace: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingTrendChart(List<Review> reviews) {
    if (reviews.length < 2) {
      return Container(
        height: 300,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'Data tidak cukup untuk menampilkan tren rating.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }

    reviews.sort((a, b) => a.date.compareTo(b.date));
    final Map<DateTime, List<double>> dailyRatings = {};
    for (var review in reviews) {
      final dateKey = DateTime(review.date.year, review.date.month, review.date.day);
      dailyRatings.putIfAbsent(dateKey, () => []).add(review.rating);
    }

    final List<FlSpot> spots = [];
    final sortedDates = dailyRatings.keys.toList();
    for (int i = 0; i < sortedDates.length; i++) {
      final date = sortedDates[i];
      final ratings = dailyRatings[date]!;
      final avgRating = ratings.reduce((a, b) => a + b) / ratings.length;
      spots.add(FlSpot(i.toDouble(), avgRating));
    }

    return Container(
      height: 300,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rating Trend Over Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 24),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: 1,
                maxY: 5,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (spot) => Colors.blueAccent,
                    getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                      return touchedBarSpots.map((barSpot) {
                        final spotIndex = barSpot.spotIndex;
                        if (spotIndex < 0 || spotIndex >= sortedDates.length) return null;
                        final date = sortedDates[spotIndex];
                        return LineTooltipItem(
                          '${DateFormat('d MMM').format(date)}\n',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          children: [
                            TextSpan(
                              text: barSpot.y.toStringAsFixed(2),
                              style: const TextStyle(fontWeight: FontWeight.normal),
                            ),
                          ],
                        );
                      }).whereType<LineTooltipItem>().toList();
                    },
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) => const FlLine(color: Colors.grey, strokeWidth: 0.5),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: (spots.length / 5).ceilToDouble(),
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < sortedDates.length) {
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            space: 8,
                            child: Text(DateFormat('d/M').format(sortedDates[index]), style: const TextStyle(fontSize: 12)),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      reservedSize: 32,
                      getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(fontSize: 12)),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: Colors.blue,
                    barWidth: 3,
                    belowBarData: BarAreaData(show: false),
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

// wordcloud to summary
 Widget _buildReviewSummary(List<Review> reviews) {
  if (reviews.isEmpty) {
    return _buildEmptySummaryMessage(
      'Data tidak cukup untuk membuat summary.',
    );
  }

  return FutureBuilder<String>(
    future: OllamaService().summarizeReviews(
      reviews.map((review) => review.text).toList(),
    ),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(13),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Review Summary',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Gemma sedang merangkum review...'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }

      if (snapshot.hasError) {
        return _buildEmptySummaryMessage(
          'Gagal membuat summary.\n'
          'Pastikan Ollama sedang berjalan di komputer owner.',
        );
      }

      final summary = snapshot.data?.trim();

      if (summary == null || summary.isEmpty) {
        return _buildEmptySummaryMessage(
          'Summary tidak tersedia.',
        );
      }

      return Container(
        height: 300,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Review Summary',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  summary,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildEmptySummaryMessage(String message) {
  return Container(
    height: 300,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(13),
          blurRadius: 15,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Review Summary',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Center(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildSummaryInfoCard({required IconData icon, required String value, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.blue.shade600, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Text(
                label,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(List<Review> reviews) {
    if (reviews.isEmpty) {
      return const SizedBox.shrink();
    }

    final int totalReviews = reviews.length;
    final int uniqueBanks = reviews.map((r) => r.bankName).toSet().length;
    final int uniqueBranches = reviews.map((r) => r.branchName).toSet().length;

    final dates = reviews.map((r) => r.date).toList();
    dates.sort();
    final DateTime firstDate = dates.first;
    final DateTime lastDate = dates.last;

    final dateFormat = DateFormat('d MMM yyyy');
    final String dateRange = '${dateFormat.format(firstDate)} - ${dateFormat.format(lastDate)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Data Overview',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16.0,
          runSpacing: 16.0,
          children: [
            _buildSummaryInfoCard(
              icon: Icons.reviews_outlined,
              value: totalReviews.toString(),
              label: 'Total Ulasan',
            ),
            _buildSummaryInfoCard(
              icon: Icons.account_balance_outlined,
              value: uniqueBanks.toString(),
              label: 'Bank Unik',
            ),
            _buildSummaryInfoCard(
              icon: Icons.store_outlined,
              value: uniqueBranches.toString(),
              label: 'Cabang Unik',
            ),
            _buildSummaryInfoCard(
              icon: Icons.date_range_outlined,
              value: dateRange,
              label: 'Rentang Tanggal',
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildRecentReviewsTable(List<Review> reviews) {
    if (reviews.isEmpty) {
      return const SizedBox.shrink();
    }

    final shuffledReviews = List<Review>.from(reviews)..shuffle(Random());
    final recentReviews = shuffledReviews.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Reviews (Random 5)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    columnSpacing: 24.0,
                    columns: const [
                      DataColumn(label: Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Bank', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Cabang', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Expanded(child: Text('Review', style: TextStyle(fontWeight: FontWeight.bold)))),
                      DataColumn(label: Text('Rating', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Sentimen', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: recentReviews.map((review) {
                      return DataRow(cells: [
                        DataCell(Text(DateFormat('d/M/yyyy').format(review.date))),
                        DataCell(Text(review.bankName)),
                        DataCell(Text(review.branchName)),
                        DataCell(
                          SizedBox(
                            width: 350,
                            child: Text(
                              review.text,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ),
                        DataCell(Text(review.rating.toString())),
                        DataCell(Text(review.sentiment)),
                      ]);
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}