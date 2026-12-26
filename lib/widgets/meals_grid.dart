import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../screens/meal_detail_screen.dart';
import 'meal_grid_item.dart';

/// Grid од јадења; клик на картичка го отвора деталниот рецепт.
class MealsGrid extends StatelessWidget {
  final List<Meal> meals;

  const MealsGrid({super.key, required this.meals});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: meals.length,
      itemBuilder: (context, index) {
        final meal = meals[index];
        return MealGridItem(
          meal: meal,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MealDetailScreen(mealId: meal.id),
            ),
          ),
        );
      },
    );
  }
}
