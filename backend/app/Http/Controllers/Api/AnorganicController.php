<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreAnorganicReadingRequest;
use App\Services\AnorganicReadingProcessor;
use App\Services\AnorganicReadingStore;
use Illuminate\Http\JsonResponse;

class AnorganicController extends Controller
{
    public function __construct(
        private readonly AnorganicReadingProcessor $processor,
        private readonly AnorganicReadingStore $store,
    ) {}

    public function store(StoreAnorganicReadingRequest $request): JsonResponse
    {
        $processed = $this->processor->process($request->validated());
        $saved = $this->store->save($processed);

        return response()->json([
            'status' => 'success',
            'message' => 'Data sampah anorganik manual berhasil dicatat.',
            'data' => $saved,
        ], 201);
    }
}
