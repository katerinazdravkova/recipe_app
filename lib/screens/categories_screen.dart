import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/error_view.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';
import 'meals_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<Category>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = ApiService.getCategories();
  }

  void _reload() => setState(() => _future = ApiService.getCategories());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории'),
        actions: [
          IconButton(
            icon: const Icon(Icons.casino),
            tooltip: 'Рецепт на денот',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MealDetailScreen(isRandom: true),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Пребарај категории...',
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: 'Не може да се вчитаат категориите.',
                    onRetry: _reload,
                  );
                }
                final items = snapshot.data!
                    .where((c) => c.name.toLowerCase().contains(_query))
                    .toList();
                if (items.isEmpty) {
                  return const Center(child: Text('Нема резултати'));
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) => CategoryCard(
                    category: items[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealsScreen(category: items[i].name),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
