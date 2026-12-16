<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('riwayat_laporan', function (Blueprint $table) {
            $table->id();
            $table->foreignId('laporan_id')->constrained('laporan_kerusakan')->restrictOnDelete();
            $table->foreignId('user_id')->constrained('users')->restrictOnDelete(); // siapa yang mengubah status
            $table->string('status', 30);
            $table->text('catatan')->nullable();
            $table->timestamp('created_at')->nullable()->useCurrent(); // hanya created_at
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('riwayat_laporan');
    }
};
