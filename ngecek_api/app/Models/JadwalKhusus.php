<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class JadwalKhusus extends Model
{
    protected $table = 'jadwal_khusus';

    protected $fillable = [
        'jadwal_reguler_id',
        'ruangan_id',
        'mata_kuliah_id',
        'nama_kelas',
        'dosen',
        'jenis',
        'tanggal',
        'jam_mulai',
        'jam_selesai',
        'keterangan',
    ];

    protected function casts(): array
    {
        return [
            'jadwal_reguler_id' => 'integer',
            'ruangan_id' => 'integer',
            'mata_kuliah_id' => 'integer',
            'tanggal' => 'date:Y-m-d',
        ];
    }

    public function jadwalReguler(): BelongsTo
    {
        return $this->belongsTo(JadwalReguler::class, 'jadwal_reguler_id');
    }

    public function ruangan(): BelongsTo
    {
        return $this->belongsTo(Ruangan::class, 'ruangan_id');
    }

    public function mataKuliah(): BelongsTo
    {
        return $this->belongsTo(MataKuliah::class, 'mata_kuliah_id');
    }
}
