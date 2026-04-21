import 'dart:convert';
import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_cors_headers/shelf_cors_headers.dart';
import 'package:shelf_router/shelf_router.dart' as router;
import 'package:fitpro_backend/database.dart';
import 'package:fitpro_backend/repositories/meal_repository.dart';
import 'package:fitpro_backend/repositories/workout_repository.dart';
import 'package:fitpro_backend/repositories/workout_session_repository.dart';
import 'package:fitpro_backend/repositories/user_repository.dart';
import 'package:fitpro_backend/models/meal.dart' as meal_model;
import 'package:fitpro_backend/models/workout.dart' as workout_model;
import 'package:fitpro_backend/models/workout_session.dart' as session_model;
import 'package:fitpro_backend/models/user.dart' as user_model;

Future<void> main(List<String> args) async {
  print('📦 Initializing database connection...');
  final dbConnected = await Database.testConnection();
  if (!dbConnected) {
    print('❌ Failed to connect to MySQL database');
    exit(1);
  }
  print('✅ MySQL database connected successfully');

  print('🔄 Running database migrations...');
  await Database.migrate();
  print('✅ Database migrations completed');

  final app = _createApp();
  final handler = Pipeline().addMiddleware(corsHeaders()).addHandler(app);

  final server = await io.serve(handler, InternetAddress.anyIPv4, 8080);
  print('🚀 FitPro Backend Server running on http://${server.address.host}:${server.port}');
  print('Hit CTRL-C to stop');
}

late final MealRepository mealRepository;
late final WorkoutRepository workoutRepository;
late final WorkoutSessionRepository workoutSessionRepository;

int? _getUserIdFromToken(String? token) {
  if (token == null || token.isEmpty) return null;
  if (!token.startsWith('user_token_')) return null;
  final idStr = token.replaceFirst('user_token_', '').trim();
  return int.tryParse(idStr);
}

String _getTokenFromRequest(Request request) {
  final authHeader =
      request.headers['authorization'] ?? request.headers['Authorization'] ?? '';
  if (authHeader.toLowerCase().startsWith('bearer ')) {
    return authHeader.substring(7).trim();
  }
  return authHeader.trim();
}

Response _json(int status, Map<String, dynamic> body) {
  return Response(
    status,
    body: jsonEncode(body),
    headers: {'Content-Type': 'application/json'},
  );
}

router.Router _createApp() {
  mealRepository = MealRepository();
  workoutRepository = WorkoutRepository();
  workoutSessionRepository = WorkoutSessionRepository();

  final appRouter = router.Router();

  // Meals API
  appRouter.get('/api/meals', _getMeals);
  appRouter.post('/api/meals', _addMeal);
  appRouter.delete('/api/meals/<id>', _deleteMeal);

  // Workouts API
  appRouter.get('/api/workouts', _getWorkouts);
  appRouter.post('/api/workouts', _addWorkout);
  appRouter.post('/api/workouts/sync', _syncWorkouts);
  appRouter.delete('/api/workouts/<id>', _deleteWorkout);

  // Workout Sessions API
  appRouter.get('/api/workout-sessions', _getWorkoutSessions);
  appRouter.post('/api/workout-sessions', _recordWorkoutSession);

  // Auth API
  appRouter.post('/api/auth/login', _login);
  appRouter.post('/api/auth/signup', _register);

  // Health check
  appRouter.get('/health', (Request request) => Response.ok('OK'));

  return appRouter;
}

// AUTH
Future<Response> _login(Request request) async {
  try {
    final body = await request.readAsString();
    final data = jsonDecode(body) as Map<String, dynamic>;

    final email = data['email']?.toString().trim();
    final password = data['password']?.toString();

    if (email == null || email.isEmpty || password == null || password.isEmpty) {
      return _json(400, {'success': false, 'error': 'Email and password are required'});
    }

    final userRepo = UserRepository();
    final user = await userRepo.getUserByEmail(email);

    if (user == null || user.password != password) {
      return _json(401, {'success': false, 'error': 'Invalid email or password'});
    }

    final token = 'user_token_${user.id}';

    return _json(200, {
      'success': true,
      'data': {
        'token': token,
        'user': {
          'id': user.id.toString(),
          'name': user.name,
          'email': user.email,
          'weight': user.weight,
          'height': user.height,
          'age': user.age,
          'fitnessGoal': user.fitnessGoal,
        }
      }
    });
  } catch (e) {
    return _json(500, {'success': false, 'error': 'Server error: $e'});
  }
}

Future<Response> _register(Request request) async {
  try {
    final body = await request.readAsString();
    final data = jsonDecode(body) as Map<String, dynamic>;

    final name = data['name']?.toString().trim();
    final email = data['email']?.toString().trim();
    final password = data['password']?.toString();

    if (name == null || name.isEmpty || email == null || email.isEmpty || password == null || password.isEmpty) {
      return _json(400, {
        'success': false,
        'error': 'Name, email, and password are required',
      });
    }

    final userRepo = UserRepository();
    final existingUser = await userRepo.getUserByEmail(email);
    if (existingUser != null) {
      return _json(409, {'success': false, 'error': 'Email already registered'});
    }

    final newUser = user_model.User(
      name: name,
      email: email,
      password: password,
      weight: (data['weight'] as num?)?.toDouble() ?? 0.0,
      height: (data['height'] as num?)?.toDouble() ?? 0.0,
      age: (data['age'] as num?)?.toInt() ?? 0,
      fitnessGoal: data['fitnessGoal']?.toString() ?? '',
      dailyCalorieTarget: (data['dailyCalorieTarget'] as num?)?.toInt() ?? 2000,
    );

    final userId = await userRepo.createUser(newUser);
    if (userId == null) {
      return _json(500, {'success': false, 'error': 'Failed to create user'});
    }

    final token = 'user_token_$userId';

    return _json(200, {
      'success': true,
      'data': {
        'token': token,
        'user': {
          'id': userId.toString(),
          'name': name,
          'email': email,
          'weight': newUser.weight,
          'height': newUser.height,
          'age': newUser.age,
          'fitnessGoal': newUser.fitnessGoal,
        }
      }
    });
  } catch (e) {
    return _json(500, {'success': false, 'error': 'Server error: $e'});
  }
}

// MEALS
Future<Response> _getMeals(Request request) async {
  try {
    final userId = _getUserIdFromToken(_getTokenFromRequest(request));
    if (userId == null) {
      return _json(401, {'success': false, 'error': 'Invalid or missing user ID'});
    }

    final meals = await mealRepository.getMealsByUser(userId);
    final mealJsonList = meals.map((m) {
      return {
        'id': m.id,
        'name': m.name,
        'meal_type': m.mealType,
        'calories': m.calories,
        'protein': m.protein,
        'carbs': m.carbs,
        'fat': m.fat,
        'notes': m.notes,
        'consumed_at': m.consumedAt.toIso8601String(),
      };
    }).toList();

    return _json(200, {'success': true, 'data': mealJsonList});
  } catch (e) {
    return _json(500, {'success': false, 'error': e.toString()});
  }
}

Future<Response> _addMeal(Request request) async {
  try {
    final userId = _getUserIdFromToken(_getTokenFromRequest(request));
    if (userId == null) {
      return _json(401, {'success': false, 'error': 'Invalid or missing user ID'});
    }

    final body = await request.readAsString();
    final data = jsonDecode(body) as Map<String, dynamic>;

    final consumedAtRaw = data['consumed_at']?.toString();
    final consumedAt = consumedAtRaw != null
        ? (DateTime.tryParse(consumedAtRaw) ?? DateTime.now())
        : DateTime.now();

    final meal = meal_model.Meal(
      userId: userId,
      name: data['name']?.toString() ?? 'Meal',
      mealType: data['meal_type']?.toString() ?? 'meal',
      calories: (data['calories'] as num?)?.toInt() ?? 0,
      protein: (data['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (data['carbs'] as num?)?.toDouble() ?? 0.0,
      fat: (data['fat'] as num?)?.toDouble() ?? 0.0,
      notes: data['notes']?.toString() ?? '',
      consumedAt: consumedAt,
    );

    final mealId = await mealRepository.createOrUpdateByFingerprint(meal);

    return _json(200, {
      'success': true,
      'message': 'Meal added',
      'data': {
        'id': mealId,
        'name': meal.name,
        'meal_type': meal.mealType,
        'calories': meal.calories,
        'protein': meal.protein,
        'carbs': meal.carbs,
        'fat': meal.fat,
        'notes': meal.notes,
        'consumed_at': meal.consumedAt.toIso8601String(),
      },
    });
  } catch (e) {
    return _json(500, {'success': false, 'error': e.toString()});
  }
}

Future<Response> _deleteMeal(Request request, String id) async {
  try {
    final userId = _getUserIdFromToken(_getTokenFromRequest(request));
    if (userId == null) {
      return _json(401, {'success': false, 'error': 'Invalid or missing user ID'});
    }

    final mealId = int.tryParse(id);
    if (mealId == null) {
      return _json(400, {'success': false, 'error': 'Invalid meal ID'});
    }

    final meal = await mealRepository.getMealByIdForUser(mealId, userId);
    if (meal == null) {
      return _json(404, {'success': false, 'error': 'Meal not found'});
    }

    await mealRepository.deleteMealForUser(mealId, userId);

    return _json(200, {'success': true, 'message': 'Meal deleted'});
  } catch (e) {
    return _json(500, {'success': false, 'error': e.toString()});
  }
}

// WORKOUTS
Future<Response> _getWorkouts(Request request) async {
  try {
    final userId = _getUserIdFromToken(_getTokenFromRequest(request));
    if (userId == null) {
      return _json(401, {'success': false, 'error': 'Invalid or missing user ID'});
    }

    final workouts = await workoutRepository.getWorkoutsByUser(userId);
    final workoutJsonList = workouts.map((w) {
      return {
        'id': w.id,
        'name': w.name,
        'description': w.description,
        'duration': w.duration,
        'difficulty': w.difficulty,
        'image_url': w.imageUrl ?? '',
        'exercises': [],
      };
    }).toList();

    return _json(200, {'success': true, 'data': workoutJsonList});
  } catch (e) {
    return _json(500, {'success': false, 'error': e.toString()});
  }
}

Future<Response> _addWorkout(Request request) async {
  try {
    final userId = _getUserIdFromToken(_getTokenFromRequest(request));
    if (userId == null) {
      return _json(401, {'success': false, 'error': 'Invalid or missing user ID'});
    }

    final body = await request.readAsString();
    final data = jsonDecode(body) as Map<String, dynamic>;

    final workout = workout_model.Workout(
      userId: userId,
      name: data['name']?.toString() ?? 'Workout',
      description: data['description']?.toString() ?? '',
      duration: (data['duration'] as num?)?.toInt() ?? 0,
      difficulty: (data['difficulty'] as num?)?.toInt() ?? 1,
      imageUrl: data['image_url']?.toString(),
      category: data['category']?.toString() ?? 'General',
    );

    final workoutId = await workoutRepository.createOrUpdateByFingerprint(workout);

    return _json(200, {
      'success': true,
      'message': 'Workout added',
      'data': {
        'id': workoutId,
        'name': workout.name,
        'description': workout.description,
        'duration': workout.duration,
        'difficulty': workout.difficulty,
        'image_url': workout.imageUrl ?? '',
        'exercises': [],
      },
    });
  } catch (e) {
    return _json(500, {'success': false, 'error': e.toString()});
  }
}

Future<Response> _syncWorkouts(Request request) async {
  try {
    final userId = _getUserIdFromToken(_getTokenFromRequest(request));
    if (userId == null) {
      return _json(401, {'success': false, 'error': 'Invalid or missing user ID'});
    }

    final body = await request.readAsString();
    final data = jsonDecode(body) as Map<String, dynamic>;
    final workoutsList = data['workouts'] as List? ?? const [];

    int successCount = 0;
    int errorCount = 0;

    for (final item in workoutsList) {
      try {
        final workoutData = Map<String, dynamic>.from(item as Map);

        final workout = workout_model.Workout(
          userId: userId,
          name: workoutData['name']?.toString() ?? 'Workout',
          description: workoutData['description']?.toString() ?? '',
          duration: (workoutData['duration'] as num?)?.toInt() ?? 0,
          difficulty: (workoutData['difficulty'] as num?)?.toInt() ?? 1,
          imageUrl: workoutData['image_url']?.toString(),
          category: workoutData['category']?.toString() ?? 'General',
        );

        final id = await workoutRepository.createOrUpdateByFingerprint(workout);
        if (id != null) {
          successCount++;
        } else {
          errorCount++;
        }
      } catch (_) {
        errorCount++;
      }
    }

    return _json(200, {
      'success': true,
      'message': 'Workouts synced',
      'processed': workoutsList.length,
      'ok': successCount,
      'failed': errorCount,
    });
  } catch (e) {
    return _json(500, {'success': false, 'error': e.toString()});
  }
}

Future<Response> _deleteWorkout(Request request, String id) async {
  try {
    final userId = _getUserIdFromToken(_getTokenFromRequest(request));
    if (userId == null) {
      return _json(401, {'success': false, 'error': 'Invalid or missing user ID'});
    }

    final workoutId = int.tryParse(id);
    if (workoutId == null) {
      return _json(400, {'success': false, 'error': 'Invalid workout ID'});
    }

    final workout = await workoutRepository.getWorkoutById(workoutId);
    if (workout == null || workout.userId != userId) {
      return _json(404, {'success': false, 'error': 'Workout not found'});
    }

    // If you added deleteWorkoutForUser in repository, replace with:
    // final ok = await workoutRepository.deleteWorkoutForUser(workoutId, userId);
    final ok = await workoutRepository.deleteWorkout(workoutId);

    if (!ok) {
      return _json(500, {'success': false, 'error': 'Failed to delete workout'});
    }

    return _json(200, {'success': true, 'message': 'Workout deleted'});
  } catch (e) {
    return _json(500, {'success': false, 'error': e.toString()});
  }
}

// WORKOUT SESSIONS
Future<Response> _getWorkoutSessions(Request request) async {
  try {
    final userId = _getUserIdFromToken(_getTokenFromRequest(request));
    if (userId == null) {
      return _json(401, {'success': false, 'error': 'Invalid or missing user ID'});
    }

    final sessions = await workoutSessionRepository.getSessionsByUser(userId);
    final sessionJsonList = sessions.map((s) {
      return {
        'id': s.id,
        'user_id': s.userId,
        'workout_id': s.workoutId,
        'workout_name': s.workoutName,
        'start_time': s.startTime.toIso8601String(),
        'end_time': s.endTime?.toIso8601String(),
        'duration_seconds': s.durationSeconds,
        'calories_burned': s.caloriesBurned,
        'completed': s.completed,
        'notes': s.notes,
      };
    }).toList();

    return _json(200, {'success': true, 'data': sessionJsonList});
  } catch (e) {
    return _json(500, {'success': false, 'error': e.toString()});
  }
}

Future<Response> _recordWorkoutSession(Request request) async {
  try {
    final userId = _getUserIdFromToken(_getTokenFromRequest(request));
    if (userId == null) {
      return _json(401, {'success': false, 'error': 'Invalid or missing user ID'});
    }

    final body = await request.readAsString();
    final data = jsonDecode(body) as Map<String, dynamic>;

    int? workoutId;
    final workoutIdRaw = data['workout_id'];
    if (workoutIdRaw is num) {
      workoutId = workoutIdRaw.toInt();
    } else if (workoutIdRaw is String) {
      workoutId = int.tryParse(workoutIdRaw);
    }

    final startRaw = data['start_time']?.toString();
    final endRaw = data['end_time']?.toString();

    final session = session_model.WorkoutSession(
      userId: userId,
      workoutId: workoutId,
      workoutName: data['workout_name']?.toString() ?? 'Workout',
      startTime: startRaw != null
          ? (DateTime.tryParse(startRaw) ?? DateTime.now())
          : DateTime.now(),
      endTime: endRaw != null ? DateTime.tryParse(endRaw) : null,
      durationSeconds: (data['duration_seconds'] as num?)?.toInt() ?? 0,
      caloriesBurned: (data['calories_burned'] as num?)?.toInt() ?? 0,
      completed: data['completed'] == true || data['completed'] == 1,
      notes: data['notes']?.toString(),
    );

    final sessionId =
        await workoutSessionRepository.createOrUpdateByFingerprint(session);

    return _json(200, {
      'success': true,
      'message': 'Workout session recorded',
      'data': {
        'id': sessionId,
        'user_id': session.userId,
        'workout_id': session.workoutId,
        'workout_name': session.workoutName,
        'start_time': session.startTime.toIso8601String(),
        'end_time': session.endTime?.toIso8601String(),
        'duration_seconds': session.durationSeconds,
        'calories_burned': session.caloriesBurned,
        'completed': session.completed,
        'notes': session.notes,
      },
    });
  } catch (e) {
    return _json(500, {'success': false, 'error': e.toString()});
  }
}