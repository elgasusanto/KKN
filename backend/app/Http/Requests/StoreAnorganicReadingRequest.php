<?php

namespace App\Http\Requests;

use App\Models\User;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreAnorganicReadingRequest extends FormRequest
{
    public const ALLOWED_CATEGORIES = ['plastik', 'kertas', 'logam', 'kaca'];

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
        return [
            'category' => ['required', 'string', Rule::in(self::ALLOWED_CATEGORIES)],
            'weight_kg' => ['required', 'numeric', 'gt:0', 'max:10000'],
            'location_name' => ['required', 'string', 'max:120'],
            'recorded_date' => ['nullable', 'date_format:Y-m-d'],
            'recorded_at' => ['nullable', 'date'],
            'notes' => ['nullable', 'string', 'max:500'],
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
        ];
    }
}
