<?php
// Di Vercel, SCRIPT_NAME = /api/index.php membuat Laravel memotong awalan /api.
$_SERVER['SCRIPT_NAME'] = '/index.php';
require __DIR__ . '/../public/index.php';