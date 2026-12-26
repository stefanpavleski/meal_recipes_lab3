import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meals_grid.dart';
import '../widgets/search_field.dart';
import '../widgets/status_views.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final _api = ApiService();
  late Future<List<Meal>> _mealsFuture;
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _mealsFuture = _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  /// Без пребарување: filter.php?c=; со пребарување: search.php?s=,
  /// ограничено на избраната категорија.
  Future<List<Meal>> _load() {
    final query = _query.trim();
    if (query.isEmpty) {
      return _api.fetchMealsByCategory(widget.category);
    }
    return _api.searchMeals(query, category: widget.category);
  }

  void _reload() {
    setState(() {
      _mealsFuture = _load();
    });
  }

  void _onSearchChanged(String value) {
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: Column(
        children: [
          SearchField(
            hintText: 'Пребарај јадење во ${widget.category}...',
            onChanged: _onSearchChanged,
          ),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _mealsFuture,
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

                final meals = snapshot.data ?? [];
                if (meals.isEmpty) {
                  return const EmptyView(
                    message: 'Нема пронајдени јадења во оваа категорија.',
                  );
                }

                return MealsGrid(meals: meals);
              },
            ),
          ),
        ],
      ),
    );
  }
}
