# Explicación del Código - Para Principiantes

## ¿Qué es una API REST?

Una API REST es como un menú de restaurante que permite a diferentes aplicaciones comunicarse. Tu aplicación expone "endpoints" (direcciones URL) que otros pueden usar para:
- **GET**: Obtener datos (leer)
- **POST**: Crear datos
- **PUT/PATCH**: Actualizar datos
- **DELETE**: Eliminar datos

## Estructura del Proyecto Laravel

```
app/
├── Http/
│   ├── Controllers/      ← Lógica de negocio
│   ├── Requests/         ← Validaciones
│   └── Resources/        ← Formateo de respuestas
└── Models/               ← Representan tablas de BD
```

## 1. Modelo (Task.php)

El modelo representa una tabla en la base de datos:

```php
class Task extends Model
{
    use HasFactory;
    
    // Campos que se pueden llenar masivamente
    protected $fillable = ['title', 'description', 'is_completed'];
    
    // Convertir automáticamente is_completed a boolean
    protected $casts = [
        'is_completed' => 'boolean',
    ];
}
```

**¿Qué hace?**
- Define qué campos de la tabla `tasks` pueden modificarse
- Convierte automáticamente `is_completed` de 1/0 a true/false

## 2. Migración (create_tasks_table.php)

Las migraciones crean las tablas en la base de datos:

```php
Schema::create('tasks', function (Blueprint $table) {
    $table->id();                              // ID autoincremental
    $table->string('title');                   // Texto corto
    $table->text('description')->nullable();   // Texto largo, opcional
    $table->boolean('is_completed')->default(false); // Sí/No
    $table->timestamps();                      // created_at, updated_at
});
```

**¿Qué hace?**
- Crea la tabla `tasks` con 6 columnas
- `nullable()` = puede estar vacío
- `default(false)` = valor por defecto

## 3. Controlador (TaskController.php)

El controlador maneja las peticiones HTTP:

### GET /api/tasks (Listar todas)
```php
public function index(): JsonResponse
{
    $tasks = Task::all();  // Obtiene todas las tareas
    
    return response()->json([
        'success' => true,
        'data' => $tasks
    ], 200);  // 200 = OK
}
```

### POST /api/tasks (Crear nueva)
```php
public function store(Request $request): JsonResponse
{
    // Validar datos
    $validated = $request->validate([
        'title' => 'required|string|max:255',
        'description' => 'nullable|string',
        'is_completed' => 'boolean'
    ]);

    // Crear tarea
    $task = Task::create($validated);

    return response()->json([
        'success' => true,
        'message' => 'Task created successfully',
        'data' => $task
    ], 201);  // 201 = Created
}
```

### GET /api/tasks/{id} (Obtener una)
```php
public function show(string $id): JsonResponse
{
    $task = Task::find($id);

    if (!$task) {
        return response()->json([
            'success' => false,
            'message' => 'Task not found'
        ], 404);  // 404 = Not Found
    }

    return response()->json([
        'success' => true,
        'data' => $task
    ], 200);
}
```

### PUT /api/tasks/{id} (Actualizar)
```php
public function update(Request $request, string $id): JsonResponse
{
    $task = Task::find($id);

    if (!$task) {
        return response()->json([
            'success' => false,
            'message' => 'Task not found'
        ], 404);
    }

    $validated = $request->validate([
        'title' => 'sometimes|required|string|max:255',
        'description' => 'nullable|string',
        'is_completed' => 'boolean'
    ]);

    $task->update($validated);

    return response()->json([
        'success' => true,
        'message' => 'Task updated successfully',
        'data' => $task
    ], 200);
}
```

### DELETE /api/tasks/{id} (Eliminar)
```php
public function destroy(string $id): JsonResponse
{
    $task = Task::find($id);

    if (!$task) {
        return response()->json([
            'success' => false,
            'message' => 'Task not found'
        ], 404);
    }

    $task->delete();

    return response()->json([
        'success' => true,
        'message' => 'Task deleted successfully'
    ], 200);
}
```

## 4. Rutas (api.php)

Define qué URL llama a qué método del controlador:

```php
Route::apiResource('tasks', TaskController::class);
```

**Esto crea automáticamente:**
- `GET /api/tasks` → `index()`
- `POST /api/tasks` → `store()`
- `GET /api/tasks/{id}` → `show($id)`
- `PUT /api/tasks/{id}` → `update($request, $id)`
- `DELETE /api/tasks/{id}` → `destroy($id)`

## 5. Tests (TaskApiTest.php)

Los tests verifican que todo funciona:

```php
/** @test */
public function it_can_create_a_task()
{
    $taskData = [
        'title' => 'Test Task',
        'description' => 'This is a test task',
        'is_completed' => false
    ];

    $response = $this->postJson('/api/tasks', $taskData);

    $response->assertStatus(201)
        ->assertJson([
            'success' => true,
            'message' => 'Task created successfully'
        ]);

    $this->assertDatabaseHas('tasks', [
        'title' => 'Test Task'
    ]);
}
```

**¿Qué hace?**
1. Crea datos de prueba
2. Hace una petición POST
3. Verifica que la respuesta sea 201 (Created)
4. Verifica que el JSON contenga 'success' = true
5. Verifica que la tarea esté en la base de datos

## 6. Docker

### Dockerfile
Define cómo construir la imagen:
```dockerfile
FROM php:8.2-fpm          # Usa PHP 8.2
WORKDIR /var/www/html     # Carpeta de trabajo
COPY . .                  # Copia archivos
RUN composer install      # Instala dependencias
EXPOSE 80                 # Expone puerto 80
```

### docker-compose.yml
Orquesta múltiples contenedores:
```yaml
services:
  app:              # Contenedor de Laravel
    build: .
    ports:
      - "8000:80"
  
  db:               # Contenedor de MySQL
    image: mysql:8.0
    environment:
      MYSQL_DATABASE: laravel_api
```

## 7. GitHub Actions (CI/CD)

Automatiza testing y deployment:

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v3
      
      - name: Run tests
        run: php artisan test
      
  deploy:
    needs: test  # Solo si los tests pasan
    steps:
      - name: Deploy
        run: docker-compose up -d
```

## Códigos de Estado HTTP

- **200 OK**: Petición exitosa
- **201 Created**: Recurso creado exitosamente
- **400 Bad Request**: Datos inválidos
- **404 Not Found**: Recurso no encontrado
- **422 Unprocessable Entity**: Validación falló
- **500 Internal Server Error**: Error del servidor

## Comandos Útiles Explicados

```bash
# Crear una migración
php artisan make:migration create_tasks_table

# Ejecutar migraciones (crear tablas)
php artisan migrate

# Crear un controlador
php artisan make:controller TaskController

# Crear un modelo con migración y factory
php artisan make:model Task -mf

# Ejecutar tests
php artisan test

# Ver todas las rutas
php artisan route:list

# Limpiar caché
php artisan cache:clear

# Entrar a la consola interactiva
php artisan tinker
>>> Task::all()  # Ver todas las tareas
>>> Task::create(['title' => 'Test'])  # Crear una tarea
```

## Flujo de una Petición

1. **Cliente** hace petición → `GET /api/tasks`
2. **Ruta** recibe petición → `routes/api.php`
3. **Controlador** procesa → `TaskController@index`
4. **Modelo** consulta BD → `Task::all()`
5. **Base de datos** devuelve datos
6. **Controlador** formatea respuesta JSON
7. **Cliente** recibe respuesta

```
Cliente → Ruta → Controlador → Modelo → BD
                                   ↓
Cliente ← JSON ← Controlador ← Modelo
```

## Validaciones Comunes

```php
'title' => 'required'              // Obligatorio
'title' => 'string'                // Debe ser texto
'title' => 'max:255'               // Máximo 255 caracteres
'email' => 'email'                 // Formato email válido
'age' => 'integer'                 // Número entero
'age' => 'min:18'                  // Mínimo 18
'description' => 'nullable'        // Puede estar vacío
'is_completed' => 'boolean'        // true o false
'status' => 'in:active,inactive'   // Solo estos valores
```

## Eloquent (ORM de Laravel)

Laravel usa Eloquent para interactuar con la BD sin SQL:

```php
// Obtener todas
Task::all()

// Obtener por ID
Task::find(1)

// Crear
Task::create(['title' => 'Nueva tarea'])

// Actualizar
$task = Task::find(1);
$task->update(['title' => 'Actualizada']);

// Eliminar
Task::destroy(1)

// Consultas más complejas
Task::where('is_completed', true)->get()
Task::where('title', 'like', '%Laravel%')->first()
```

## Próximos Pasos

1. **Aprende PHP básico**: Variables, arrays, funciones
2. **Entiende MVC**: Modelo-Vista-Controlador
3. **Practica SQL**: SELECT, INSERT, UPDATE, DELETE
4. **Experimenta**: Modifica el código y ve qué pasa
5. **Lee la documentación**: https://laravel.com/docs

¡No tengas miedo de romper cosas! Siempre puedes resetear con `docker-compose down -v` y empezar de nuevo.
