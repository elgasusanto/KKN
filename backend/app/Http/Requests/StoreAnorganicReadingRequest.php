<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreAnorganicReadingRequest extends FormRequest
{
    private const ALLOWED_WASTE_TYPES = ['plastik', 'kertas', 'logam', 'kaca'];

    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        $cleaned = [];

        foreach (['waste_type', 'location', 'operator_name', 'notes'] as $field) {
            $value = $this->input($field);
            if (is_string($value)) {
                $trimmed = trim($value);
                $cleaned[$field] = ($field === 'notes' && $trimmed === '')
                    ? null
                    : ($field === 'waste_type' ? strtolower($trimmed) : $trimmed);
            }
        }

        if ($cleaned !== []) {
            $this->merge($cleaned);
        }
    }

    public function rules(): array
    {
        return [
            'waste_type' => ['required', 'string', Rule::in(self::ALLOWED_WASTE_TYPES)],
            'weight_kg' => ['required', 'numeric', 'gt:0', 'max:10000'],
            'location' => ['required', 'string', 'max:120'],
            'operator_name' => ['required', 'string', 'max:100'],
            'recorded_at' => ['nullable', 'date'],
            'notes' => ['nullable', 'string', 'max:500'],
        ];
    }

    public function messages(): array
    {
        return [
            'waste_type.required' => 'Jenis sampah anorganik wajib diisi.',
            'waste_type.in' => 'Jenis sampah anorganik harus salah satu dari: plastik, kertas, logam, atau kaca.',
            'weight_kg.required' => 'Berat sampah (kg) wajib diisi.',
            'weight_kg.numeric' => 'Berat sampah harus berupa angka.',
            'weight_kg.gt' => 'Berat sampah harus lebih besar dari 0 kg.',
            'weight_kg.max' => 'Berat sampah melebihi batas wajar (10000 kg).',
            'location.required' => 'Lokasi bank sampah/titik pengumpulan wajib diisi.',
            'operator_name.required' => 'Nama petugas wajib diisi.',
            'recorded_at.date' => 'Format waktu pencatatan (recorded_at) tidak valid.',
        ];
    }
}
