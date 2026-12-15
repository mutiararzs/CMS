<?php

namespace App\Console\Commands;

use App\Models\Admin;
use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use Illuminate\Validation\Rules\Password;

class AdminCreate extends Command
{
    protected $signature = 'admin:create';

    protected $description = 'Buat akun administrator baru';

    public function handle(): int
    {
        $name     = trim((string) $this->ask('Nama administrator'));
        $email    = Str::lower(trim((string) $this->ask('Email administrator')));
        $password = (string) $this->secret('Kata sandi administrator (tidak terlihat saat diketik)');
        $confirm  = (string) $this->secret('Ulangi kata sandi');

        if ($password !== $confirm) {
            $this->error('Konfirmasi kata sandi tidak sama.');
            return self::FAILURE;
        }

        $validator = Validator::make(
            compact('name', 'email', 'password'),
            [
                'name'     => ['required', 'string', 'max:255'],
                'email'    => ['required', 'email', 'max:255'],
                'password' => ['required', Password::min(5)],
            ]
        );

        if ($validator->fails()) {
            foreach ($validator->errors()->all() as $message) {
                $this->error($message);
            }
            return self::FAILURE;
        }

        if (Admin::whereRaw('LOWER(email) = ?', [$email])->exists()) {
            $this->error("Email {$email} sudah dipakai akun administrator lain.");
            return self::FAILURE;
        }

        if (User::whereRaw('LOWER(email) = ?', [$email])->exists()) {
            $this->error("Email {$email} sudah dipakai akun pengguna biasa. Akun itu tidak diubah; gunakan email lain.");
            return self::FAILURE;
        }

        Admin::create([
            'name'     => $name,
            'email'    => $email,
            'password' => $password,
        ]);

        $this->info("Akun administrator {$email} berhasil dibuat.");

        return self::SUCCESS;
    }
}