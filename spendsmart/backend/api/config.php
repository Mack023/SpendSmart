<?php

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

$requestMethod = $_SERVER['REQUEST_METHOD'] ?? 'GET';
if ($requestMethod === 'OPTIONS') {
    http_response_code(200);
    exit();
}

$dbName = 'spendsmart_db';
$dbUser = 'root';
$dbPassword = '';

function getConnection(): PDO
{
    global $dbName, $dbUser, $dbPassword;

    static $pdo = null;

    if ($pdo instanceof PDO) {
        return $pdo;
    }

    $hosts = ['localhost', '127.0.0.1'];
    $lastError = null;

    foreach ($hosts as $host) {
        try {
            $serverPdo = new PDO(
                "mysql:host={$host};charset=utf8mb4",
                $dbUser,
                $dbPassword,
                [
                    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                ]
            );

            ensureDatabaseSetup($serverPdo, $dbName);

            $pdo = new PDO(
                "mysql:host={$host};dbname={$dbName};charset=utf8mb4",
                $dbUser,
                $dbPassword,
                [
                    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                ]
            );

            return $pdo;
        } catch (PDOException $exception) {
            $lastError = $exception;
        }
    }

    $message = $lastError ? $lastError->getMessage() : 'Unknown database error.';

    if (stripos($message, 'Access denied') !== false) {
        respond([
            'success' => false,
            'message' => 'MySQL rejected the XAMPP username/password in config.php. Update the root password there, then try again.',
            'details' => $message,
        ], 500);
    }

    respond([
        'success' => false,
        'message' => 'Could not connect to MySQL from PHP. Make sure Apache and MySQL are running in XAMPP.',
        'details' => $message,
    ], 500);
}

function ensureDatabaseSetup(PDO $pdo, string $dbName): void
{
    $pdo->exec("CREATE DATABASE IF NOT EXISTS `{$dbName}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
    $pdo->exec("USE `{$dbName}`");

    $pdo->exec(
        'CREATE TABLE IF NOT EXISTS users (
            id INT AUTO_INCREMENT PRIMARY KEY,
            username VARCHAR(100) NOT NULL UNIQUE,
            password_hash VARCHAR(255) NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
    );

    $pdo->exec(
        'CREATE TABLE IF NOT EXISTS budgets (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            month_key CHAR(7) NOT NULL,
            budget_amount DECIMAL(12,2) NOT NULL,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            UNIQUE KEY unique_budget_per_month (user_id, month_key),
            CONSTRAINT fk_budgets_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
    );

    $pdo->exec(
        'CREATE TABLE IF NOT EXISTS transactions (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            type ENUM("income", "expense") NOT NULL,
            amount DECIMAL(12,2) NOT NULL,
            category VARCHAR(100) NULL,
            source VARCHAR(100) NULL,
            description VARCHAR(255) NULL,
            transaction_date DATE NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            CONSTRAINT fk_transactions_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
    );

    $pdo->exec(
        'CREATE TABLE IF NOT EXISTS user_points (
            user_id INT PRIMARY KEY,
            total_points INT NOT NULL DEFAULT 0,
            spent_points INT NOT NULL DEFAULT 0,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            CONSTRAINT fk_user_points_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
    );

    $pdo->exec(
        'CREATE TABLE IF NOT EXISTS point_events (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            event_key VARCHAR(100) NOT NULL,
            points INT NOT NULL,
            description VARCHAR(255) NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            INDEX idx_point_events_user (user_id, created_at),
            CONSTRAINT fk_point_events_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
    );

    $pdo->exec(
        'CREATE TABLE IF NOT EXISTS rewards (
            id INT AUTO_INCREMENT PRIMARY KEY,
            slug VARCHAR(100) NOT NULL UNIQUE,
            name VARCHAR(120) NOT NULL,
            description VARCHAR(255) NOT NULL,
            points_cost INT NOT NULL,
            reward_type VARCHAR(50) NOT NULL,
            benefit_value VARCHAR(120) NULL,
            is_active TINYINT(1) NOT NULL DEFAULT 1,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
    );

    $pdo->exec(
        'CREATE TABLE IF NOT EXISTS reward_claims (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            reward_id INT NOT NULL,
            points_cost INT NOT NULL,
            status VARCHAR(30) NOT NULL DEFAULT "pending",
            notes VARCHAR(255) NULL,
            claimed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            processed_at TIMESTAMP NULL DEFAULT NULL,
            INDEX idx_reward_claims_user (user_id, claimed_at),
            CONSTRAINT fk_reward_claims_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
            CONSTRAINT fk_reward_claims_reward FOREIGN KEY (reward_id) REFERENCES rewards(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
    );

    $pdo->exec(
        'CREATE TABLE IF NOT EXISTS violations (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            violation_key VARCHAR(120) NOT NULL,
            category VARCHAR(100) NULL,
            period_type VARCHAR(30) NOT NULL,
            overspent_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
            title VARCHAR(160) NOT NULL,
            reason_text VARCHAR(255) NOT NULL,
            suggestion_text VARCHAR(255) NOT NULL,
            impact_text VARCHAR(255) NOT NULL,
            status VARCHAR(30) NOT NULL DEFAULT "open",
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            UNIQUE KEY unique_user_violation (user_id, violation_key, status),
            INDEX idx_violations_user (user_id, created_at),
            CONSTRAINT fk_violations_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4'
    );

    seedRewards($pdo);
}

function seedRewards(PDO $pdo): void
{
    $rewards = [
        ['bronze-badge', 'Bronze Badge', 'Recognition badge for earning 100 points.', 100, 'badge', 'bronze'],
        ['silver-badge', 'Silver Badge', 'Recognition badge for earning 300 points.', 300, 'badge', 'silver'],
        ['gold-badge', 'Gold Badge', 'Recognition badge for earning 700 points.', 700, 'badge', 'gold'],
        ['expense-master-badge', 'Expense Master Badge', 'Recognition badge for disciplined tracking at 1200 points.', 1200, 'badge', 'expense_master'],
        ['budget-guardian-badge', 'Budget Guardian Badge', 'Badge for strong budget discipline.', 450, 'badge', 'budget_guardian'],
        ['smart-saver-badge', 'Smart Saver Badge', 'Badge for keeping balance positive.', 550, 'badge', 'smart_saver'],
        ['no-spend-hero-badge', 'No-Spend Hero Badge', 'Badge for low-spend streak performance.', 650, 'badge', 'no_spend_hero'],
        ['custom-avatar-frame', 'Custom Avatar Frame', 'Unlock a premium avatar frame.', 180, 'cosmetic', 'frame'],
        ['theme-colors', 'Theme Colors Pack', 'Unlock extra app theme colors.', 220, 'cosmetic', 'theme_pack'],
        ['motivational-title', 'Motivational Title', 'Claim a profile title like Budget Boss.', 260, 'title', 'title_pack'],
        ['premium-reports', 'Premium Reports', 'Unlock premium chart and report views.', 400, 'feature', 'premium_reports'],
        ['grocery-voucher', 'PHP 50 Grocery Voucher', 'Mock school-project reward for a grocery voucher.', 900, 'mock_reward', 'php50_voucher'],
        ['second-chance', 'Second Chance', 'Remove one open violation mark automatically.', 350, 'utility', 'clear_violation'],
    ];

    $statement = $pdo->prepare(
        'INSERT IGNORE INTO rewards
            (slug, name, description, points_cost, reward_type, benefit_value)
         VALUES (?, ?, ?, ?, ?, ?)'
    );

    foreach ($rewards as $reward) {
        $statement->execute($reward);
    }
}

function ensureUserAccountSetup(PDO $pdo, int $userId): void
{
    $statement = $pdo->prepare(
        'INSERT IGNORE INTO user_points (user_id, total_points, spent_points) VALUES (?, 0, 0)'
    );
    $statement->execute([$userId]);
}

function awardPoints(PDO $pdo, int $userId, string $eventKey, int $points, string $description): void
{
    if ($points <= 0) {
        return;
    }

    ensureUserAccountSetup($pdo, $userId);

    $event = $pdo->prepare(
        'INSERT INTO point_events (user_id, event_key, points, description) VALUES (?, ?, ?, ?)'
    );
    $event->execute([$userId, $eventKey, $points, $description]);

    $update = $pdo->prepare(
        'UPDATE user_points SET total_points = total_points + ? WHERE user_id = ?'
    );
    $update->execute([$points, $userId]);
}

function getUserPointSummary(PDO $pdo, int $userId): array
{
    ensureUserAccountSetup($pdo, $userId);

    $statement = $pdo->prepare(
        'SELECT total_points, spent_points FROM user_points WHERE user_id = ? LIMIT 1'
    );
    $statement->execute([$userId]);
    $row = $statement->fetch() ?: ['total_points' => 0, 'spent_points' => 0];

    $totalPoints = (int)$row['total_points'];
    $spentPoints = (int)$row['spent_points'];

    return [
        'total_points' => $totalPoints,
        'spent_points' => $spentPoints,
        'available_points' => max(0, $totalPoints - $spentPoints),
    ];
}

function buildUnlockedBadges(array $context): array
{
    $badges = [];
    $totalPoints = (int)$context['total_points'];

    if ($totalPoints >= 100) {
        $badges[] = 'Bronze Badge';
    }
    if ($totalPoints >= 300) {
        $badges[] = 'Silver Badge';
    }
    if ($totalPoints >= 700) {
        $badges[] = 'Gold Badge';
    }
    if ($totalPoints >= 1200) {
        $badges[] = 'Expense Master Badge';
    }
    if ((float)$context['budget'] > 0 && !$context['budget_exceeded'] && (float)$context['expense'] > 0) {
        $badges[] = 'Budget Guardian Badge';
    }
    if ((float)$context['income'] > (float)$context['expense'] && (float)$context['income'] > 0) {
        $badges[] = 'Smart Saver Badge';
    }
    if ((int)$context['recent_expense_count'] === 0) {
        $badges[] = 'No-Spend Hero Badge';
    }

    return $badges;
}

function syncExplainableViolations(
    PDO $pdo,
    int $userId,
    string $monthKey,
    float $budgetAmount,
    float $totalExpense
): array {
    $delete = $pdo->prepare('DELETE FROM violations WHERE user_id = ? AND status = "open"');
    $delete->execute([$userId]);

    $violations = [];
    $insert = $pdo->prepare(
        'INSERT INTO violations
            (user_id, violation_key, category, period_type, overspent_amount, title, reason_text, suggestion_text, impact_text, status)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, "open")'
    );

    if ($budgetAmount > 0 && $totalExpense > $budgetAmount) {
        $overspent = round($totalExpense - $budgetAmount, 2);

        $expenseBurst = $pdo->prepare(
            'SELECT COUNT(*) AS expense_count
             FROM transactions
             WHERE user_id = ? AND type = "expense" AND transaction_date BETWEEN DATE_SUB(CURDATE(), INTERVAL 7 DAY) AND CURDATE()'
        );
        $expenseBurst->execute([$userId]);
        $expenseCount = (int)($expenseBurst->fetch()['expense_count'] ?? 0);

        $topCategoryQuery = $pdo->prepare(
            'SELECT COALESCE(category, "General") AS category_name, SUM(amount) AS category_total
             FROM transactions
             WHERE user_id = ? AND type = "expense" AND transaction_date BETWEEN ? AND ?
             GROUP BY COALESCE(category, "General")
             ORDER BY category_total DESC
             LIMIT 1'
        );
        $topCategoryQuery->execute([$userId, "{$monthKey}-01", date('Y-m-t', strtotime("{$monthKey}-01"))]);
        $topCategory = $topCategoryQuery->fetch();
        $topCategoryName = $topCategory['category_name'] ?? 'General';

        $violation = [
            'violation_key' => 'monthly-budget-exceeded',
            'category' => $topCategoryName,
            'period_type' => 'monthly',
            'overspent_amount' => $overspent,
            'title' => "Violation: {$topCategoryName} and related spending exceeded your monthly budget by PHP " . number_format($overspent, 2) . '.',
            'reason_text' => "Why: You recorded {$expenseCount} expense entries recently and {$topCategoryName} is your largest expense driver this month.",
            'suggestion_text' => "Suggestion: Reduce {$topCategoryName} spending for the next 3 days and keep new expenses essential only.",
            'impact_text' => 'Impact: If this pattern continues, your remaining balance will keep shrinking and next month may start under pressure.',
        ];
        $violations[] = $violation;
    }

    if ($budgetAmount > 0) {
        $weekStart = date('Y-m-d', strtotime('-6 days'));
        $weeklyLimit = $budgetAmount / 4;
        $categoryLimit = $weeklyLimit * 0.35;

        $weeklyCategory = $pdo->prepare(
            'SELECT COALESCE(category, "General") AS category_name, SUM(amount) AS category_total, COUNT(*) AS purchase_count
             FROM transactions
             WHERE user_id = ? AND type = "expense" AND transaction_date BETWEEN ? AND CURDATE()
             GROUP BY COALESCE(category, "General")
             ORDER BY category_total DESC
             LIMIT 1'
        );
        $weeklyCategory->execute([$userId, $weekStart]);
        $categoryRow = $weeklyCategory->fetch();

        if ($categoryRow) {
            $weeklyTotal = (float)$categoryRow['category_total'];
            $purchaseCount = (int)$categoryRow['purchase_count'];
            if ($weeklyTotal > $categoryLimit) {
                $overspent = round($weeklyTotal - $categoryLimit, 2);
                $categoryName = $categoryRow['category_name'];

                $projectedMonthly = round($weeklyTotal * 4, 2);
                $violation = [
                    'violation_key' => 'weekly-category-' . strtolower(preg_replace('/[^a-z0-9]+/i', '-', $categoryName)),
                    'category' => $categoryName,
                    'period_type' => 'weekly',
                    'overspent_amount' => $overspent,
                    'title' => "Violation: {$categoryName} spending exceeded your weekly category guide by PHP " . number_format($overspent, 2) . '.',
                    'reason_text' => "Why: You made {$purchaseCount} {$categoryName} purchase(s) in the last 7 days.",
                    'suggestion_text' => "Suggestion: Limit {$categoryName} spending for the next 3 days or shift those purchases to lower-cost options.",
                    'impact_text' => 'Impact: If continued, this category alone may reach about PHP ' . number_format($projectedMonthly, 2) . ' this month.',
                ];
                $violations[] = $violation;
            }
        }
    }

    foreach ($violations as $violation) {
        $insert->execute([
            $userId,
            $violation['violation_key'],
            $violation['category'],
            $violation['period_type'],
            $violation['overspent_amount'],
            $violation['title'],
            $violation['reason_text'],
            $violation['suggestion_text'],
            $violation['impact_text'],
        ]);
    }

    $query = $pdo->prepare(
        'SELECT id, category, period_type, overspent_amount, title, reason_text, suggestion_text, impact_text, status, created_at
         FROM violations
         WHERE user_id = ?
         ORDER BY created_at DESC, id DESC'
    );
    $query->execute([$userId]);

    return array_map(
        static function (array $row): array {
            return [
                'id' => (int)$row['id'],
                'category' => $row['category'],
                'period_type' => $row['period_type'],
                'overspent_amount' => (float)$row['overspent_amount'],
                'title' => $row['title'],
                'reason' => $row['reason_text'],
                'suggestion' => $row['suggestion_text'],
                'impact' => $row['impact_text'],
                'status' => $row['status'],
                'created_at' => $row['created_at'],
            ];
        },
        $query->fetchAll()
    );
}

function fetchRewardCatalog(PDO $pdo, int $userId): array
{
    $points = getUserPointSummary($pdo, $userId);
    $query = $pdo->prepare(
        'SELECT id, slug, name, description, points_cost, reward_type, benefit_value
         FROM rewards
         WHERE is_active = 1
         ORDER BY points_cost ASC, id ASC'
    );
    $query->execute();
    $rows = $query->fetchAll();

    return array_map(
        static function (array $row) use ($points): array {
            $cost = (int)$row['points_cost'];
            return [
                'id' => (int)$row['id'],
                'slug' => $row['slug'],
                'name' => $row['name'],
                'description' => $row['description'],
                'points_cost' => $cost,
                'reward_type' => $row['reward_type'],
                'benefit_value' => $row['benefit_value'],
                'claimable' => $points['available_points'] >= $cost,
            ];
        },
        $rows
    );
}

function fetchRewardClaims(PDO $pdo, int $userId): array
{
    $query = $pdo->prepare(
        'SELECT rc.id, rc.points_cost, rc.status, rc.notes, rc.claimed_at, r.name, r.reward_type
         FROM reward_claims rc
         INNER JOIN rewards r ON r.id = rc.reward_id
         WHERE rc.user_id = ?
         ORDER BY rc.claimed_at DESC, rc.id DESC
         LIMIT 20'
    );
    $query->execute([$userId]);

    return array_map(
        static function (array $row): array {
            return [
                'id' => (int)$row['id'],
                'name' => $row['name'],
                'reward_type' => $row['reward_type'],
                'points_cost' => (int)$row['points_cost'],
                'status' => $row['status'],
                'notes' => $row['notes'] ?? '',
                'claimed_at' => $row['claimed_at'],
            ];
        },
        $query->fetchAll()
    );
}

function claimRewardForUser(PDO $pdo, int $userId, int $rewardId): array
{
    ensureUserAccountSetup($pdo, $userId);

    $rewardQuery = $pdo->prepare(
        'SELECT id, slug, name, points_cost, reward_type FROM rewards WHERE id = ? AND is_active = 1 LIMIT 1'
    );
    $rewardQuery->execute([$rewardId]);
    $reward = $rewardQuery->fetch();

    if (!$reward) {
        respond(['success' => false, 'message' => 'Reward not found.'], 404);
    }

    $points = getUserPointSummary($pdo, $userId);
    $cost = (int)$reward['points_cost'];
    if ($points['available_points'] < $cost) {
        respond(['success' => false, 'message' => 'Not enough points to claim this reward.'], 422);
    }

    $pdo->beginTransaction();

    try {
        $claim = $pdo->prepare(
            'INSERT INTO reward_claims (user_id, reward_id, points_cost, status, notes)
             VALUES (?, ?, ?, "pending", ?)'
        );

        $notes = $reward['slug'] === 'second-chance'
            ? 'Applied automatically to the oldest open violation when available.'
            : 'Claim recorded. Manual review or future in-app unlock may be required.';
        $claim->execute([$userId, $rewardId, $cost, $notes]);

        $update = $pdo->prepare(
            'UPDATE user_points SET spent_points = spent_points + ? WHERE user_id = ?'
        );
        $update->execute([$cost, $userId]);

        $event = $pdo->prepare(
            'INSERT INTO point_events (user_id, event_key, points, description) VALUES (?, ?, ?, ?)'
        );
        $event->execute([$userId, 'reward_claim', -$cost, 'Claimed reward: ' . $reward['name']]);

        if ($reward['slug'] === 'second-chance') {
            $violation = $pdo->prepare(
                'SELECT id FROM violations WHERE user_id = ? AND status = "open" ORDER BY created_at ASC, id ASC LIMIT 1'
            );
            $violation->execute([$userId]);
            $row = $violation->fetch();

            if ($row) {
                $resolve = $pdo->prepare('UPDATE violations SET status = "resolved" WHERE id = ?');
                $resolve->execute([(int)$row['id']]);

                $claimUpdate = $pdo->prepare(
                    'UPDATE reward_claims SET status = "approved", processed_at = NOW(), notes = ? WHERE id = LAST_INSERT_ID()'
                );
                $claimUpdate->execute(['One open violation was removed successfully.']);
            }
        }

        $pdo->commit();
    } catch (Throwable $exception) {
        $pdo->rollBack();
        respond([
            'success' => false,
            'message' => 'Could not process reward claim.',
            'details' => $exception->getMessage(),
        ], 500);
    }

    return [
        'success' => true,
        'message' => $reward['name'] . ' claimed successfully.',
        'points' => getUserPointSummary($pdo, $userId),
    ];
}

function readJson(): array
{
    $raw = file_get_contents('php://input');
    if (!$raw) {
        return [];
    }

    $decoded = json_decode($raw, true);
    return is_array($decoded) ? $decoded : [];
}

function respond(array $payload, int $status = 200): void
{
    http_response_code($status);
    echo json_encode($payload);
    exit();
}

function requireField(array $data, string $field): string
{
    $value = trim((string)($data[$field] ?? ''));
    if ($value === '') {
        respond([
            'success' => false,
            'message' => "Missing required field: {$field}",
        ], 422);
    }

    return $value;
}
