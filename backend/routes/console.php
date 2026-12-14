<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// Menjadikan akun yang sudah terdaftar sebagai admin
Artisan::command('admin:make {email}', function (string $email) {
    $user = \App\Models\User::where('email', $email)->first();

    if (!$user) {
        $this->error('Akun tidak ditemukan. Daftar dulu lewat aplikasi.');
        return 1;
    }

    $user->forceFill(['is_admin' => true])->save();
    $this->info("{$email} sekarang admin.");
})->purpose('Jadikan pengguna sebagai admin');