import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal.dart';

class FavoritesService with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<Meal> _favorites = [];
  List<Meal> get favorites => _favorites;

  FavoritesService() {
    _listenToFavorites();
  }

  void _listenToFavorites() {
    _db.collection('favorites').snapshots().listen(
      (snapshot) {
        _favorites = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return Meal.fromJson(data);
        }).toList();
        notifyListeners();
      },
      onError: (error) {
        debugPrint('Error loading favorites: $error');
      },
    );
  }

  Future<void> addFavorite(Meal meal) async {
    await _db.collection('favorites').doc(meal.id).set(meal.toJson());
  }

  Future<void> removeFavorite(String mealId) async {
    await _db.collection('favorites').doc(mealId).delete();
  }

  Future<bool> isFavorite(String mealId) async {
    final doc = await _db.collection('favorites').doc(mealId).get();
    return doc.exists;
  }
}
