<?php

namespace App\Http\Requests;

use Closure;
use Illuminate\Foundation\Http\FormRequest;

class SearchRuanganRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'tanggal' => ['required', 'date'],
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
            'gedung_id' => ['nullable', 'integer', 'exists:gedung,id'],
            'kapasitas_min' => ['nullable', 'integer', 'min:1'],
        ];
    }

    public function messages(): array
    {
        return [
            'tanggal.required' => 'Tanggal pencarian wajib diisi.',
            'tanggal.date' => 'Format tanggal tidak valid.',
            'jam_mulai.required' => 'Jam mulai wajib diisi.',
            'jam_mulai.regex' => 'Format jam mulai harus HH:mm.',
            'jam_selesai.required' => 'Jam selesai wajib diisi.',
            'jam_selesai.regex' => 'Format jam selesai harus HH:mm.',
            'gedung_id.exists' => 'Gedung yang dipilih tidak ditemukan.',
            'kapasitas_min.integer' => 'Kapasitas minimum harus berupa angka.',
            'kapasitas_min.min' => 'Kapasitas minimum harus lebih dari 0.',
        ];
    }

    private function toMinutes(string $time): int
    {
        $parts = preg_split('/[:.]/', trim($time));

        return ((int) ($parts[0] ?? 0)) * 60 + ((int) ($parts[1] ?? 0));
    }
}
