<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class CreateLaporanRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    public function rules(): array
    {
        return [
            'fasilitas_id' => ['required', 'integer', 'exists:fasilitas,id'],
            'judul' => ['required', 'string', 'max:150'],
            'deskripsi' => ['required', 'string'],
            'foto' => ['nullable', 'array', 'max:4'],
            'foto.*' => ['file', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120'],
        ];
    }

    public function messages(): array
    {
        return [
            'fasilitas_id.required' => 'Fasilitas yang rusak wajib dipilih.',
            'fasilitas_id.exists' => 'Fasilitas yang dipilih tidak ditemukan.',
            'judul.required' => 'Judul laporan wajib diisi.',
            'judul.max' => 'Judul laporan maksimal 150 karakter.',
            'deskripsi.required' => 'Deskripsi kerusakan wajib diisi.',
            'foto.array' => 'Format lampiran foto tidak valid.',
            'foto.max' => 'Maksimal 4 foto per laporan.',
            'foto.*.image' => 'Lampiran harus berupa file gambar.',
            'foto.*.mimes' => 'Format foto harus JPG, PNG, atau WEBP.',
            'foto.*.max' => 'Ukuran setiap foto maksimal 5 MB.',
        ];
    }
}
