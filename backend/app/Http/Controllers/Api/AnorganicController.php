<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreAnorganicReadingRequest;
use App\Services\AnorganicReadingProcessor;
use App\Services\AnorganicReadingStore;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;

class AnorganicController extends Controller
{
    public function __construct(
        private readonly AnorganicReadingProcessor $processor,
        private readonly AnorganicReadingStore $store,
    ) {}

    public function index(Request $request): JsonResponse
    {
        $rawCategory = $request->query('category');
        $input = [
            'category' => is_string($rawCategory) ? strtolower(trim($rawCategory)) : $rawCategory,
            'start_date' => $request->query('start_date'),
            'end_date' => $request->query('end_date'),
        ];

        $validator = Validator::make($input, [
            'category' => ['nullable', 'string', Rule::in(StoreAnorganicReadingRequest::ALLOWED_CATEGORIES)],
            'start_date' => ['nullable', 'date_format:Y-m-d'],
            'end_date' => ['nullable', 'date_format:Y-m-d', 'after_or_equal:start_date'],
        ], [
            'category.in' => 'Filter kategori harus salah satu dari: plastik, kertas, logam, atau kaca.',
            'start_date.date_format' => 'Format start_date harus YYYY-MM-DD.',
            'end_date.date_format' => 'Format end_date harus YYYY-MM-DD.',
            'end_date.after_or_equal' => 'end_date tidak boleh lebih awal dari start_date.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Parameter filter tidak valid.',
                'errors' => $validator->errors(),
            ], 422);
        }

        $validated = $validator->validated();
        $records = $this->store->filter(
            $validated['category'] ?? null,
            $validated['start_date'] ?? null,
            $validated['end_date'] ?? null,
        );

        return response()->json([
            'status' => 'success',
            'meta' => [
                'total' => count($records),
                'total_weight_kg' => $this->store->totalWeightKg($records),
                'filters' => [
                    'category' => $validated['category'] ?? null,
                    'start_date' => $validated['start_date'] ?? null,
                    'end_date' => $validated['end_date'] ?? null,
                ],
            ],
            'data' => $records,
        ]);
    }

    public function store(StoreAnorganicReadingRequest $request): JsonResponse
    {
        $processed = $this->processor->process($request->validated(), $request->user());
        $saved = $this->store->save($processed);

        return response()->json([
            'status' => 'success',
            'message' => 'Data sampah anorganik manual berhasil dicatat.',
            'data' => $saved,
        ], 201);
    }
}
