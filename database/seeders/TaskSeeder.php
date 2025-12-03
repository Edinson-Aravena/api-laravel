<?php

namespace Database\Seeders;

use App\Models\Task;
use Illuminate\Database\Seeder;

class TaskSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Crear tareas de ejemplo
        Task::create([
            'title' => 'Completar documentación de la API',
            'description' => 'Documentar todos los endpoints y sus respuestas',
            'is_completed' => false
        ]);

        Task::create([
            'title' => 'Configurar CI/CD',
            'description' => 'Implementar GitHub Actions para testing y deployment',
            'is_completed' => true
        ]);

        Task::create([
            'title' => 'Escribir tests automatizados',
            'description' => 'Crear tests para todos los endpoints de la API',
            'is_completed' => true
        ]);

        Task::create([
            'title' => 'Dockerizar aplicación',
            'description' => 'Crear Dockerfile y docker-compose.yml',
            'is_completed' => true
        ]);

        Task::create([
            'title' => 'Implementar validaciones',
            'description' => 'Agregar validaciones a todos los formularios',
            'is_completed' => false
        ]);

        // Crear 10 tareas aleatorias adicionales
        Task::factory()->count(10)->create();
    }
}
