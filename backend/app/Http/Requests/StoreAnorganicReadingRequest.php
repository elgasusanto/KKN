<?php

namespace App\Http\Requests;

use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Validator;

class StoreAnorganicReadingRequest extends FormRequest
{
    public const ALLOWED_CATEGORIES = ['plastik', 'kertas', 'logam', 'kaca'];

    private const TIMEZONE = 'Asia/Jakarta';

    /** Toleransi selisih jam perangkat petugas dengan server. */
    private const CLOCK_TOLERANCE_MINUTES = 5;

    public function authorize(): bool
    {
        $user = $this->user();

        return $user !== null && in_array($user->role ?? User::ROLE_VIEWER, [User::ROLE_ADMIN, User::ROLE_PETUGAS], true);
    }

    protected function prepareForValidation(): void
    {
        $cleaned = [];

        foreach (['category', 'location_name', 'notes'] as $field) {
            $value = $this->input($field);
            if (is_string($value)) {
                $trimmed = trim($value);
                $cleaned[$field] = ($field === 'notes' && $trimmed === '')
                    ? null
                    : ($field === 'category' ? strtolower($trimmed) : $trimmed);
            }
        }

        if ($cleaned !== []) {
            $this->merge($cleaned);
        }
    }

    public function rules(): array
    {
        // Tanggal "hari ini" dihitung dalam WIB, bukan zona waktu aplikasi (UTC),
        // supaya input antara 00:00–07:00 WIB tidak ikut ditolak.
        $todayWib = CarbonImmutable::now(self::TIMEZONE)->toDateString();
        $latestAllowedAt = CarbonImmutable::now()->addMinutes(self::CLOCK_TOLERANCE_MINUTES)->toIso8601String();

        return [
            'category' => ['required', 'string', Rule::in(self::ALLOWED_CATEGORIES)],
            'weight_kg' => ['required', 'numeric', 'gt:0', 'max:10000'],
            'location_name' => ['required', 'string', 'max:120'],
            'recorded_date' => ['nullable', 'date_format:Y-m-d', 'before_or_equal:'.$todayWib],
            'recorded_at' => ['nullable', 'date', 'before_or_equal:'.$latestAllowedAt],
            'notes' => ['nullable', 'string', 'max:500'],
        ];
    }

    /**
     * Jika recorded_date dan recorded_at dikirim bersamaan, tanggal WIB keduanya harus sama.
     *
     * @return array<int, callable>
     */
    public function after(): array
    {
        return [
            function (Validator $validator): void {
                if ($validator->errors()->hasAny(['recorded_date', 'recorded_at'])) {
                    return;
                }

                $recordedDate = $this->input('recorded_date');
                $recordedAt = $this->input('recorded_at');

                if (empty($recordedDate) || empty($recordedAt)) {
                    return;
                }

                $recordedAtDate = CarbonImmutable::parse((string) $recordedAt)
                    ->setTimezone(self::TIMEZONE)
                    ->toDateString();

                if ($recordedAtDate !== $recordedDate) {
                    $validator->errors()->add(
                        'recorded_date',
                        'recorded_date tidak sama dengan tanggal pada recorded_at (WIB). Kirim salah satu saja, atau samakan tanggalnya.'
                    );
                }
            },
        ];
    }

    public function messages(): array
    {
        return [
            'category.required' => 'Kategori sampah anorganik wajib diisi.',
            'category.in' => 'Kategori sampah anorganik harus salah satu dari: plastik, kertas, logam, atau kaca.',
            'weight_kg.required' => 'Berat sampah (kg) wajib diisi.',
            'weight_kg.numeric' => 'Berat sampah harus berupa angka.',
            'weight_kg.gt' => 'Berat sampah harus lebih besar dari 0 kg.',
            'weight_kg.max' => 'Berat sampah melebihi batas wajar (10000 kg).',
            'location_name.required' => 'Lokasi bank sampah/titik pengumpulan wajib diisi.',
            'recorded_date.date_format' => 'Format tanggal pencatatan (recorded_date) harus YYYY-MM-DD.',
            'recorded_at.date' => 'Format waktu pencatatan (recorded_at) tidak valid.',
            'recorded_date.before_or_equal' => 'Tanggal pencatatan tidak boleh melebihi hari ini.',
            'recorded_at.before_or_equal' => 'Waktu pencatatan tidak boleh berada di masa depan.',
        ];
    }
}
