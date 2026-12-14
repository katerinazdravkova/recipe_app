import 'dart:async';
import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  late Future<List<Meal>> _future;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _load('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _load(String query) {
    _future = query.isEmpty
        ? ApiService.getMealsByCategory(widget.category)
        : ApiService.searchMealsInCategory(query, widget.category);
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() => _load(value.trim()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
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
          SearchField(hint: 'Пребарај јадења...', onChanged: _onSearch),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: 'Не може да се вчитаат јадењата.',
                    onRetry: () => setState(() => _load('')),
                  );
                }
                final meals = snapshot.data!;
                if (meals.isEmpty) {
                  return const Center(child: Text('Нема пронајдени јадења'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: meals.length,
                  itemBuilder: (_, i) => MealCard(
                    meal: meals[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealDetailScreen(mealId: meals[i].id),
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
