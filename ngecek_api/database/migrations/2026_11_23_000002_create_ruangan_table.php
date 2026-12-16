<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('ruangan', function (Blueprint $table) {
            $table->id();
            // Nama tabel ditulis eksplisit karena Laravel akan menebak "gedungs" (bahasa Inggris)
            $table->foreignId('gedung_id')->constrained('gedung')->restrictOnDelete();
            $table->string('kode_ruangan', 30);
            $table->string('nama_ruangan', 100);
            $table->unsignedInteger('kapasitas');
            $table->string('jenis_ruangan', 50);
            $table->string('kondisi', 20)->default('baik'); // baik | rusak | perbaikan
            $table->timestamps();

            // Kode ruangan boleh sama di gedung berbeda, tapi unik dalam satu gedung
            $table->unique(['gedung_id', 'kode_ruangan']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('ruangan');
    }
};
