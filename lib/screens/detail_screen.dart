import 'package:flutter/material.dart';
import '../models/meal_detail.dart';
import '../services/api_service.dart';
import '../database/favorite_database.dart';

class DetailScreen extends StatefulWidget {
  final String idMeal;

  const DetailScreen({super.key, required this.idMeal});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService _apiService = ApiService();
  bool _isFavorite = false;
  MealDetail? _mealDetail;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMealDetail();
  }

  // Mengambil data detail makanan dari API dan mengecek status favorit di Hive
  Future<void> _loadMealDetail() async {
    try {
      final detail = await _apiService.getMealDetail(widget.idMeal);
      if (mounted) {
        setState(() {
          _mealDetail = detail;
          _isFavorite = FavoriteDatabase.isFavorite(widget.idMeal);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat resep: $e')),
        );
      }
    }
  }

  // Fungsi untuk menambah atau menghapus dari database Hive
  void _toggleFavorite() {
    if (_mealDetail == null) return;

    setState(() {
      if (_isFavorite) {
        FavoriteDatabase.removeFavorite(_mealDetail!.idMeal);
        _isFavorite = false;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dihapus dari Favorit'),
            duration: Duration(seconds: 1),
          ),
        );
      } else {
        FavoriteDatabase.addFavorite(_mealDetail!);
        _isFavorite = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ditambahkan ke Favorit'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFF8E7),
        body: Center(
          child: CircularProgressIndicator(color: Colors.orange),
        ),
      );
    }

    if (_mealDetail == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFF8E7),
        body: Center(
          child: Text('Data resep tidak ditemukan.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E7),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar makanan utama dengan tombol kembali di atasnya
            Stack(
              children: [
                Image.network(
                  _mealDetail!.strMealThumb,
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox(height: 300, child: Icon(Icons.broken_image, size: 100)),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: CircleAvatar(
                      backgroundColor: Colors.black.withOpacity(0.4),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Konten Detail 
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul Makanan
                  Text(
                    _mealDetail!.strMeal,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Kategori n asal negara
                  Row(
                    children: [
                      if (_mealDetail!.strCategory.isNotEmpty) ...[
                        _buildTag(Icons.restaurant, _mealDetail!.strCategory),
                        const SizedBox(width: 8),
                      ],
                      if (_mealDetail!.strArea.isNotEmpty)
                        _buildTag(Icons.location_on, _mealDetail!.strArea),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Tombol Favorit
                  
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _toggleFavorite,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isFavorite ? const Color(0xFFE57373) : Colors.orange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
                      label: Text(
                        _isFavorite ? 'Hapus dari Favorit' : 'Tambah ke Favorit',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Bagian Bahan-bahan
                  const Text(
                    'Bahan-bahan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _mealDetail!.ingredients.length,
                    itemBuilder: (context, index) {
                      final ingredient = _mealDetail!.ingredients[index];
                      final measure = _mealDetail!.measures.length > index 
                          ? _mealDetail!.measures[index] 
                          : '';
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '• ',
                              style: TextStyle(
                                fontSize: 16, 
                                fontWeight: FontWeight.bold,
                                color: Colors.orange
                              ),
                            ),
                            Expanded(
                              child: Text(
                                '$measure $ingredient'.trim(),
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF555555),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Bagian Cara Memasak
                  const Text(
                    'Cara Memasak',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _mealDetail!.strInstructions,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Color(0xFF555555),
                    ),
                    textAlign: TextAlign.justify,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget untuk membuat tag kategori dan asal negara
  Widget _buildTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.orange.shade800),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.orange.shade900,
            ),
          ),
        ],
      ),
    );
  }
}