import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';

/// Срце за означување на рецепт како омилен.
class FavoriteButton extends StatelessWidget {
  final Meal meal;

  /// Кога е над слика, копчето добива полупровидна позадина.
  final bool onImage;

  const FavoriteButton({super.key, required this.meal, this.onImage = false});

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesService.instance;

    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final isFavorite = favorites.isFavorite(meal.id);
        return IconButton(
          icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
          color: isFavorite ? Colors.red : (onImage ? Colors.white : null),
          style: onImage
              ? IconButton.styleFrom(backgroundColor: Colors.black45)
              : null,
          tooltip: isFavorite ? 'Отстрани од омилени' : 'Додај во омилени',
          onPressed: () => favorites.toggle(meal),
        );
      },
    );
  }
}
