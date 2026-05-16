<?php

require __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(['success' => false, 'message' => 'Method not allowed'], 405);
}

$data = readJson();
$username = requireField($data, 'username');
$password = requireField($data, 'password');

$pdo = getConnection();
$query = $pdo->prepare(
    'SELECT id, username, password_hash FROM users WHERE username = ? LIMIT 1'
);
$query->execute([$username]);
$user = $query->fetch();

if (!$user || !password_verify($password, $user['password_hash'])) {
    respond([
        'success' => false,
        'message' => 'Invalid username or password.',
    ], 401);
}

respond([
    'success' => true,
    'message' => 'Login successful.',
    'user' => [
        'id' => (int)$user['id'],
        'username' => $user['username'],
    ],
]);
