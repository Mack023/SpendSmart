<?php

require __DIR__ . '/config.php';

try {
    getConnection();
    echo json_encode([
        'success' => true,
        'message' => 'Database connection OK',
    ]);
} catch (Throwable $exception) {
    echo json_encode([
        'success' => false,
        'message' => $exception->getMessage(),
    ]);
}
