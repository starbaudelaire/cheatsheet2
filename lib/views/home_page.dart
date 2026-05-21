import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/api_service.dart';
import '../data/food_model.dart';
import 'detail_page.dart';
import 'login_page.dart'; // Import biar bisa balik ke halaman login

class FoodHomePage extends StatefulWidget {
  const FoodHomePage({super.key});

  @override
  State<FoodHomePage> createState() => _FoodHomePageState();
}

class _FoodHomePageState extends State<FoodHomePage> {
  final ApiService _apiService = ApiService();
  final _myBox = Hive.box('food_favorites');

  String _username = 'User';
  String _selectedCategory = 'Beef'; // Default Kategori
  List<FoodModel> _foods = [];
  bool _isLoading = false;

  final List<String> _categories = ['Beef', 'Chicken', 'Pork'];

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _fetchFoodData(_selectedCategory);
  }

  void _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? 'User';
    });
  }

  void _fetchFoodData(String category) async {
    setState(() {
      _isLoading = true;
      _selectedCategory = category;
    });

    try {
      final data = await _apiService.fetchFoodByCategory(category);
      setState(() {
        _foods = data;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error API: $e')));
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleFavorite(FoodModel meal) {
    String id = meal.idMeal;
    setState(() {
      if (_myBox.containsKey(id)) {
        _myBox.delete(id);
      } else {
        _myBox.put(id, meal.toMap()); // Simpan map murni ke database Hive
      }
    });
  }

  // FITUR UTAMA LOGOUT BARU MURNI SHAREDPREFERENCES
  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLogin', false); // Matikan status login user
    await prefs.remove('username'); // Bersihkan username biar steril

    if (mounted) {
      // Tendang balik user ke Halaman Login Page dan bersihkan stack navigasi!
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Halo!, $_username'), // Menampilkan nama user
        actions: [
          // TOMBOL LOGOUT BARU DI POJOK KANAN APPBAR
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () {
              // Kasih dialog konfirmasi biar keren dan profesional di depan aslab, pak!
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Yakin lu mau keluar dari aplikasi, pak?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Kaga'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _logout(); // Eksekusi tendang session login!
                      },
                      child: const Text('Iya', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text('Makan Bang!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          
          // 1. KOMPONEN KATEGORI FILTER MAKANAN (Wajib)
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                String cat = _categories[index];
                bool isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (_) => _fetchFoodData(cat), // Ambil data kategori baru
                    selectedColor: Colors.blueGrey,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          
          // 2. DAFTAR MAKANAN
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator()) // Efek loading indicator
                : _foods.isEmpty
                    ? const Center(child: Text('Data Makanan Kosong'))
                    : ListView.builder(
                        itemCount: _foods.length,
                        itemBuilder: (context, index) {
                          final FoodModel meal = _foods[index]; // Objek model murni
                          bool isFav = _myBox.containsKey(meal.idMeal);

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            child: ListTile(
                              leading: Image.network(meal.strMealThumb, width: 50, height: 50, fit: BoxFit.cover),
                              title: Text(meal.strMeal),
                              subtitle: Text(meal.strCountry ?? 'Asal Negara Rahasia'),
                              trailing: SizedBox(
                                width: 48,
                                child: IconButton(
                                  icon: Icon(
                                    isFav ? Icons.favorite : Icons.favorite_border,
                                    color: isFav ? Colors.red : Colors.grey,
                                  ),
                                  onPressed: () => _toggleFavorite(meal),
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DetailPage(idMeal: meal.idMeal),
                                  ),
                                ).then((_) {
                                  setState(() {}); // Sinkronkan UI love icon pas balik balik layar!
                                });
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}