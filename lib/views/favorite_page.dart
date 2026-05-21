import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/food_model.dart';
import 'detail_page.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  final _myBox = Hive.box('food_favorites');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Makanan Favorit (Hive)')),
      // ValueListenableBuilder bawaan Hive bikin data auto-sync hilang seketika pas lu delete!
      body: ValueListenableBuilder(
        valueListenable: _myBox.listenable(),
        builder: (context, Box box, _) {
          final favoriteFoods = box.values.toList();

          if (favoriteFoods.isEmpty) {
            return const Center(child: Text('Belum ada daftar makanan favorit lu, pak.'));
          }

          return ListView.builder(
            itemCount: favoriteFoods.length,
            itemBuilder: (context, index) {
              final mapData = favoriteFoods[index];
              final FoodModel meal = FoodModel.fromMap(mapData); // Konversi Map Hive balik ke Objek Class Model

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: Image.network(meal.strMealThumb, width: 50, height: 50, fit: BoxFit.cover),
                  title: Text(meal.strMeal),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.blueGrey),
                    onPressed: () {
                      setState(() {
                        box.delete(meal.idMeal); // Fitur hapus data dari favorit lokal
                      });
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(idMeal: meal.idMeal),
                      ),
                    ).then((_) => setState(() {}));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}