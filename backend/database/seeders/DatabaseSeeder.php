<?php

namespace Database\Seeders;

use App\Models\Dimension;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Los datos iniciales se cargan una sola vez: en los siguientes despliegues se
        // respetan los cambios que hizo el administrador.
        if (Dimension::exists()) {
            return;
        }

        $this->call([
            PermissionRoleSeeder::class,
            RoleUserSeeder::class,
            ChecklistSeeder::class,
        ]);
    }
}
