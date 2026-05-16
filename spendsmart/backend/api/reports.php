<?php

require __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    respond(['success' => false, 'message' => 'Method not allowed'], 405);
}

$userId = (int)($_GET['user_id'] ?? 0);
$range = trim((string)($_GET['range'] ?? 'monthly'));

if ($userId <= 0) {
    respond(['success' => false, 'message' => 'Invalid user_id'], 422);
}

$today = date('Y-m-d');

switch ($range) {
    case 'daily':
        $startDate = $today;
        break;
    case 'weekly':
        $startDate = date('Y-m-d', strtotime('-6 days'));
        break;
    case 'monthly':
    default:
        $range = 'monthly';
        $startDate = date('Y-m-01');
        break;
}

$pdo = getConnection();
$query = $pdo->prepare(
    'SELECT
        COALESCE(SUM(CASE WHEN type = "income" THEN amount ELSE 0 END), 0) AS total_income,
        COALESCE(SUM(CASE WHEN type = "expense" THEN amount ELSE 0 END), 0) AS total_expense
     FROM transactions
     WHERE user_id = ? AND transaction_date BETWEEN ? AND ?'
);
$query->execute([$userId, $startDate, $today]);
$row = $query->fetch();

$income = (float)$row['total_income'];
$expense = (float)$row['total_expense'];

respond([
    'success' => true,
    'report' => [
        'range' => $range,
        'start_date' => $startDate,
        'end_date' => $today,
        'income' => $income,
        'expense' => $expense,
        'balance' => $income - $expense,
    ],
]);
