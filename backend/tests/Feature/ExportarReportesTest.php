<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\PermissionRoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ExportarReportesTest extends TestCase
{
    use RefreshDatabase;

    public function test_el_administrador_descarga_la_auditoria_en_pdf(): void
    {
        $this->seed(PermissionRoleSeeder::class);
        $admin = User::factory()->create()->assignRole('admin');

        $this->actingAs($admin)->get('/api/auditoria/exportar-pdf')
            ->assertOk()
            ->assertHeader('Content-Type', 'application/pdf');
    }

    public function test_el_rol_consulta_no_descarga_la_auditoria(): void
    {
        $this->seed(PermissionRoleSeeder::class);
        $consulta = User::factory()->create()->assignRole('consulta');

        $this->actingAs($consulta)->get('/api/auditoria/exportar-pdf')->assertForbidden();
    }
}
