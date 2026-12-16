<?php

namespace App\Http\Requests\Admin;

use Illuminate\Foundation\Http\FormRequest;

class GedungRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->isAdmin() ?? false;
    }

    public function rules(): array
    {
        return [
            'nama_gedung' => ['required', 'string', 'max:100'],
            'lokasi' => ['nullable', 'string'],
        ];
    }

    public function messages(): array
    {
        return [
            'nama_gedung.required' => 'Nama gedung wajib diisi.',
            'nama_gedung.max' => 'Nama gedung maksimal 100 karakter.',
        ];
    }
}
