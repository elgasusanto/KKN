<?php

namespace App\Http\Middleware;

use App\Models\User;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureUserHasRole
{
    /**
     * Handle an incoming request.
     *
     * @param  Closure(Request): (Response)  $next
     */
    public function handle(Request $request, Closure $next, string ...$roles): Response
    {
        $user = $request->user();

        if (! $user) {
            return response()->json([
                'status' => 'error',
                'message' => 'Silakan login terlebih dahulu.',
            ], 401);
        }

        if ($roles !== [] && ! in_array($user->role ?? User::ROLE_VIEWER, $roles, true)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Akses ditolak. Hanya admin atau petugas yang dapat mencatat data anorganik.',
            ], 403);
        }

        return $next($request);
    }
}
