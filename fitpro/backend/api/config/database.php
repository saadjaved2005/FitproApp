<?php

declare(strict_types=1);

function getDatabaseConnection(): PDO
{
    $host = getenv('FITPRO_DB_HOST') ?: '127.0.0.1';
    $port = getenv('FITPRO_DB_PORT') ?: '3306';
    $database = getenv('FITPRO_DB_NAME') ?: 'fitpro_db';
    $username = getenv('FITPRO_DB_USER') ?: 'root';
$password = getenv('FITPRO_DB_PASS') ?: '1234';

    $dsn = sprintf(
        'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
        $host,
        $port,
        $database
    );

    return new PDO(
        $dsn,
        $username,
        $password,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]
    );
}
