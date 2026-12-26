import 'package:material_ui/material_ui.dart';

import '../services/favorites_service.dart';
import '../widgets/meals_grid.dart';
import '../widgets/status_views.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Омилени рецепти')),
      body: ListenableBuilder(
        listenable: favorites,
        builder: (context, _) {
          final meals = favorites.favorites;
          if (meals.isEmpty) {
            return const EmptyView(
              icon: Icons.favorite_border,
              message:
                  'Немате омилени рецепти.\nДодајте ги со срцето на картичките.',
            );
          }
          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: MealsGrid(meals: meals),
          );
        },
      ),
    );
  }
}
