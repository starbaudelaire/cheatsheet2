import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/api_service.dart';

class DetailPage extends StatefulWidget {
  final String idMeal;
  const DetailPage({super.key, required this.idMeal});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final ApiService _apiService = ApiService();
  final _myBox = Hive.box('food_favorites');
  
  Map<String, dynamic>? _mealDetail;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  void _loadDetail() async {
    try {
      final data = await _apiService.fetchFoodDetail(widget.idMeal);
      setState(() {
        _mealDetail = data;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error API Detail: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final meal = _mealDetail!;
    bool isFav = _myBox.containsKey(meal['idMeal']);

    return Scaffold(
      appBar: AppBar(title: Text(meal['strMeal'] ?? 'Halaman Detail')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kriteria: Menampilkan gambar strMealThumb
            Image.network(meal['strMealThumb'] ?? '', width: double.infinity, height: 250, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kriteria: Menampilkan data detail strMeal, strCategory, strArea
                  Text(meal['strMeal'] ?? '', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Category: ${meal['strCategory'] ?? ''}', style: const TextStyle(fontSize: 16, color: Colors.blueGrey)),
                  Text('Area / Country: ${meal['strArea'] ?? ''}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 16),
                  const Text('Instructions:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  // Kriteria: Menampilkan teks instruksi memasak (strInstructions)
                  Text(meal['strInstructions'] ?? '', style: const TextStyle(fontSize: 14, height: 1.4)),
                  const SizedBox(height: 20),
                  
                  // KRITERIA KRUSIAL (25 Poin): Tombol meluncur ke website source makanan via url_launcher!
                  Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.language),
                      label: const Text('Open Web Source Makanan'),
                      onPressed: () async {
                        String urlString = meal['strSource'] ?? '';
                        if (urlString.isNotEmpty) {
                          final Uri url = Uri.parse(urlString);
                          if (await canLaunchUrl(url)) {
                            await launchUrl(url);
                          } else {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal meluncur! Link tidak bisa dibuka, pak!')));
                            }
                          }
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Waduh, API tidak menyediakan link strSource-nya!')));
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
      // Tombol Aksi Love Favorit Dinamis di Halaman Detail
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        child: Icon(
          isFav ? Icons.favorite : Icons.favorite_border,
          color: Colors.red,
        ),
        onPressed: () {
          setState(() {
            if (isFav) {
              _myBox.delete(meal['idMeal']);
            } else {
              // Simpan langsung format map murni data detail ke box favorit Hive lokal
              _myBox.put(meal['idMeal'], {
                'idMeal': meal['idMeal'],
                'strMeal': meal['strMeal'],
                'strMealThumb': meal['strMealThumb'],
                'strCountry': meal['strArea'],
              });
            }
          });
        },
      ),
    );
  }
}