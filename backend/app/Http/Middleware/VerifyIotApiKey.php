<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class VerifyIotApiKey
{
    public function handle(Request $request, Closure $next, string $channel = 'organic')
    {
        $expected = (string) config("iot.{$channel}_api_key");
        $given = (string) $request->header('X-API-Key');

        if ($expected === '' || ! hash_equals($expected, $given)) {
            return response()->json(['message' => 'API key salah'], 401);
        }

        return $next($request);
    }
}