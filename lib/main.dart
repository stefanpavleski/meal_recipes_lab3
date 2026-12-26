import 'package:material_ui/material_ui.dart';

import 'screens/categories_screen.dart';
import 'services/favorites_service.dart';
import 'services/navigation_service.dart';
import 'services/notification_service.dart';
import 'services/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FavoritesService.instance.load();
  await PushService.instance.init();
  await NotificationService.instance.init();

  runApp(const MealRecipesApp());
}

class MealRecipesApp extends StatelessWidget {
  const MealRecipesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Рецепти',
      navigatorKey: NavigationService.navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: const CategoriesScreen(),
    );
  }
}
