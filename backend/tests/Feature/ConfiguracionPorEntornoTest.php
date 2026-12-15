<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

/**
 * La aplicación debe funcionar en cualquier dominio sin cambiar el código.
 */
class ConfiguracionPorEntornoTest extends TestCase
{
    use RefreshDatabase;

    public function test_el_login_funciona_en_cualquier_dominio_propio(): void
    {
        $user = User::factory()->create(['activo' => true]);

        $response = $this->postJson('https://sigec.example.com/api/login', [
            'email' => $user->email,
            'password' => 'password',
        ], ['Origin' => 'https://sigec.example.com']);

        $response->assertOk()->assertJsonPath('user.id', $user->id);
        $this->assertAuthenticatedAs($user);
    }

    public function test_detras_de_un_proxy_https_las_urls_se_generan_con_https(): void
    {
        Route::get('/_url', fn (Request $request) => $request->root());

        $this->get('http://sigec.example.com/_url', ['X-Forwarded-Proto' => 'https'])
            ->assertContent('https://sigec.example.com');
        $this->get('http://sigec.example.com/_url')
            ->assertContent('http://sigec.example.com');
    }
}
