<?php

namespace App\Http\Requests\Admin;

use Closure;
use Illuminate\Foundation\Http\FormRequest;

class JadwalRegulerRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->isAdmin() ?? false;
    }

    public function rules(): array
    {
        return [
            'ruangan_id' => ['required', 'integer', 'exists:ruangan,id'],
            'mata_kuliah_id' => ['required', 'integer', 'exists:mata_kuliah,id'],
            'nama_kelas' => ['required', 'string', 'max:50'],
            'dosen' => ['required', 'string', 'max:100'],
            'hari' => ['required', 'integer', 'between:1,7'],
            'jam_mulai' => ['required', 'regex:/^\d{2}[:.]\d{2}(:\d{2})?$/'],
            'jam_selesai' => [
                'required',
                'regex:/^\d{2}[:.]\d{2}(:\d{2})?$/',
                function (string $attribute, mixed $value, Closure $fail): void {
                    $mulai = (string) $this->input('jam_mulai', '');
                    if ($this->toMinutes((string) $value) <= $this->toMinutes($mulai)) {
                        $fail('Jam selesai harus lebih besar dari jam mulai.');
                    }
                },
            ],
            'tanggal_mulai' => ['required', 'date'],
            'tanggal_selesai' => ['required', 'date', 'after_or_equal:tanggal_mulai'],
            'aktif' => ['sometimes', 'boolean'],
        ];
    }

    public function messages(): array
    {
        return [
            'ruangan_id.required' => 'Ruangan wajib dipilih.',
            'ruangan_id.exists' => 'Ruangan yang dipilih tidak ditemukan.',
            'mata_kuliah_id.required' => 'Mata kuliah wajib dipilih.',
            'mata_kuliah_id.exists' => 'Mata kuliah yang dipilih tidak ditemukan.',
            'nama_kelas.required' => 'Nama kelas wajib diisi.',
            'nama_kelas.max' => 'Nama kelas maksimal 50 karakter.',
            'dosen.required' => 'Nama dosen wajib diisi.',
            'dosen.max' => 'Nama dosen maksimal 100 karakter.',
            'hari.required' => 'Hari wajib dipilih.',
            'hari.between' => 'Hari harus bernilai antara 1 (Senin) sampai 7 (Minggu).',
            'jam_mulai.required' => 'Jam mulai wajib diisi.',
            'jam_mulai.regex' => 'Format jam mulai harus HH:mm.',
            'jam_selesai.required' => 'Jam selesai wajib diisi.',
            'jam_selesai.regex' => 'Format jam selesai harus HH:mm.',
            'tanggal_mulai.required' => 'Tanggal mulai wajib diisi.',
            'tanggal_mulai.date' => 'Format tanggal mulai tidak valid.',
            'tanggal_selesai.required' => 'Tanggal selesai wajib diisi.',
            'tanggal_selesai.date' => 'Format tanggal selesai tidak valid.',
            'tanggal_selesai.after_or_equal' => 'Tanggal selesai tidak boleh sebelum tanggal mulai.',
        ];
    }

    private function toMinutes(string $time): int
    {
        $parts = preg_split('/[:.]/', trim($time));

        return ((int) ($parts[0] ?? 0)) * 60 + ((int) ($parts[1] ?? 0));
    }
}
