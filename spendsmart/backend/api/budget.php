<?php

require __DIR__ . '/config.php';

$pdo = getConnection();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $userId = (int)($_GET['user_id'] ?? 0);
    $monthKey = trim((string)($_GET['month_key'] ?? date('Y-m')));

    if ($userId <= 0) {
        respond(['success' => false, 'message' => 'Invalid user_id'], 422);
    }

    $query = $pdo->prepare(
        'SELECT id, month_key, budget_amount
         FROM budgets
         WHERE user_id = ? AND month_key = ?
         LIMIT 1'
    );
    $query->execute([$userId, $monthKey]);
    $budget = $query->fetch();

    respond([
        'success' => true,
        'budget' => $budget ? [
            'id' => (int)$budget['id'],
            'month_key' => $budget['month_key'],
            'budget_amount' => (float)$budget['budget_amount'],
        ] : null,
    ]);
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(['success' => false, 'message' => 'Method not allowed'], 405);
}

$data = readJson();
$userId = (int)($data['user_id'] ?? 0);
$monthKey = requireField($data, 'month_key');
$budgetAmount = (float)($data['budget_amount'] ?? 0);

if ($userId <= 0) {
    respond(['success' => false, 'message' => 'Invalid user_id'], 422);
}

if ($budgetAmount <= 0) {
    respond(['success' => false, 'message' => 'Budget must be greater than 0'], 422);
}

$upsert = $pdo->prepare(
    'INSERT INTO budgets (user_id, month_key, budget_amount, updated_at)
     VALUES (?, ?, ?, NOW())
     ON DUPLICATE KEY UPDATE budget_amount = VALUES(budget_amount), updated_at = NOW()'
);
$upsert->execute([$userId, $monthKey, $budgetAmount]);
awardPoints($pdo, $userId, 'budget_set', 25, 'Monthly budget configured');

respond([
    'success' => true,
    'message' => 'Budget saved successfully. You earned 25 points.',
]);
