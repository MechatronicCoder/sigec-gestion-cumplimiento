<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use RuntimeException;

class RoleUserSeeder extends Seeder
{
    public function run(): void
    {
        $clave = config('app.clave_inicial')
            ?: throw new RuntimeException('Define SIGEC_CLAVE_INICIAL con la contraseña de los usuarios iniciales.');

        $admin = User::firstOrCreate(
            ['email' => 'admin@sigec.local'],
            [
                'name' => 'Administrador SIGEC',
                'password' => $clave,
                'activo' => true,
            ]
        );
        $admin->syncRoles(['admin']);

        $evaluador = User::firstOrCreate(
            ['email' => 'evaluador@sigec.local'],
            [
                'name' => 'Evaluador SIGEC',
                'password' => $clave,
                'activo' => true,
            ]
        );
        $evaluador->syncRoles(['evaluador']);

        $consulta = User::firstOrCreate(
            ['email' => 'consulta@sigec.local'],
            [
                'name' => 'Consulta SIGEC',
                'password' => $clave,
                'activo' => true,
            ]
        );
        $consulta->syncRoles(['consulta']);
    }
}
