<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

/**
 * Cierra la sesión de un usuario que fue desactivado después de entrar.
 */
class UsuarioActivo
{
    public function handle(Request $request, Closure $next)
    {
        if ($request->user() && ! $request->user()->activo) {
            Auth::guard('web')->logout();

            throw new AuthenticationException;
        }

        return $next($request);
    }
}
