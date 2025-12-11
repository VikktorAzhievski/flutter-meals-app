import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';
import '../screens/meal_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favService = Provider.of<FavoritesService>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Омилени рецепти')),
      body: favService.favorites.isEmpty
          ? const Center(child: Text('Нема омилени рецепти'))
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: favService.favorites.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
              ),
              itemBuilder: (ctx, index) {
                final meal = favService.favorites[index];
                return MealCard(
                  meal: meal,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealDetailScreen(id: meal.id),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
