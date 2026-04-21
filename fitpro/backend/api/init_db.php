<?php
require_once __DIR__ . '/config/database.php';

// Modify for root access (no DB)
$host = getenv('FITPRO_DB_HOST') ?: '127.0.0.1';
$port = getenv('FITPRO_DB_PORT') ?: '3306';
$username = getenv('FITPRO_DB_USER') ?: 'root';
$password = '1234';  // Hardcoded for init

$dsn = \"mysql:host=$host;port=$port;charset=utf8mb4\";

try {
    $pdo = new PDO($dsn, $username, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    ]);
    
    // Create DB
    $pdo->exec(\"CREATE DATABASE IF NOT EXISTS fitpro_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;\");
    
    $dbDsn = \"mysql:host=$host;port=$port;dbname=fitpro_db;charset=utf8mb4\";
    $pdo = new PDO($dbDsn, $username, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
    
    // Run schema
    $schema = file_get_contents(__DIR__ . '/../database/schema.sql');
    $pdo->exec(\"USE fitpro_db;\");
    $pdo->exec($schema);

    // Backward-compatible migration for existing databases.
    $columnExists = (int) $pdo
        ->query("SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'fitpro_db' AND TABLE_NAME = 'meals' AND COLUMN_NAME = 'session_id'")
        ->fetchColumn();
    if ($columnExists === 0) {
        $pdo->exec("ALTER TABLE meals ADD COLUMN session_id VARCHAR(36) NULL AFTER user_id");
    }

    $indexExists = (int) $pdo
        ->query("SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = 'fitpro_db' AND TABLE_NAME = 'meals' AND INDEX_NAME = 'idx_meals_session_id'")
        ->fetchColumn();
    if ($indexExists === 0) {
        $pdo->exec("ALTER TABLE meals ADD INDEX idx_meals_session_id (session_id)");
    }
    
    echo \"✅ Database 'fitpro_db' created and schema imported successfully.\n\";
} catch (Exception $e) {
    echo \"❌ Error: \" . $e->getMessage() . \"\n\";
}
?>

