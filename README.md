# Banks API

API REST construida con **Ruby on Rails (API)** y **PostgreSQL** para la gestión de bancos y sus sucursales.  
La API permite:

- Registrar bancos con múltiples sucursales.  
- Consultar un banco por su ID.  
- Obtener la sucursal más cercana a una ubicación a partir de coordenadas de **latitud y longitud**, utilizando la gema [Geocoder](https://github.com/alexreisner/geocoder) para cálculos de proximidad.  

La **documentación de la API** se genera automáticamente a partir de los tests de integración con **RSpec + Rswag**, garantizando que siempre esté sincronizada con el comportamiento real.

---

## Requerimientos

- Ruby 3.2+
- Rails 7+
- PostgreSQL 13+
- Bundler
- RSpec + Rswag para pruebas y documentación
- Rubocop para linting

---

## Instalación y ejecución

1. **Clonar el repositorio**
   ```bash
   git clone https://github.com/jcbances6/bancos_api.git
   cd bancos_api
   ```

2. **Instalar dependencias**
   ```bash
   bundle install
   ```

3. **Configurar base de datos**

   Luego ejecuta:
   ```bash
   rails db:create db:migrate db:seed
   ```

4. **Levantar el servidor**
   ```bash
   rails s
   ```
   API disponible en http://localhost:3000  

---

## Tests y Swagger

- Correr los tests:
  ```bash
  bundle exec rspec
  ```

- Generar documentación Swagger:
  ```bash
  bundle exec rake rswag:specs:swaggerize
  ```
  Esto genera el archivo: `swagger/v1/swagger.yaml`

- Acceder a Swagger UI en el navegador:  
  URL: http://localhost:3000/api-docs  

---

## Endpoints principales

### Crear un banco
```http
POST /api/v1/banks
```
```json
{
  "bank": {
    "name": "BCP",
    "branches_attributes": [
      { "address": "Av. Arequipa 789, Lima", "latitude": -12.0689, "longitude": -77.0337 },
      { "address": "Av. Larco 123, Miraflores", "latitude": -12.1250, "longitude": -77.0300 }
    ]
  }
}
```

### Consultar un banco
```http
GET /api/v1/banks/{id}
```

### Sucursal más cercana de un banco
```http
GET /api/v1/banks/{id}/nearest?lat=-12.05&lng=-77.04
```

---

## Estilo de código

Este proyecto usa **Rubocop** para mantener un estilo consistente:

```bash
bundle exec rubocop -a
```

Configurable en `.rubocop.yml`.

---

## Consideraciones para producción

- **Base de datos geoespacial**: usar PostGIS en lugar de floats para consultas más rápidas y precisas, con índices GIST en coordenadas.
- **Caché**: cachear resultados frecuentes en Redis para reducir carga de la DB.
- **Rate limiting**: usar Rack::Attack para proteger la API contra abusos.
- **Seguridad**:  exponer los endpoints solo por HTTPS y con autenticación (API keys o JWT).
- **Monitoreo**: registrar métricas de latencia y de casos >10 km para detectar sucursales faltantes y envíar correos en tareas de segundo plano usando sidekiq.
- **Escalabilidad**: colocar la API detrás de Nginx/HAProxy, con balanceo y despliegue en contenedores utilizando docker o kamal.

---

## Notas
- API versionada bajo `/api/v1`  
- Documentación Swagger se genera desde specs de Rswag  
- Seeds iniciales con bancos de ejemplo (`db/seeds.rb`)  

Autor: Juan Carlos Bances  
Fecha: Octubre 2025  
