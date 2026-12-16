<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class RiwayatLaporan extends Model
{
    public const UPDATED_AT = null;

    protected $table = 'riwayat_laporan';

    protected $fillable = [
        'laporan_id',
        'user_id',
        'status',
        'catatan',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'laporan_id' => 'integer',
            'user_id' => 'integer',
            'created_at' => 'datetime',
        ];
    }

    public function laporan(): BelongsTo
    {
        return $this->belongsTo(LaporanKerusakan::class, 'laporan_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}
