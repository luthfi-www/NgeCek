<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Ruangan extends Model
{
    protected $table = 'ruangan';

    protected $fillable = [
        'gedung_id',
        'kode_ruangan',
        'nama_ruangan',
        'kapasitas',
        'jenis_ruangan',
        'kondisi',
    ];

    protected function casts(): array
    {
        return [
            'gedung_id' => 'integer',
            'kapasitas' => 'integer',
        ];
    }

    public function gedung(): BelongsTo
    {
        return $this->belongsTo(Gedung::class, 'gedung_id');
    }

    public function fasilitas(): HasMany
    {
        return $this->hasMany(Fasilitas::class, 'ruangan_id');
    }

    public function jadwalReguler(): HasMany
    {
        return $this->hasMany(JadwalReguler::class, 'ruangan_id');
    }

    public function jadwalKhusus(): HasMany
    {
        return $this->hasMany(JadwalKhusus::class, 'ruangan_id');
    }
}
