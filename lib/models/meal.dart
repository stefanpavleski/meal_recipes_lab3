/// Кратки податоци за јадење (за grid приказот).
class Meal {
  final String id;
  final String name;
  final String thumbnail;

  /// Категоријата е позната само кај резултатите од search.php.
  final String? category;

  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? '',
      thumbnail: json['strMealThumb'] as String? ?? '',
      category: json['strCategory'] as String?,
    );
  }

  /// Истиот формат како API-то, за зачувување на омилените рецепти.
  Map<String, dynamic> toJson() => {
    'idMeal': id,
    'strMeal': name,
    'strMealThumb': thumbnail,
    'strCategory': category,
  };
}
