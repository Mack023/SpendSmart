<?php

require __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(['success' => false, 'message' => 'Method not allowed'], 405);
}

$data = readJson();
$userId = (int)($data['user_id'] ?? 0);
$rewardId = (int)($data['reward_id'] ?? 0);

if ($userId <= 0 || $rewardId <= 0) {
    respond(['success' => false, 'message' => 'Invalid reward claim request.'], 422);
}

$pdo = getConnection();
$result = claimRewardForUser($pdo, $userId, $rewardId);
respond($result);
