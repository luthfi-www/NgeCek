<?php

namespace App\Http\Requests\Admin;

use Closure;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class JadwalKhususRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->isAdmin() ?? false;
    }

    public function rules(): array
    {
        $jenis = (string) $this->input('jenis', '');
        $isPengganti = $jenis === 'pengganti';
        $isPerubahan = $jenis === 'perubahan';
        $needsTime = $isPengganti || $isPerubahan;

        return [
            'jenis' => ['required', 'string', Rule::in(['pengganti', 'perubahan', 'pembatalan'])],
            'jadwal_reguler_id' => $isPengganti
                ? ['nullable']
                : ['required', 'integer', 'exists:jadwal_reguler,id'],
            'ruangan_id' => $isPengganti
                ? ['required', 'integer', 'exists:ruangan,id']
                : ['nullable', 'integer', 'exists:ruangan,id'],
            'mata_kuliah_id' => $isPengganti
                ? ['required', 'integer', 'exists:mata_kuliah,id']
                : ['nullable', 'integer', 'exists:mata_kuliah,id'],
            'nama_kelas' => $isPengganti
                ? ['required', 'string', 'max:50']
                : ['nullable', 'string', 'max:50'],
            'dosen' => $isPengganti
                ? ['required', 'string', 'max:100']
                : ['nullable', 'string', 'max:100'],
            'tanggal' => ['required', 'date'],
            'jam_mulai' => $needsTime
                ? ['required', 'regex:/^\d{2}[:.]\d{2}(:\d{2})?$/']
                : ['nullable', 'regex:/^\d{2}[:.]\d{2}(:\d{2})?$/'],
            'jam_selesai' => $needsTime
                ? [
                    'required',
                    'regex:/^\d{2}[:.]\d{2}(:\d{2})?$/',
                    function (string $attribute, mixed $value, Closure $fail): void {
                        $mulai = (string) $this->input('jam_mulai', '');
                        if ($this->toMinutes((string) $value) <= $this->toMinutes($mulai)) {
                            $fail('Jam selesai harus lebih besar dari jam mulai.');
                        }
                    },
                ]
                : ['nullable', 'regex:/^\d{2}[:.]\d{2}(:\d{2})?$/'],
            'keterangan' => ['nullable', 'string'],
        ];
    }

    public function messages(): array
    {
        return [
            'jenis.required' => 'Jenis jadwal khusus wajib dipilih.',
            'jenis.in' => 'Jenis jadwal khusus harus pengganti, perubahan, atau pembatalan.',
            'jadwal_reguler_id.required' => 'Jadwal reguler terkait wajib dipilih untuk perubahan atau pembatalan.',
            'jadwal_reguler_id.exists' => 'Jadwal reguler terkait tidak ditemukan.',
            'ruangan_id.required' => 'Ruangan wajib dipilih untuk kelas pengganti.',
            'ruangan_id.exists' => 'Ruangan yang dipilih tidak ditemukan.',
            'mata_kuliah_id.required' => 'Mata kuliah wajib dipilih untuk kelas pengganti.',
            'mata_kuliah_id.exists' => 'Mata kuliah tidak ditemukan.',
            'nama_kelas.required' => 'Nama kelas wajib diisi untuk kelas pengganti.',
            'dosen.required' => 'Nama dosen wajib diisi untuk kelas pengganti.',
            'tanggal.required' => 'Tanggal jadwal khusus wajib diisi.',
            'tanggal.date' => 'Format tanggal tidak valid.',
            'jam_mulai.required' => 'Jam mulai wajib diisi.',
            'jam_mulai.regex' => 'Format jam mulai harus HH:mm.',
            'jam_selesai.required' => 'Jam selesai wajib diisi.',
            'jam_selesai.regex' => 'Format jam selesai harus HH:mm.',
        ];
    }

    private function toMinutes(string $time): int
    {
        $parts = preg_split('/[:.]/', trim($time));

        return ((int) ($parts[0] ?? 0)) * 60 + ((int) ($parts[1] ?? 0));
    }
}
