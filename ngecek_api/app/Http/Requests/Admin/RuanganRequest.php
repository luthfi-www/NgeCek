<?php

namespace App\Http\Requests\Admin;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class RuanganRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->isAdmin() ?? false;
    }

    public function rules(): array
    {
        $ignoreId = $this->route('id');
        $gedungId = $this->input('gedung_id');

        return [
            'gedung_id' => ['required', 'integer', 'exists:gedung,id'],
            'kode_ruangan' => [
                'required',
                'string',
                'max:30',
                Rule::unique('ruangan', 'kode_ruangan')
                    ->where(fn ($q) => $q->where('gedung_id', $gedungId))
                    ->ignore($ignoreId),
            ],
            'nama_ruangan' => ['required', 'string', 'max:100'],
            'kapasitas' => ['required', 'integer', 'min:1'],
            'jenis_ruangan' => ['required', 'string', 'max:50'],
            'kondisi' => ['required', 'string', Rule::in(['baik', 'perbaikan', 'rusak'])],
        ];
    }

    public function messages(): array
    {
        return [
            'gedung_id.required' => 'Gedung wajib dipilih.',
            'gedung_id.exists' => 'Gedung yang dipilih tidak ditemukan.',
            'kode_ruangan.required' => 'Kode ruangan wajib diisi.',
            'kode_ruangan.max' => 'Kode ruangan maksimal 30 karakter.',
            'kode_ruangan.unique' => 'Kode ruangan sudah terdaftar pada gedung tersebut.',
            'nama_ruangan.required' => 'Nama ruangan wajib diisi.',
            'nama_ruangan.max' => 'Nama ruangan maksimal 100 karakter.',
            'kapasitas.required' => 'Kapasitas wajib diisi.',
            'kapasitas.integer' => 'Kapasitas harus berupa angka.',
            'kapasitas.min' => 'Kapasitas harus lebih dari 0.',
            'jenis_ruangan.required' => 'Jenis ruangan wajib diisi.',
            'jenis_ruangan.max' => 'Jenis ruangan maksimal 50 karakter.',
            'kondisi.required' => 'Kondisi ruangan wajib dipilih.',
            'kondisi.in' => 'Kondisi ruangan harus salah satu dari: baik, perbaikan, atau rusak.',
        ];
    }
}
