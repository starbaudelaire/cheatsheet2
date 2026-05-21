class FoodModel {
  final String idMeal;
  final String strMeal;
  final String strMealThumb;
  final String? strCountry; // Bersifat nullable karena endpoint filter kategori tidak langsung menyediakan area

  FoodModel({
    required this.idMeal,
    required this.strMeal,
    required this.strMealThumb,
    this.strCountry,
  });

  // Konstruktor khusus buat mapping data mentah dari API
  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      idMeal: json['idMeal'] ?? '',
      strMeal: json['strMeal'] ?? 'Unknown Makanan',
      strMealThumb: json['strMealThumb'] ?? '',
      strCountry: json['strCountry'] ?? json['strArea'], 
    );
  }

  // Ditransformasi jadi Map biar gampang disimpen murni ke database Hive
  Map<String, dynamic> toMap() {
    return {
      'idMeal': idMeal,
      'strMeal': strMeal,
      'strMealThumb': strMealThumb,
      'strCountry': strCountry,
    };
  }

  // Mapping balik dari database lokal Hive ke objek class model
  factory FoodModel.fromMap(Map<dynamic, dynamic> map) {
    return FoodModel(
      idMeal: map['idMeal'] ?? '',
      strMeal: map['strMeal'] ?? '',
      strMealThumb: map['strMealThumb'] ?? '',
      strCountry: map['strCountry'],
    );
  }
}