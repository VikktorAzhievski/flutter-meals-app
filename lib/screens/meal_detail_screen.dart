import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/meal_provider.dart';
import '../services/favorites_service.dart';
import '../models/meal_detail.dart';
import '../models/meal.dart';

class MealDetailScreen extends StatefulWidget {
  final String? id;

  const MealDetailScreen({super.key, this.id});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late MealProvider mealProvider;

  @override
  void initState() {
    super.initState();
    mealProvider = Provider.of<MealProvider>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mealId =
          widget.id ?? ModalRoute.of(context)!.settings.arguments as String;
      mealProvider.loadMealDetail(mealId);
    });
  }

  Future<void> _launchYoutube(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch YouTube')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final meal = context.watch<MealProvider>().selectedMeal;
    final favService = context.watch<FavoritesService>();

    final isFav = meal != null && favService.favorites.any((m) => m.id == meal.id);

    if (mealProvider.loadingDetail) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (meal == null) {
      return const Scaffold(
        body: Center(child: Text('No meal selected')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF4E5),
      appBar: AppBar(
        title: Text(meal.name),
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            onPressed: () async {
              if (isFav) {
                await favService.removeFavorite(meal.id);
              } else {
                await favService.addFavorite(
                  Meal(
                    id: meal.id,
                    name: meal.name,
                    thumbnail: meal.thumbnail,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (meal.thumbnail.isNotEmpty)
              Image.network(
                meal.thumbnail,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            const SizedBox(height: 12),
            Text(meal.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Category: ${meal.category} • Area: ${meal.area}'),
            const SizedBox(height: 12),
            Text('Ingredients:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...meal.ingredients.entries.map(
              (e) => Text('${e.key} — ${e.value}'),
            ),
            const SizedBox(height: 12),
            Text('Instructions:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(meal.instructions),
            const SizedBox(height: 12),
            if (meal.youtube != null && meal.youtube!.isNotEmpty)
              ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: const Text('Watch on YouTube'),
                onPressed: () => _launchYoutube(meal.youtube!),
              ),
          ],
        ),
      ),
    );
  }
}
