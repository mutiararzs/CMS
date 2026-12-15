<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('deleted_accounts')) {
            return;
        }

        Schema::create('deleted_accounts', function (Blueprint $table) {
            $table->id();
            $table->string('email')->unique();
            $table->timestamp('deleted_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('deleted_accounts');
    }
};