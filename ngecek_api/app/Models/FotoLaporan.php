<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FotoLaporan extends Model
{
    public const UPDATED_AT = null;

    protected $table = 'foto_laporan';

    protected $fillable = [
        'laporan_id',
        'path_foto',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'laporan_id' => 'integer',
            'created_at' => 'datetime',
        ];
    }

    public function laporan(): BelongsTo
    {
        return $this->belongsTo(LaporanKerusakan::class, 'laporan_id');
    }
}
