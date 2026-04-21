## Fitpro MySQL Backend

This backend uses `PHP + PDO + MySQL` and is designed for the Flutter app in this repo.

### Folder layout

- `backend/database/schema.sql`: MySQL tables
- `backend/api/config/database.php`: database connection
- `backend/api/index.php`: REST API entry point
- `backend/api/.htaccess`: Apache rewrite rules

### 1. Create the database

Run the SQL in [schema.sql](/d:/flutter%20projects/flutter_application_1/fitpro_flutter/fitpro/backend/database/schema.sql).

### 2. Configure PHP database access

Update [database.php](/d:/flutter%20projects/flutter_application_1/fitpro_flutter/fitpro/backend/api/config/database.php) or set these environment variables:

- `FITPRO_DB_HOST`
- `FITPRO_DB_PORT`
- `FITPRO_DB_NAME`
- `FITPRO_DB_USER`
- `FITPRO_DB_PASS`

### 3. Host the API

Place the `backend/api` folder under Apache or XAMPP so it resolves like:

```text
http://localhost/fitpro/backend/api
```

### 4. Point Flutter to the API

The app reads the API URL from `--dart-define`.

Example:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2/fitpro/backend/api
```

Use:

- `http://localhost/...` for Flutter Web on the same machine
- `http://10.0.2.2/...` for Android emulator
- your PC LAN IP for a physical phone

### Available endpoints

- `POST /auth/signup`
- `POST /auth/login`
- `POST /auth/forgot-password`
- `GET /profile`
- `PUT /profile`
- `GET /workouts`
- `POST /workouts/sync`
- `GET /workout-sessions`
- `POST /workout-sessions`
- `GET /meals`
- `POST /meals`
- `GET /dashboard`
- `GET /health`

### Notes

- This is a solid starter backend for development and learning.
- For production, move secrets to environment variables, tighten CORS, use HTTPS, and replace token storage with a more robust auth system.
