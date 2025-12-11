import 'dart:convert';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import '../main.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();

    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (NotificationResponse resp) async {
        final payload = resp.payload;
        print("NOTIFICATION CLICKED! Payload: $payload");

        // Навигација на екран кога е кликната нотификација
        if (payload != null) {
          navigatorKey.currentState?.pushNamed(
            '/recipeDetails', // пример route, постави го твојот
            arguments: payload,
          );
        }
      },
    );

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();

    final iosPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    tz.initializeTimeZones();

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'meals_channel',
      'Meals',
      description: 'Daily meal notifications',
      importance: Importance.max,
    );

    await androidPlugin?.createNotificationChannel(channel);
  }

  Future<Map<String, dynamic>?> fetchRandomRecipe() async {
    try {
      final url = Uri.parse('https://www.themealdb.com/api/json/v1/1/random.php');
      final res = await http.get(url);

      if (res.statusCode == 200) {
        final j = jsonDecode(res.body);
        if (j['meals'] != null && j['meals'].isNotEmpty) {
          return j['meals'][0] as Map<String, dynamic>;
        }
      }
    } catch (e) {
      print("FETCH ERROR: $e");
    }
    return null;
  }

  Future<void> showImmediateRandomNotification() async {
    final meal = await fetchRandomRecipe();
    if (meal == null) {
      print("No meal fetched.");
      return;
    }

    final String title = meal['strMeal'] ?? 'Рецепт на денот';
    final String instructions = meal['strInstructions'] ?? '';
    final String body = instructions.split('.').first + '.';
    final int id = int.tryParse(meal['idMeal'] ?? '0') ?? 0;

    await _plugin.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'meals_channel',
          'Meals',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: meal['idMeal'],
    );
  }

  Future<void> scheduleDailyRandomNotification({
    required int hour,
    required int minute,
  }) async {
    final meal = await fetchRandomRecipe();
    if (meal == null) return;

    final String title = meal['strMeal'] ?? 'Рецепт на денот';
    final String instructions = meal['strInstructions'] ?? '';
    final String body = instructions.split('.').first + '.';
    final int id = int.tryParse(meal['idMeal'] ?? '0') ?? 0;

    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'meals_channel',
          'Meals',
          channelDescription: 'Daily meal notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidAllowWhileIdle: true,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: meal['idMeal'],
    );
  }
}
