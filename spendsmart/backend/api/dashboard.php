<?php

require __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    respond(['success' => false, 'message' => 'Method not allowed'], 405);
}

$userId = (int)($_GET['user_id'] ?? 0);
$monthKey = trim((string)($_GET['month_key'] ?? date('Y-m')));

if ($userId <= 0) {
    respond(['success' => false, 'message' => 'Invalid user_id'], 422);
}

$monthStart = "{$monthKey}-01";
$monthEnd = date('Y-m-t', strtotime($monthStart));
$recentExpenseStart = date('Y-m-d', strtotime('-2 days'));

$pdo = getConnection();
ensureUserAccountSetup($pdo, $userId);

$totals = $pdo->prepare(
    'SELECT
        COALESCE(SUM(CASE WHEN type = "income" THEN amount ELSE 0 END), 0) AS total_income,
        COALESCE(SUM(CASE WHEN type = "expense" THEN amount ELSE 0 END), 0) AS total_expense
     FROM transactions
     WHERE user_id = ? AND transaction_date BETWEEN ? AND ?'
);
$totals->execute([$userId, $monthStart, $monthEnd]);
$summary = $totals->fetch();

$budgetQuery = $pdo->prepare(
    'SELECT budget_amount FROM budgets WHERE user_id = ? AND month_key = ? LIMIT 1'
);
$budgetQuery->execute([$userId, $monthKey]);
$budgetRow = $budgetQuery->fetch();

$recentExpenseCountQuery = $pdo->prepare(
    'SELECT COUNT(*) AS expense_count
     FROM transactions
     WHERE user_id = ? AND type = "expense" AND transaction_date BETWEEN ? AND CURDATE()'
);
$recentExpenseCountQuery->execute([$userId, $recentExpenseStart]);

$budgetAmount = $budgetRow ? (float)$budgetRow['budget_amount'] : 0.0;
$totalIncome = (float)$summary['total_income'];
$totalExpense = (float)$summary['total_expense'];
$balance = $totalIncome - $totalExpense;
$isExceeded = $budgetAmount > 0 && $totalExpense > $budgetAmount;
$recentExpenseCount = (int)($recentExpenseCountQuery->fetch()['expense_count'] ?? 0);

$violations = syncExplainableViolations($pdo, $userId, $monthKey, $budgetAmount, $totalExpense);
$points = getUserPointSummary($pdo, $userId);
$unlockedBadges = buildUnlockedBadges([
    'total_points' => $points['total_points'],
    'budget' => $budgetAmount,
    'budget_exceeded' => $isExceeded,
    'income' => $totalIncome,
    'expense' => $totalExpense,
    'recent_expense_count' => $recentExpenseCount,
]);

$transactions = $pdo->prepare(
    'SELECT id, type, amount, category, source, description, transaction_date
     FROM transactions
     WHERE user_id = ?
     ORDER BY transaction_date DESC, id DESC
     LIMIT 10'
);
$transactions->execute([$userId]);

respond([
    'success' => true,
    'summary' => [
        'month_key' => $monthKey,
        'income' => $totalIncome,
        'expense' => $totalExpense,
        'balance' => $balance,
        'budget' => $budgetAmount,
        'budget_exceeded' => $isExceeded,
        'warning' => $isExceeded
            ? 'Budget exceeded. Review the violation cards below for why it happened and what to do next.'
            : 'Budget is under control. Keep tracking consistently to earn more points.',
        'total_points' => $points['total_points'],
        'spent_points' => $points['spent_points'],
        'available_points' => $points['available_points'],
        'unlocked_badges' => $unlockedBadges,
    ],
    'recent_transactions' => $transactions->fetchAll(),
    'violations' => $violations,
    'rewards' => fetchRewardCatalog($pdo, $userId),
    'reward_claims' => fetchRewardClaims($pdo, $userId),
]);
