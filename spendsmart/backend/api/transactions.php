<?php

require __DIR__ . '/config.php';

$pdo = getConnection();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $userId = (int)($_GET['user_id'] ?? 0);
    if ($userId <= 0) {
        respond(['success' => false, 'message' => 'Invalid user_id'], 422);
    }

    $query = $pdo->prepare(
        'SELECT id, type, amount, category, source, description, transaction_date
         FROM transactions
         WHERE user_id = ?
         ORDER BY transaction_date DESC, id DESC'
    );
    $query->execute([$userId]);

    respond([
        'success' => true,
        'transactions' => $query->fetchAll(),
    ]);
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(['success' => false, 'message' => 'Method not allowed'], 405);
}

$data = readJson();
$userId = (int)($data['user_id'] ?? 0);
$type = requireField($data, 'type');
$amount = (float)($data['amount'] ?? 0);
$transactionDate = requireField($data, 'transaction_date');
$category = trim((string)($data['category'] ?? ''));
$source = trim((string)($data['source'] ?? ''));
$description = trim((string)($data['description'] ?? ''));

if ($userId <= 0) {
    respond(['success' => false, 'message' => 'Invalid user_id'], 422);
}

if (!in_array($type, ['income', 'expense'], true)) {
    respond(['success' => false, 'message' => 'Invalid transaction type'], 422);
}

if ($amount <= 0) {
    respond(['success' => false, 'message' => 'Amount must be greater than 0'], 422);
}

$insert = $pdo->prepare(
    'INSERT INTO transactions
        (user_id, type, amount, category, source, description, transaction_date, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, NOW())'
);
$insert->execute([
    $userId,
    $type,
    $amount,
    $category !== '' ? $category : null,
    $source !== '' ? $source : null,
    $description !== '' ? $description : null,
    $transactionDate,
]);

$pointsAwarded = 10;
if (($type === 'expense' && $category !== '' && $description !== '') ||
    ($type === 'income' && $source !== '' && $description !== '')) {
    $pointsAwarded += 5;
}

awardPoints(
    $pdo,
    $userId,
    $type . '_entry',
    $pointsAwarded,
    ucfirst($type) . ' tracked with SpendSmart'
);

respond([
    'success' => true,
    'message' => ucfirst($type) . " saved successfully. You earned {$pointsAwarded} points.",
]);
