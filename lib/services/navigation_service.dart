import 'package:material_ui/material_ui.dart';

import '../screens/meal_detail_screen.dart';

/// Навигација без BuildContext, за клик на нотификација.
class NavigationService {
  NavigationService._();

  static final navigatorKey = GlobalKey<NavigatorState>();

  /// Го отвора рандом рецептот на денот.
  static void openRandomRecipe() {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      // Апликацијата штотуку се стартува од нотификација: почекај го првиот frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => openRandomRecipe());
      return;
    }
    navigator.push(
      MaterialPageRoute(builder: (_) => const MealDetailScreen.random()),
    );
  }
}
