<?php

require __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(['success' => false, 'message' => 'Method not allowed'], 405);
}

$data = readJson();
$username = requireField($data, 'username');
$password = requireField($data, 'password');

if (strlen($password) < 4) {
    respond([
        'success' => false,
        'message' => 'Password must be at least 4 characters.',
    ], 422);
}

$pdo = getConnection();
$existing = $pdo->prepare('SELECT id FROM users WHERE username = ? LIMIT 1');
$existing->execute([$username]);

if ($existing->fetch()) {
    respond([
        'success' => false,
        'message' => 'Username already exists.',
    ], 409);
}

$hashedPassword = password_hash($password, PASSWORD_DEFAULT);
$insert = $pdo->prepare(
    'INSERT INTO users (username, password_hash, created_at) VALUES (?, ?, NOW())'
);
$insert->execute([$username, $hashedPassword]);

$userId = (int)$pdo->lastInsertId();
ensureUserAccountSetup($pdo, $userId);
awardPoints($pdo, $userId, 'register', 50, 'Account registration bonus');

respond([
    'success' => true,
    'message' => 'Registration successful.',
    'user' => [
        'id' => $userId,
        'username' => $username,
    ],
], 201);
