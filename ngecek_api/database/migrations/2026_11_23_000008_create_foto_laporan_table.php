<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('foto_laporan', function (Blueprint $table) {
            $table->id();
            // Cascade: jika laporan dihapus, data fotonya ikut terhapus
            $table->foreignId('laporan_id')->constrained('laporan_kerusakan')->cascadeOnDelete();
            $table->text('path_foto');
            $table->timestamp('created_at')->nullable()->useCurrent(); // hanya created_at
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('foto_laporan');
    }
};
