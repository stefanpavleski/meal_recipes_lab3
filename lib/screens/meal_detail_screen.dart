import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../models/meal_detail.dart';
import '../services/api_service.dart';
import '../widgets/app_network_image.dart';
import '../widgets/favorite_button.dart';
import '../widgets/ingredients_list.dart';
import '../widgets/status_views.dart';

/// Детален рецепт. Со [mealId] го вчитува тоа јадење (lookup.php),
/// а со [MealDetailScreen.random] вчитува рандом рецепт (random.php).
class MealDetailScreen extends StatefulWidget {
  final String? mealId;

  const MealDetailScreen({super.key, required String this.mealId});

  const MealDetailScreen.random({super.key}) : mealId = null;

  bool get isRandom => mealId == null;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final _api = ApiService();
  late Future<MealDetail> _mealFuture;

  @override
  void initState() {
    super.initState();
    _mealFuture = _load();
  }

  Future<MealDetail> _load() {
    final id = widget.mealId;
    return id == null ? _api.fetchRandomMeal() : _api.fetchMealDetail(id);
  }

  void _reload() {
    setState(() {
      _mealFuture = _load();
    });
  }

  Future<void> _openYoutube(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Линкот не може да се отвори.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isRandom ? 'Рецепт на денот' : 'Рецепт'),
        actions: [
          if (widget.isRandom)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Друг рандом рецепт',
              onPressed: _reload,
            ),
        ],
      ),
      body: FutureBuilder<MealDetail>(
        future: _mealFuture,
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
          return _MealDetailBody(
            meal: snapshot.data!,
            onOpenYoutube: _openYoutube,
          );
        },
      ),
    );
  }
}

class _MealDetailBody extends StatelessWidget {
  final MealDetail meal;
  final ValueChanged<String> onOpenYoutube;

  const _MealDetailBody({required this.meal, required this.onOpenYoutube});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final youtubeUrl = meal.youtubeUrl;

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: AppNetworkImage(url: meal.thumbnail),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            meal.name,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        FavoriteButton(
                          meal: Meal(
                            id: meal.id,
                            name: meal.name,
                            thumbnail: meal.thumbnail,
                            category: meal.category,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (meal.category.isNotEmpty)
                          Chip(
                            avatar: const Icon(Icons.restaurant, size: 16),
                            label: Text(meal.category),
                          ),
                        if (meal.area.isNotEmpty)
                          Chip(
                            avatar: const Icon(Icons.public, size: 16),
                            label: Text(meal.area),
                          ),
                      ],
                    ),
                    if (youtubeUrl != null) ...[
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => onOpenYoutube(youtubeUrl),
                        icon: const Icon(Icons.play_circle_outline),
                        label: const Text('Гледај на YouTube'),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text('Состојки', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    IngredientsList(ingredients: meal.ingredients),
                    const SizedBox(height: 20),
                    Text('Инструкции', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      meal.instructions,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
