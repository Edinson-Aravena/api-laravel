# API de Gestión de Tareas - Laravel

Una API RESTful completa para gestionar tareas, construida con Laravel y dockerizada con CI/CD automatizado.

## 🚀 Características

- **CRUD completo** de tareas
- **Validación** de datos
- **Tests automatizados** (PHPUnit)
- **Docker** y Docker Compose
- **CI/CD** con GitHub Actions
- **Base de datos** MySQL
- **API RESTful** siguiendo estándares

## 📋 Requisitos

- PHP 8.2+
- Composer
- Docker y Docker Compose (para desarrollo con contenedores)
- MySQL 8.0+ (si no usas Docker)

## ⚙️ Instalación

### Opción 1: Con Docker (Recomendado)

```bash
# 1. Clonar el repositorio
git clone https://github.com/Edinson-Aravena/api-laravel.git
cd api-laravel

# 2. Copiar archivo de entorno
cp .env.example .env

# 3. Construir y levantar contenedores
docker-compose up -d --build

# 4. Instalar dependencias
docker-compose exec app composer install

# 5. Generar clave de aplicación
docker-compose exec app php artisan key:generate

# 6. Ejecutar migraciones
docker-compose exec app php artisan migrate

# 7. (Opcional) Ejecutar seeders
docker-compose exec app php artisan db:seed
```

La API estará disponible en `http://localhost:8000`  
PHPMyAdmin en `http://localhost:8080`

### Opción 2: Sin Docker

```bash
# 1. Clonar el repositorio
git clone https://github.com/Edinson-Aravena/api-laravel.git
cd api-laravel

# 2. Instalar dependencias
composer install

# 3. Copiar archivo de entorno
cp .env.example .env

# 4. Configurar base de datos en .env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=laravel_api
DB_USERNAME=tu_usuario
DB_PASSWORD=tu_password

# 5. Generar clave de aplicación
php artisan key:generate

# 6. Ejecutar migraciones
php artisan migrate

# 7. Iniciar servidor
php artisan serve
```

La API estará disponible en `http://localhost:8000`

## 📚 Endpoints de la API

### Base URL
```
http://localhost:8000/api
```

### Endpoints disponibles

#### 1. Listar todas las tareas
```http
GET /api/tasks
```

**Respuesta exitosa (200):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "title": "Completar proyecto Laravel",
      "description": "Implementar API RESTful con CI/CD",
      "is_completed": false,
      "created_at": "2025-12-03T10:00:00.000000Z",
      "updated_at": "2025-12-03T10:00:00.000000Z"
    }
  ]
}
```

#### 2. Crear una nueva tarea
```http
POST /api/tasks
Content-Type: application/json
```

**Body:**
```json
{
  "title": "Nueva tarea",
  "description": "Descripción de la tarea",
  "is_completed": false
}
```

**Respuesta exitosa (201):**
```json
{
  "success": true,
  "message": "Task created successfully",
  "data": {
    "id": 2,
    "title": "Nueva tarea",
    "description": "Descripción de la tarea",
    "is_completed": false,
    "created_at": "2025-12-03T10:30:00.000000Z",
    "updated_at": "2025-12-03T10:30:00.000000Z"
  }
}
```

**Validaciones:**
- `title`: requerido, string, máximo 255 caracteres
- `description`: opcional, string
- `is_completed`: opcional, boolean (por defecto: false)

#### 3. Obtener una tarea específica
```http
GET /api/tasks/{id}
```

**Respuesta exitosa (200):**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "title": "Completar proyecto Laravel",
    "description": "Implementar API RESTful con CI/CD",
    "is_completed": false,
    "created_at": "2025-12-03T10:00:00.000000Z",
    "updated_at": "2025-12-03T10:00:00.000000Z"
  }
}
```

**Respuesta de error (404):**
```json
{
  "success": false,
  "message": "Task not found"
}
```

#### 4. Actualizar una tarea
```http
PUT /api/tasks/{id}
Content-Type: application/json
```

**Body (todos los campos son opcionales):**
```json
{
  "title": "Tarea actualizada",
  "description": "Nueva descripción",
  "is_completed": true
}
```

**Respuesta exitosa (200):**
```json
{
  "success": true,
  "message": "Task updated successfully",
  "data": {
    "id": 1,
    "title": "Tarea actualizada",
    "description": "Nueva descripción",
    "is_completed": true,
    "created_at": "2025-12-03T10:00:00.000000Z",
    "updated_at": "2025-12-03T11:00:00.000000Z"
  }
}
```

#### 5. Eliminar una tarea
```http
DELETE /api/tasks/{id}
```

**Respuesta exitosa (200):**
```json
{
  "success": true,
  "message": "Task deleted successfully"
}
```

## 🧪 Ejecutar Tests

### Con Docker
```bash
docker-compose exec app php artisan test
```

### Sin Docker
```bash
php artisan test
```

### Tests específicos
```bash
# Tests de features
php artisan test --testsuite=Feature

# Tests unitarios
php artisan test --testsuite=Unit

# Test específico
php artisan test --filter TaskApiTest
```

## 🔄 CI/CD

El proyecto incluye dos workflows de GitHub Actions:

### 1. Pipeline CI/CD (`ci-cd.yml`)
- **Trigger**: Push a master/main/develop o Pull Request
- **Jobs**:
  - **Test**: Ejecuta tests con PHPUnit
  - **Build**: Construye imagen Docker (solo en master/main)
  - **Deploy**: Despliega a producción (solo en master/main)

### 2. Code Quality (`code-quality.yml`)
- **Trigger**: Push a master/main/develop o Pull Request
- **Jobs**:
  - **PHPStan**: Análisis estático de código
  - **Pint**: Verificación de estilo de código Laravel

### Configurar Secrets en GitHub

Para que el CI/CD funcione, configura estos secrets en tu repositorio:

1. Ve a Settings → Secrets and variables → Actions
2. Agrega los siguientes secrets:
   - `DOCKER_USERNAME`: Tu usuario de Docker Hub
   - `DOCKER_PASSWORD`: Tu token de Docker Hub
   - `SERVER_HOST`: IP o dominio de tu servidor
   - `SERVER_USERNAME`: Usuario SSH del servidor
   - `SERVER_SSH_KEY`: Clave privada SSH

## 🐳 Comandos Docker útiles

```bash
# Ver logs
docker-compose logs -f app

# Acceder al contenedor
docker-compose exec app bash

# Detener contenedores
docker-compose down

# Reconstruir contenedores
docker-compose up -d --build

# Ver estado de contenedores
docker-compose ps
```

## 📁 Estructura del Proyecto

```
api-laravel/
├── app/
│   ├── Http/
│   │   ├── Controllers/
│   │   │   └── TaskController.php
│   │   ├── Requests/
│   │   │   ├── StoreTaskRequest.php
│   │   │   └── UpdateTaskRequest.php
│   │   └── Resources/
│   │       └── TaskResource.php
│   └── Models/
│       └── Task.php
├── database/
│   ├── factories/
│   │   └── TaskFactory.php
│   └── migrations/
│       └── 2025_12_03_071904_create_tasks_table.php
├── tests/
│   └── Feature/
│       └── TaskApiTest.php
├── docker/
│   ├── nginx/
│   ├── php/
│   └── supervisor/
├── .github/
│   └── workflows/
│       ├── ci-cd.yml
│       └── code-quality.yml
├── Dockerfile
├── docker-compose.yml
└── README.md
```

## 🛠️ Tecnologías Utilizadas

- **Framework**: Laravel 11
- **Base de datos**: MySQL 8.0
- **Servidor web**: Nginx
- **Containerización**: Docker & Docker Compose
- **CI/CD**: GitHub Actions
- **Tests**: PHPUnit
- **PHP**: 8.2

## 📝 Ejemplos de uso con cURL

```bash
# Listar tareas
curl http://localhost:8000/api/tasks

# Crear tarea
curl -X POST http://localhost:8000/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title":"Mi tarea","description":"Descripción","is_completed":false}'

# Obtener tarea específica
curl http://localhost:8000/api/tasks/1

# Actualizar tarea
curl -X PUT http://localhost:8000/api/tasks/1 \
  -H "Content-Type: application/json" \
  -d '{"title":"Tarea actualizada","is_completed":true}'

# Eliminar tarea
curl -X DELETE http://localhost:8000/api/tasks/1
```

## 🤝 Contribuir

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto es de código abierto bajo la licencia MIT.

## 👨‍💻 Autor

Edinson Aravena - [GitHub](https://github.com/Edinson-Aravena)

## 🙏 Agradecimientos

- Laravel Framework
- Docker
- GitHub Actions
