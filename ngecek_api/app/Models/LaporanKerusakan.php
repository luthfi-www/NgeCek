<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class LaporanKerusakan extends Model
{
    protected $table = 'laporan_kerusakan';

    protected $fillable = [
        'user_id',
        'fasilitas_id',
        'judul',
        'deskripsi',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'fasilitas_id' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function fasilitas(): BelongsTo
    {
        return $this->belongsTo(Fasilitas::class, 'fasilitas_id');
    }

    public function fotoLaporan(): HasMany
    {
        return $this->hasMany(FotoLaporan::class, 'laporan_id');
    }

    public function riwayatLaporan(): HasMany
    {
        return $this->hasMany(RiwayatLaporan::class, 'laporan_id')->orderBy('id');
    }
}
