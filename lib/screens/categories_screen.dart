import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/search_field.dart';
import '../widgets/status_views.dart';
import 'favorites_screen.dart';
import 'meal_detail_screen.dart';
import 'meals_screen.dart';
import 'reminder_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _api = ApiService();
  late Future<List<Category>> _categoriesFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _api.fetchCategories();
  }

  void _reload() {
    setState(() {
      _categoriesFuture = _api.fetchCategories();
    });
  }

  void _openRandomMeal() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MealDetailScreen.random()),
    );
  }

  void _openReminder() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ReminderScreen()),
    );
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const FavoritesScreen()),
    );
  }

  void _openCategory(Category category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MealsScreen(category: category.name),
      ),
    );
  }

  List<Category> _filter(List<Category> categories) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return categories;
    return categories
        .where((c) => c.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Потсетник',
            onPressed: _openReminder,
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Омилени рецепти',
            onPressed: _openFavorites,
          ),
          IconButton(
            icon: const Icon(Icons.casino_outlined),
            tooltip: 'Рандом рецепт на денот',
            onPressed: _openRandomMeal,
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hintText: 'Пребарај категорија...',
            onChanged: (value) => setState(() => _query = value),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingView();
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: snapshot.error.toString(),
                    onRetry: _reload,
                  );
                }

                final categories = _filter(snapshot.data ?? []);
                if (categories.isEmpty) {
                  return const EmptyView(
                    message: 'Нема категории што одговараат на пребарувањето.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return CategoryCard(
                      category: category,
                      onTap: () => _openCategory(category),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
