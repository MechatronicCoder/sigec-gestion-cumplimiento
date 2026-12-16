<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use RuntimeException;
use Tests\TestCase;

class AccesoUsuariosTest extends TestCase
{
    use RefreshDatabase;

    private function login(User $user)
    {
        return $this->postJson('/api/login', ['email' => $user->email, 'password' => 'password'], ['Origin' => 'http://localhost']);
    }

    public function test_un_usuario_activo_inicia_sesion(): void
    {
        $user = User::factory()->create();

        $this->login($user)->assertOk();
        $this->assertAuthenticatedAs($user);
    }

    public function test_un_usuario_desactivado_no_inicia_sesion(): void
    {
        $this->login(User::factory()->create(['activo' => false]))->assertUnprocessable();
        $this->assertGuest();
    }

    public function test_al_desactivar_un_usuario_su_sesion_abierta_deja_de_servir(): void
    {
        $user = User::factory()->create();
        $this->actingAs($user)->getJson('/api/user')->assertOk();

        $user->update(['activo' => false]);

        $this->getJson('/api/user')->assertUnauthorized();
    }

    public function test_los_usuarios_iniciales_usan_la_clave_configurada(): void
    {
        config(['app.clave_inicial' => 'una-clave-de-prueba']);

        $this->seed(DatabaseSeeder::class);

        $this->assertTrue(Hash::check('una-clave-de-prueba', User::firstWhere('email', 'admin@sigec.local')->password));
    }

    public function test_sin_clave_configurada_no_se_crean_usuarios(): void
    {
        config(['app.clave_inicial' => null]);
        $this->expectException(RuntimeException::class);

        $this->seed(DatabaseSeeder::class);
    }
}
