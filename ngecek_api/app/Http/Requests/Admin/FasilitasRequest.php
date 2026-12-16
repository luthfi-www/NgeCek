<?php

namespace App\Http\Requests\Admin;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class FasilitasRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->isAdmin() ?? false;
    }

    public function rules(): array
    {
        return [
            'ruangan_id' => ['required', 'integer', 'exists:ruangan,id'],
            'nama_fasilitas' => ['required', 'string', 'max:100'],
            'kondisi' => ['required', 'string', Rule::in(['baik', 'perbaikan', 'rusak'])],
            'keterangan' => ['nullable', 'string'],
        ];
    }

    public function messages(): array
    {
        return [
            'ruangan_id.required' => 'Ruangan wajib dipilih.',
            'ruangan_id.exists' => 'Ruangan yang dipilih tidak ditemukan.',
            'nama_fasilitas.required' => 'Nama fasilitas wajib diisi.',
            'nama_fasilitas.max' => 'Nama fasilitas maksimal 100 karakter.',
            'kondisi.required' => 'Kondisi fasilitas wajib dipilih.',
            'kondisi.in' => 'Kondisi fasilitas harus salah satu dari: baik, perbaikan, atau rusak.',
        ];
    }
}
