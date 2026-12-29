<?php
declare(strict_types=1);
require __DIR__ . '/lib.php';
try {
    nc_handle();
} catch (Throwable $e) {
    nc_fail(500, 'server');
}
