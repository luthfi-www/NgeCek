<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('jadwal_khusus', function (Blueprint $table) {
            $table->id();
            // Wajib untuk pembatalan/perubahan, kosong untuk pengganti (divalidasi di backend)
            $table->foreignId('jadwal_reguler_id')->nullable()->constrained('jadwal_reguler')->restrictOnDelete();
            // Ruangan tujuan; wajib untuk pengganti
            $table->foreignId('ruangan_id')->nullable()->constrained('ruangan')->restrictOnDelete();
            $table->foreignId('mata_kuliah_id')->constrained('mata_kuliah')->restrictOnDelete();
            $table->string('nama_kelas', 50);
            $table->string('dosen', 100);
            $table->string('jenis', 30); // pengganti | perubahan | pembatalan
            $table->date('tanggal');
            $table->time('jam_mulai')->nullable();
            $table->time('jam_selesai')->nullable();
            $table->text('keterangan')->nullable();
            $table->timestamps();

            // Mempercepat query "jadwal khusus pada tanggal X di ruangan Y"
            $table->index(['tanggal', 'ruangan_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('jadwal_khusus');
    }
};
