<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('admins')) {
            Schema::create('admins', function (Blueprint $table) {
                $table->id();
                $table->string('name');
                $table->string('email')->unique();
                $table->string('password');
                $table->rememberToken();
                $table->timestamps();
            });
        }

        // Salin admin lama (users.is_admin = 1) agar tetap bisa login.
        foreach (DB::table('users')->where('is_admin', true)->get(['name', 'email', 'password']) as $u) {
            DB::table('admins')->insertOrIgnore([
                'name'       => $u->name,
                'email'      => $u->email,
                'password'   => $u->password,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('admins');
    }
};