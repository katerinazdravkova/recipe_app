import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal_detail.dart';
import '../services/api_service.dart';
import '../widgets/error_view.dart';

class MealDetailScreen extends StatefulWidget {
  final String? mealId;
  final bool isRandom;

  const MealDetailScreen({super.key, this.mealId, this.isRandom = false})
      : assert(mealId != null || isRandom);

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<MealDetail> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = widget.isRandom
        ? ApiService.getRandomMeal()
        : ApiService.getMealDetail(widget.mealId!);
  }

  Future<void> _openYoutube(String url) async {
    final ok = await launchUrl(Uri.parse(url),
        mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не може да се отвори линкот')),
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
              tooltip: 'Нов рандом рецепт',
              onPressed: () => setState(_load),
            ),
        ],
      ),
      body: FutureBuilder<MealDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: 'Не може да се вчита рецептот.',
              onRetry: () => setState(_load),
            );
          }
          final meal = snapshot.data!;
          final textTheme = Theme.of(context).textTheme;
          return ListView(
            children: [
              Image.network(meal.thumb,
                  height: 260,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                      height: 260, child: Icon(Icons.restaurant, size: 64))),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meal.name, style: textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, children: [
                      if (meal.category.isNotEmpty)
                        Chip(label: Text(meal.category)),
                      if (meal.area.isNotEmpty) Chip(label: Text(meal.area)),
                    ]),
                    const SizedBox(height: 16),
                    Text('Состојки', style: textTheme.titleLarge),
                    const SizedBox(height: 8),
                    ...meal.ingredients.map(
                      (i) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.check_circle_outline),
                        title: Text(i.name),
                        trailing: Text(i.measure),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Инструкции', style: textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(meal.instructions),
                    if (meal.youtube.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => _openYoutube(meal.youtube),
                        icon: const Icon(Icons.play_circle_fill),
                        label: const Text('Погледни на YouTube'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
