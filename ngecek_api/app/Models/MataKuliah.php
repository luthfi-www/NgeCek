<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class MataKuliah extends Model
{
    protected $table = 'mata_kuliah';

    protected $fillable = [
        'kode_mk',
        'nama_mk',
    ];

    public function jadwalReguler(): HasMany
    {
        return $this->hasMany(JadwalReguler::class, 'mata_kuliah_id');
    }

    public function jadwalKhusus(): HasMany
    {
        return $this->hasMany(JadwalKhusus::class, 'mata_kuliah_id');
    }
}
