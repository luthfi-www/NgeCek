<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class JadwalReguler extends Model
{
    protected $table = 'jadwal_reguler';

    protected $fillable = [
        'ruangan_id',
        'mata_kuliah_id',
        'nama_kelas',
        'dosen',
        'hari',
        'jam_mulai',
        'jam_selesai',
        'tanggal_mulai',
        'tanggal_selesai',
        'aktif',
    ];

    protected function casts(): array
    {
        return [
            'ruangan_id' => 'integer',
            'mata_kuliah_id' => 'integer',
            'hari' => 'integer',
            'tanggal_mulai' => 'date:Y-m-d',
            'tanggal_selesai' => 'date:Y-m-d',
            'aktif' => 'boolean',
        ];
    }

    public function ruangan(): BelongsTo
    {
        return $this->belongsTo(Ruangan::class, 'ruangan_id');
    }

    public function mataKuliah(): BelongsTo
    {
        return $this->belongsTo(MataKuliah::class, 'mata_kuliah_id');
    }

    public function jadwalKhusus(): HasMany
    {
        return $this->hasMany(JadwalKhusus::class, 'jadwal_reguler_id');
    }
}
