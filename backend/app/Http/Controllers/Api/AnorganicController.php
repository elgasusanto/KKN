<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreAnorganicReadingRequest;
use App\Services\AnorganicReadingProcessor;
use App\Services\AnorganicReadingStore;

class AnorganicController extends Controller
{
    public function __construct(
        private AnorganicReadingStore $store,
        private AnorganicReadingProcessor $processor,
    ) {}

    public function storeFromIot(StoreAnorganicReadingRequest $request)
    {
        $reading = $this->store->save([
            ...$this->processor->process($request->validated()),
            'input_source' => 'iot',
            'created_by' => null,
        ]);

        return response()->json(['message' => 'Data sensor diterima', 'data' => $reading], 201);
    }

    public function latest()
    {
        return response()->json(['devices' => $this->store->latest()]);
    }
}