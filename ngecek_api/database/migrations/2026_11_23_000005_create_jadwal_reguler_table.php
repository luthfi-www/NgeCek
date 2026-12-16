<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('jadwal_reguler', function (Blueprint $table) {
            $table->id();
            $table->foreignId('ruangan_id')->constrained('ruangan')->restrictOnDelete();
            $table->foreignId('mata_kuliah_id')->constrained('mata_kuliah')->restrictOnDelete();
            $table->string('nama_kelas', 50);
            $table->string('dosen', 100);
            $table->smallInteger('hari'); // 1=Senin ... 7=Minggu (format ISO-8601)
            $table->time('jam_mulai');
            $table->time('jam_selesai');
            $table->date('tanggal_mulai');   // awal periode berlaku (mis. awal semester)
            $table->date('tanggal_selesai'); // akhir periode berlaku
            $table->boolean('aktif')->default(true);
            $table->timestamps();

            // Mempercepat query "jadwal ruangan X pada hari Y" (inti pencarian ketersediaan)
            $table->index(['ruangan_id', 'hari']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('jadwal_reguler');
    }
};
