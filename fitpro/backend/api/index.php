<?php

declare(strict_types=1);

require_once __DIR__ . '/config/database.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

try {
    $db = getDatabaseConnection();
    routeRequest($db);
} catch (Throwable $exception) {
    jsonResponse(
        500,
        [
            'success' => false,
            'message' => $exception->getMessage(),
        ]
    );
}

function routeRequest(PDO $db): void
{
    $method = $_SERVER['REQUEST_METHOD'];
    $route = getRoutePath();
    $body = getJsonBody();

    if ($method === 'GET' && $route === '/health') {
        jsonResponse(
            200,
            [
                'success' => true,
                'message' => 'Fitpro API is running',
            ]
        );
    }

    if ($method === 'POST' && $route === '/auth/signup') {
        handleSignup($db, $body);
    }

    if ($method === 'POST' && $route === '/auth/login') {
        handleLogin($db, $body);
    }

    if ($method === 'POST' && $route === '/auth/forgot-password') {
        handleForgotPassword($db, $body);
    }

    if ($method === 'GET' && $route === '/profile') {
        $user = requireAuth($db);
        jsonResponse(200, ['success' => true, 'data' => sanitizeUser($user)]);
    }

    if ($method === 'PUT' && $route === '/profile') {
        $user = requireAuth($db);
        handleProfileUpdate($db, $user, $body);
    }

    if ($method === 'GET' && $route === '/workouts') {
        $user = requireAuth($db);
        handleGetWorkouts($db, $user);
    }

    if ($method === 'POST' && $route === '/workouts/sync') {
        $user = requireAuth($db);
        handleSyncWorkouts($db, $user, $body);
    }

    if ($method === 'GET' && $route === '/workout-sessions') {
        $user = requireAuth($db);
        handleGetWorkoutSessions($db, $user);
    }

    if ($method === 'POST' && $route === '/workout-sessions') {
        $user = requireAuth($db);
        handleSaveWorkoutSession($db, $user, $body);
    }

    if ($method === 'GET' && $route === '/meals') {
        $user = requireAuth($db);
        handleGetMeals($db, $user);
    }

    if ($method === 'POST' && $route === '/meals') {
        $user = requireAuth($db);
        handleSaveMeal($db, $user, $body);
    }

    if ($method === 'DELETE' && preg_match('#^/meals/([^/]+)$#', $route, $matches) === 1) {
        $user = requireAuth($db);
        handleDeleteMeal($db, $user, $matches[1]);
    }

    if ($method === 'GET' && $route === '/dashboard') {
        $user = requireAuth($db);
        handleDashboard($db, $user);
    }

    jsonResponse(404, ['success' => false, 'message' => 'Route not found']);
}

function getRoutePath(): string
{
    $requestPath = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?? '/';
    $scriptDirectory = str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? ''));

    if ($scriptDirectory !== '/' && str_starts_with($requestPath, $scriptDirectory)) {
        $requestPath = substr($requestPath, strlen($scriptDirectory));
    }

    $normalizedPath = '/' . trim($requestPath, '/');
    return $normalizedPath === '/' ? '/health' : $normalizedPath;
}

function getJsonBody(): array
{
    $rawBody = file_get_contents('php://input');
    if ($rawBody === false || trim($rawBody) === '') {
        return [];
    }

    $decodedBody = json_decode($rawBody, true);
    return is_array($decodedBody) ? $decodedBody : [];
}

function jsonResponse(int $statusCode, array $payload): void
{
    http_response_code($statusCode);
    echo json_encode($payload);
    exit;
}

function generateUuid(): string
{
    $bytes = random_bytes(16);
    $bytes[6] = chr((ord($bytes[6]) & 0x0f) | 0x40);
    $bytes[8] = chr((ord($bytes[8]) & 0x3f) | 0x80);

    return vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex($bytes), 4));
}

function generateAuthToken(): string
{
    return bin2hex(random_bytes(32));
}

function sanitizeUser(array $user): array
{
    return [
        'id' => $user['id'],
        'name' => $user['name'],
        'email' => $user['email'],
        'weight' => (float) $user['weight'],
        'height' => (float) $user['height'],
        'age' => (int) $user['age'],
        'fitness_goal' => $user['fitness_goal'],
        'daily_calorie_target' => (int) $user['daily_calorie_target'],
        'created_at' => $user['created_at'],
    ];
}

function getBearerToken(): ?string
{
    $headers = function_exists('getallheaders') ? getallheaders() : [];
    $authorizationHeader = $headers['Authorization'] ?? $headers['authorization'] ?? '';

    if (!$authorizationHeader && isset($_SERVER['HTTP_AUTHORIZATION'])) {
        $authorizationHeader = $_SERVER['HTTP_AUTHORIZATION'];
    }

    if (preg_match('/Bearer\s+(.*)$/i', $authorizationHeader, $matches) !== 1) {
        return null;
    }

    return trim($matches[1]);
}

function requireAuth(PDO $db): array
{
    $token = getBearerToken();
    if (!$token) {
        jsonResponse(401, ['success' => false, 'message' => 'Missing auth token']);
    }

    $statement = $db->prepare('SELECT * FROM users WHERE auth_token = :token LIMIT 1');
    $statement->execute(['token' => $token]);
    $user = $statement->fetch();

    if (!$user) {
        jsonResponse(401, ['success' => false, 'message' => 'Invalid auth token']);
    }

    return $user;
}

function handleSignup(PDO $db, array $body): void
{
    $name = trim((string) ($body['name'] ?? ''));
    $email = trim((string) ($body['email'] ?? ''));
    $password = (string) ($body['password'] ?? '');

    if ($name === '' || $email === '' || $password === '') {
        jsonResponse(422, ['success' => false, 'message' => 'Name, email and password are required']);
    }

    $existingUser = $db->prepare('SELECT id FROM users WHERE email = :email LIMIT 1');
    $existingUser->execute(['email' => $email]);
    if ($existingUser->fetch()) {
        jsonResponse(409, ['success' => false, 'message' => 'Email is already registered']);
    }

    $userId = generateUuid();
    $token = generateAuthToken();
    $timestamp = gmdate('Y-m-d H:i:s');

    $statement = $db->prepare(
        'INSERT INTO users (
            id, name, email, password_hash, weight, height, age,
            fitness_goal, daily_calorie_target, auth_token, created_at, updated_at
        ) VALUES (
            :id, :name, :email, :password_hash, :weight, :height, :age,
            :fitness_goal, :daily_calorie_target, :auth_token, :created_at, :updated_at
        )'
    );

    $statement->execute([
        'id' => $userId,
        'name' => $name,
        'email' => $email,
        'password_hash' => password_hash($password, PASSWORD_DEFAULT),
        'weight' => 0,
        'height' => 0,
        'age' => 0,
        'fitness_goal' => 'Get Fit',
        'daily_calorie_target' => 2000,
        'auth_token' => $token,
        'created_at' => $timestamp,
        'updated_at' => $timestamp,
    ]);

    $statement = $db->prepare('SELECT * FROM users WHERE id = :id LIMIT 1');
    $statement->execute(['id' => $userId]);
    $user = $statement->fetch();

    jsonResponse(
        201,
        [
            'success' => true,
            'message' => 'Signup successful',
            'data' => [
                'token' => $token,
                'user' => sanitizeUser($user ?: []),
            ],
        ]
    );
}

function handleLogin(PDO $db, array $body): void
{
    $email = trim((string) ($body['email'] ?? ''));
    $password = (string) ($body['password'] ?? '');

    if ($email === '' || $password === '') {
        jsonResponse(422, ['success' => false, 'message' => 'Email and password are required']);
    }

    $statement = $db->prepare('SELECT * FROM users WHERE email = :email LIMIT 1');
    $statement->execute(['email' => $email]);
    $user = $statement->fetch();

    if (!$user || !password_verify($password, $user['password_hash'])) {
        jsonResponse(401, ['success' => false, 'message' => 'Invalid email or password']);
    }

    $token = generateAuthToken();
    $updateStatement = $db->prepare(
        'UPDATE users SET auth_token = :auth_token, updated_at = :updated_at WHERE id = :id'
    );
    $updateStatement->execute([
        'auth_token' => $token,
        'updated_at' => gmdate('Y-m-d H:i:s'),
        'id' => $user['id'],
    ]);

    $user['auth_token'] = $token;

    jsonResponse(
        200,
        [
            'success' => true,
            'message' => 'Login successful',
            'data' => [
                'token' => $token,
                'user' => sanitizeUser($user),
            ],
        ]
    );
}

function handleForgotPassword(PDO $db, array $body): void
{
    $email = trim((string) ($body['email'] ?? ''));
    if ($email === '') {
        jsonResponse(422, ['success' => false, 'message' => 'Email is required']);
    }

    $statement = $db->prepare('SELECT id FROM users WHERE email = :email LIMIT 1');
    $statement->execute(['email' => $email]);
    $userExists = (bool) $statement->fetch();

    jsonResponse(
        200,
        [
            'success' => true,
            'message' => $userExists
                ? 'Password reset request recorded. Connect an email service to send a real reset link.'
                : 'If that email exists, a reset request has been recorded.',
        ]
    );
}

function handleProfileUpdate(PDO $db, array $user, array $body): void
{
    $updatedUser = [
        'id' => $user['id'],
        'name' => trim((string) ($body['name'] ?? $user['name'])),
        'email' => trim((string) ($body['email'] ?? $user['email'])),
        'weight' => (float) ($body['weight'] ?? $user['weight']),
        'height' => (float) ($body['height'] ?? $user['height']),
        'age' => (int) ($body['age'] ?? $user['age']),
        'fitness_goal' => trim((string) ($body['fitness_goal'] ?? $user['fitness_goal'])),
        'daily_calorie_target' => (int) ($body['daily_calorie_target'] ?? $user['daily_calorie_target']),
    ];

    $statement = $db->prepare(
        'UPDATE users
         SET name = :name,
             email = :email,
             weight = :weight,
             height = :height,
             age = :age,
             fitness_goal = :fitness_goal,
             daily_calorie_target = :daily_calorie_target,
             updated_at = :updated_at
         WHERE id = :id'
    );

    $statement->execute([
        'id' => $updatedUser['id'],
        'name' => $updatedUser['name'],
        'email' => $updatedUser['email'],
        'weight' => $updatedUser['weight'],
        'height' => $updatedUser['height'],
        'age' => $updatedUser['age'],
        'fitness_goal' => $updatedUser['fitness_goal'],
        'daily_calorie_target' => $updatedUser['daily_calorie_target'],
        'updated_at' => gmdate('Y-m-d H:i:s'),
    ]);

    $fetchStatement = $db->prepare('SELECT * FROM users WHERE id = :id LIMIT 1');
    $fetchStatement->execute(['id' => $user['id']]);
    $savedUser = $fetchStatement->fetch();

    jsonResponse(
        200,
        [
            'success' => true,
            'message' => 'Profile updated successfully',
            'data' => sanitizeUser($savedUser ?: $updatedUser),
        ]
    );
}

function handleGetWorkouts(PDO $db, array $user): void
{
    // Keep user scoping tied to authenticated token and ignore mismatched query user_id.
    $requestedUserId = trim((string) ($_GET['user_id'] ?? ''));
    if ($requestedUserId !== '' && $requestedUserId !== (string) $user['id']) {
        $requestedUserId = (string) $user['id'];
    }

    $statement = $db->prepare(
        'SELECT id, name, description, duration, difficulty, image_url, exercises_json
         FROM workouts
         WHERE user_id = :user_id
         ORDER BY updated_at DESC'
    );
    $statement->execute(['user_id' => $user['id']]);
    $rows = $statement->fetchAll();

    $workouts = array_map(
        static function (array $row, string $userId): array {
            return [
                'id' => $row['id'],
                'user_id' => $userId,
                'name' => $row['name'],
                'description' => $row['description'],
                'duration' => (int) $row['duration'],
                'difficulty' => (int) $row['difficulty'],
                'image_url' => $row['image_url'],
                'exercises' => json_decode($row['exercises_json'], true) ?: [],
            ];
        },
        $rows,
        array_fill(0, count($rows), (string) $user['id'])
    );

    jsonResponse(200, ['success' => true, 'data' => $workouts]);
}

function handleSyncWorkouts(PDO $db, array $user, array $body): void
{
    $workouts = $body['workouts'] ?? [];
    if (!is_array($workouts)) {
        jsonResponse(422, ['success' => false, 'message' => 'workouts must be an array']);
    }

    $db->beginTransaction();

    try {
        $incomingIds = [];
        $timestamp = gmdate('Y-m-d H:i:s');

        $statement = $db->prepare(
            'INSERT INTO workouts (
                id, user_id, name, description, duration, difficulty,
                image_url, exercises_json, created_at, updated_at
            ) VALUES (
                :id, :user_id, :name, :description, :duration, :difficulty,
                :image_url, :exercises_json, :created_at, :updated_at
            )
            ON DUPLICATE KEY UPDATE
                name = VALUES(name),
                description = VALUES(description),
                duration = VALUES(duration),
                difficulty = VALUES(difficulty),
                image_url = VALUES(image_url),
                exercises_json = VALUES(exercises_json),
                updated_at = VALUES(updated_at)'
        );

        foreach ($workouts as $workout) {
            if (!is_array($workout)) {
                continue;
            }

            $id = (string) ($workout['id'] ?? generateUuid());
            $incomingIds[] = $id;

            $statement->execute([
                'id' => $id,
                'user_id' => $user['id'],
                'name' => trim((string) ($workout['name'] ?? 'Workout')),
                'description' => trim((string) ($workout['description'] ?? '')),
                'duration' => (int) ($workout['duration'] ?? 0),
                'difficulty' => (int) ($workout['difficulty'] ?? 1),
                'image_url' => trim((string) ($workout['image_url'] ?? '')),
                'exercises_json' => json_encode($workout['exercises'] ?? []),
                'created_at' => $timestamp,
                'updated_at' => $timestamp,
            ]);
        }

        if (count($incomingIds) === 0) {
            $deleteStatement = $db->prepare('DELETE FROM workouts WHERE user_id = :user_id');
            $deleteStatement->execute(['user_id' => $user['id']]);
        } else {
            $placeholders = implode(',', array_fill(0, count($incomingIds), '?'));
            $parameters = array_merge([$user['id']], $incomingIds);
            $deleteStatement = $db->prepare(
                "DELETE FROM workouts WHERE user_id = ? AND id NOT IN ($placeholders)"
            );
            $deleteStatement->execute($parameters);
        }

        $db->commit();
        jsonResponse(200, ['success' => true, 'message' => 'Workouts synced successfully']);
    } catch (Throwable $exception) {
        $db->rollBack();
        throw $exception;
    }
}

function handleGetWorkoutSessions(PDO $db, array $user): void
{
    // Keep user scoping tied to authenticated token and ignore mismatched query user_id.
    $requestedUserId = trim((string) ($_GET['user_id'] ?? ''));
    if ($requestedUserId !== '' && $requestedUserId !== (string) $user['id']) {
        $requestedUserId = (string) $user['id'];
    }

    $statement = $db->prepare(
        'SELECT id, workout_id, workout_name, start_time, end_time,
                duration_seconds, calories_burned, completed, exercise_sets_json
         FROM workout_sessions
         WHERE user_id = :user_id
         ORDER BY start_time DESC'
    );
    $statement->execute(['user_id' => $user['id']]);
    $rows = $statement->fetchAll();

    $sessions = array_map(
        static function (array $row, string $userId): array {
            return [
                'id' => $row['id'],
                'user_id' => $userId,
                'workout_id' => $row['workout_id'],
                'workout_name' => $row['workout_name'],
                'start_time' => $row['start_time'],
                'end_time' => $row['end_time'],
                'duration_seconds' => (int) $row['duration_seconds'],
                'calories_burned' => (int) $row['calories_burned'],
                'completed' => (bool) $row['completed'],
                'exercise_sets' => json_decode($row['exercise_sets_json'], true) ?: [],
            ];
        },
        $rows,
        array_fill(0, count($rows), (string) $user['id'])
    );

    jsonResponse(200, ['success' => true, 'data' => $sessions]);
}

function handleSaveWorkoutSession(PDO $db, array $user, array $body): void
{
    $statement = $db->prepare(
        'INSERT INTO workout_sessions (
            id, user_id, workout_id, workout_name, start_time, end_time,
            duration_seconds, calories_burned, completed, exercise_sets_json, created_at
        ) VALUES (
            :id, :user_id, :workout_id, :workout_name, :start_time, :end_time,
            :duration_seconds, :calories_burned, :completed, :exercise_sets_json, :created_at
        )
        ON DUPLICATE KEY UPDATE
            workout_name = VALUES(workout_name),
            start_time = VALUES(start_time),
            end_time = VALUES(end_time),
            duration_seconds = VALUES(duration_seconds),
            calories_burned = VALUES(calories_burned),
            completed = VALUES(completed),
            exercise_sets_json = VALUES(exercise_sets_json)'
    );

    $statement->execute([
        'id' => (string) ($body['id'] ?? generateUuid()),
        'user_id' => $user['id'],
        'workout_id' => (string) ($body['workout_id'] ?? ''),
        'workout_name' => trim((string) ($body['workout_name'] ?? 'Workout')),
        'start_time' => toMySqlDateTime((string) ($body['start_time'] ?? gmdate(DATE_ATOM))),
        'end_time' => isset($body['end_time']) && $body['end_time']
            ? toMySqlDateTime((string) $body['end_time'])
            : null,
        'duration_seconds' => (int) ($body['duration_seconds'] ?? 0),
        'calories_burned' => (int) ($body['calories_burned'] ?? 0),
        'completed' => !empty($body['completed']) ? 1 : 0,
        'exercise_sets_json' => json_encode($body['exercise_sets'] ?? []),
        'created_at' => gmdate('Y-m-d H:i:s'),
    ]);

    jsonResponse(201, ['success' => true, 'message' => 'Workout session saved successfully']);
}

function handleGetMeals(PDO $db, array $user): void
{
    // Keep user scoping tied to authenticated token and ignore mismatched query user_id.
    $requestedUserId = trim((string) ($_GET['user_id'] ?? ''));
    if ($requestedUserId !== '' && $requestedUserId !== (string) $user['id']) {
        $requestedUserId = (string) $user['id'];
    }

    $sessionIds = [];
    $rawSessionIds = $_GET['session_ids'] ?? '';
    if (is_string($rawSessionIds) && trim($rawSessionIds) !== '') {
        $sessionIds = array_values(
            array_filter(
                array_map(
                    static fn (string $id): string => trim($id),
                    explode(',', $rawSessionIds)
                ),
                static fn (string $id): bool => $id !== ''
            )
        );
    }

    $sql = 'SELECT id, session_id, name, meal_type, calories, protein, carbs, fat, notes, consumed_at
         FROM meals
         WHERE user_id = :user_id';
    $parameters = ['user_id' => $user['id']];

    if (count($sessionIds) > 0) {
        $placeholders = [];
        foreach ($sessionIds as $index => $sessionId) {
            $key = 'session_id_' . $index;
            $placeholders[] = ':' . $key;
            $parameters[$key] = $sessionId;
        }
        $sql .= ' AND session_id IN (' . implode(',', $placeholders) . ')';
    }

    $sql .= ' ORDER BY consumed_at DESC';

    $statement = $db->prepare($sql);
    $statement->execute($parameters);
    $rows = $statement->fetchAll();

    $meals = array_map(
        static function (array $row): array {
            return [
                'id' => $row['id'],
                'session_id' => $row['session_id'],
                'name' => $row['name'],
                'meal_type' => $row['meal_type'],
                'calories' => (int) $row['calories'],
                'protein' => (float) $row['protein'],
                'carbs' => (float) $row['carbs'],
                'fat' => (float) $row['fat'],
                'notes' => $row['notes'],
                'consumed_at' => $row['consumed_at'],
            ];
        },
        $rows
    );

    jsonResponse(200, ['success' => true, 'data' => $meals]);
}

function handleSaveMeal(PDO $db, array $user, array $body): void
{
    $statement = $db->prepare(
        'INSERT INTO meals (
            id, user_id, session_id, name, meal_type, calories, protein, carbs, fat, notes, consumed_at, created_at
        ) VALUES (
            :id, :user_id, :session_id, :name, :meal_type, :calories, :protein, :carbs, :fat, :notes, :consumed_at, :created_at
        )
        ON DUPLICATE KEY UPDATE
            session_id = VALUES(session_id),
            name = VALUES(name),
            meal_type = VALUES(meal_type),
            calories = VALUES(calories),
            protein = VALUES(protein),
            carbs = VALUES(carbs),
            fat = VALUES(fat),
            notes = VALUES(notes),
            consumed_at = VALUES(consumed_at)'
    );

    $statement->execute([
        'id' => (string) ($body['id'] ?? generateUuid()),
        'user_id' => $user['id'],
        'session_id' => isset($body['session_id']) && trim((string) $body['session_id']) !== ''
            ? trim((string) $body['session_id'])
            : null,
        'name' => trim((string) ($body['name'] ?? 'Meal')),
        'meal_type' => trim((string) ($body['meal_type'] ?? 'meal')),
        'calories' => (int) ($body['calories'] ?? 0),
        'protein' => (float) ($body['protein'] ?? 0),
        'carbs' => (float) ($body['carbs'] ?? 0),
        'fat' => (float) ($body['fat'] ?? 0),
        'notes' => trim((string) ($body['notes'] ?? '')),
        'consumed_at' => toMySqlDateTime((string) ($body['consumed_at'] ?? gmdate(DATE_ATOM))),
        'created_at' => gmdate('Y-m-d H:i:s'),
    ]);

    jsonResponse(201, ['success' => true, 'message' => 'Meal saved successfully']);
}

function handleDeleteMeal(PDO $db, array $user, string $mealId): void
{
    $statement = $db->prepare(
        'DELETE FROM meals WHERE id = :id AND user_id = :user_id'
    );
    $statement->execute([
        'id' => $mealId,
        'user_id' => $user['id'],
    ]);

    jsonResponse(200, ['success' => true, 'message' => 'Meal deleted successfully']);
}

function handleDashboard(PDO $db, array $user): void
{
    $summary = [
        'total_workouts' => 0,
        'total_calories_burned' => 0,
        'today_meal_calories' => 0,
        'meal_count' => 0,
    ];

    $workoutSummary = $db->prepare(
        'SELECT COUNT(*) AS total_workouts, COALESCE(SUM(calories_burned), 0) AS total_calories_burned
         FROM workout_sessions
         WHERE user_id = :user_id AND completed = 1'
    );
    $workoutSummary->execute(['user_id' => $user['id']]);
    $workoutRow = $workoutSummary->fetch() ?: [];

    $mealSummary = $db->prepare(
        'SELECT COUNT(*) AS meal_count, COALESCE(SUM(calories), 0) AS today_meal_calories
         FROM meals
         WHERE user_id = :user_id AND DATE(consumed_at) = UTC_DATE()'
    );
    $mealSummary->execute(['user_id' => $user['id']]);
    $mealRow = $mealSummary->fetch() ?: [];

    $summary['total_workouts'] = (int) ($workoutRow['total_workouts'] ?? 0);
    $summary['total_calories_burned'] = (int) ($workoutRow['total_calories_burned'] ?? 0);
    $summary['meal_count'] = (int) ($mealRow['meal_count'] ?? 0);
    $summary['today_meal_calories'] = (int) ($mealRow['today_meal_calories'] ?? 0);

    jsonResponse(200, ['success' => true, 'data' => $summary]);
}

function toMySqlDateTime(string $value): string
{
    try {
        return (new DateTimeImmutable($value))->format('Y-m-d H:i:s');
    } catch (Throwable $exception) {
        return gmdate('Y-m-d H:i:s');
    }
}
