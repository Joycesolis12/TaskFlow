# TaskFlow

Aplicación móvil desarrollada con Flutter para organizar
las actividades académicas de estudiantes universitarios.

## Problema y usuario objetivo

Los estudiantes universitarios necesitan organizar sus
actividades, identificar tareas pendientes y dar seguimiento
a sus entregas académicas.

TaskFlow proporciona una interfaz sencilla para administrar
estas actividades.

## Funcionalidades

- Consulta de tareas mediante una API REST.
- Listado y detalle de tareas.
- Creación, edición y eliminación de actividades.
- Validación de formularios.
- Cambio de estado entre pendiente y completada.
- Manejo de errores y reintento de carga.
- Búsqueda por título sin distinguir mayúsculas.
- Filtro de tareas pendientes.
- Combinación y limpieza de filtros.
- Preferencias locales del usuario.
- Indicadores de estado y accesibilidad básica.

## Requisitos

- Flutter SDK 3.47.8 (versión utilizada).
- Dart SDK 3.13.7 compatible con pubspec.yaml.
- Android SDK.
- Android Studio o Visual Studio Code.
- Git.
- Teléfono Android o emulador.
- Conexión a internet para consultar la API.

## Instalación y ejecución

Clonar el repositorio:

```bash
git clone https://github.com/Joycesolis12/TaskFlow.git
cd taskflow
```

Verificar el entorno:

```bash
flutter doctor
```

Instalar las dependencias:

```bash
flutter pub get
```

Conectar un dispositivo Android o iniciar un emulador:

```bash
flutter devices
```

Ejecutar la aplicación:

```bash
flutter run
```

No se requieren claves privadas ni tokens para utilizar
JSONPlaceholder.

## Arquitectura

TaskFlow utiliza MVVM, Repository y Provider.

```text
View
  |
ViewModel
  |
Repository
  |
TaskApiService
  |
JSONPlaceholder API
```

- View: presenta la interfaz y recibe las acciones del usuario.
- ViewModel: administra estados, filtros y lógica de presentación.
- Repository: administra el acceso y los cambios de los datos.
- TaskApiService: realiza las solicitudes HTTP mediante Dio.
- Model: representa las tareas mediante objetos Task.

## Estructura del proyecto

```text
lib/
|-- main.dart
|-- app/
|   |-- taskflow_app.dart
|-- core/
|   |-- app_theme.dart
|   |-- settings_screen.dart
|   |-- task_failure.dart
|   |-- user_preferences.dart
|-- features/
    |-- tasks/
        |-- data/
        |   |-- local_task_repository.dart
        |   |-- remote_task_repository.dart
        |   |-- task_api_service.dart
        |   |-- task_repository.dart
        |-- domain/
        |   |-- task.dart
        |-- presentation/
            |-- tasks_view_model.dart
            |-- task_detail_screen.dart
            |-- task_form_screen.dart
            |-- task_list_screen.dart
            |-- task_search_controls.dart
```

El punto de entrada es main.dart, donde se configura
RemoteTaskRepository y se proporciona TasksViewModel
mediante ChangeNotifierProvider.

## Archivos principales

| Archivo | Responsabilidad |
|---|---|
| main.dart | Inicialización de la aplicación |
| taskflow_app.dart | Navegación y configuración general |
| task.dart | Modelo de datos |
| task_repository.dart | Contrato del repositorio |
| remote_task_repository.dart | Gestión de datos remotos y cambios temporales |
| local_task_repository.dart | Repositorio local de prueba |
| task_api_service.dart | Solicitudes HTTP |
| tasks_view_model.dart | Estados y lógica de presentación |
| task_list_screen.dart | Listado de tareas |
| task_detail_screen.dart | Detalle de una tarea |
| task_form_screen.dart | Formulario de tareas |
| task_search_controls.dart | Controles de búsqueda y filtros |
| task_failure.dart | Representación de errores |
| user_preferences.dart | Persistencia de preferencias |
| settings_screen.dart | Configuración del usuario |
| app_theme.dart | Apariencia de la aplicación |

## Navegación

| Ruta | Pantalla |
|---|---|
| / | Lista de tareas |
| /task/:id | Detalle de tarea |
| /new | Formulario de creación |
| /settings | Configuración |

La navegación se administra mediante go_router.

## Dependencias principales

| Dependencia | Uso |
|---|---|
| provider | Gestión de estado |
| go_router | Navegación |
| dio | Comunicación HTTP |
| shared_preferences | Preferencias locales |
| flutter_test | Pruebas automatizadas |
| flutter_lints | Análisis estático |

## API REST

URL base: https://jsonplaceholder.typicode.com

La aplicación consulta las tareas correspondientes
al usuario con identificador 2.

| Método | Endpoint | Operación |
|---|---|---|
| GET | /todos?userId=2 | Consultar tareas |
| POST | /todos | Crear una tarea |
| PATCH | /todos/:id | Actualizar una tarea |
| DELETE | /todos/:id | Eliminar una tarea |

Ejemplo de respuesta JSON:

```json
{
  "userId": 2,
  "id": 21,
  "title": "Ejemplo de tarea",
  "completed": false
}
```

El modelo Task contiene:

- id: identificador entero.
- title: título.
- description: descripción.
- priority: prioridad.
- isCompleted: estado.
- userId: identificador del usuario.

El campo completed de la API se convierte en isCompleted.

Cuando la API no proporciona descripción o prioridad,
se utilizan los valores Sin descripción (API) y
Sin prioridad (API).

## Manejo de errores

El servicio HTTP establece tiempos de conexión y
recepción de 10 segundos.

El repositorio transforma los errores de carga en mensajes
comprensibles, incluyendo problemas de conexión,
tiempos de espera, respuestas HTTP y datos inesperados.

La pantalla de listado permite reintentar una carga fallida.

## API y limitaciones

JSONPlaceholder es una API pública de demostración.

Las solicitudes POST, PATCH y DELETE simulan operaciones.
No garantizan cambios permanentes en el servidor.

RemoteTaskRepository conserva temporalmente en memoria
las tareas creadas, actualizadas y eliminadas.

Las tareas nuevas utilizan identificadores locales.
Las operaciones remotas sobre esos identificadores
pueden producir errores HTTP.

El cambio de estado mediante save se conserva en memoria.

Los cambios temporales pueden perderse al cerrar
completamente y reiniciar la aplicación.

La descripción y prioridad son campos adicionales del
modelo local y no forman parte del contrato estándar
de JSONPlaceholder.

TaskFlow no implementa autenticación real ni almacena
contraseñas o tokens.

## Preferencias del usuario

Se utiliza SharedPreferencesAsync para almacenar
el nombre mediante la clave user_name.

El nombre inicial es Estudiante y puede modificarse
desde la pantalla de configuración.

Esta preferencia se conserva al reiniciar la aplicación.

## Búsqueda y filtros

La búsqueda se realiza por título sin distinguir
mayúsculas y minúsculas.

El filtro Solo pendientes permite visualizar únicamente
las tareas que no están completadas.

Ambos filtros pueden combinarse y limpiarse.

La lista original se conserva y los filtros no requieren
nuevas solicitudes HTTP.

## Pruebas y calidad

Ejecutar desde la raíz del proyecto:

```bash
dart format lib test
flutter analyze
flutter test
```

Archivos de pruebas:

- tasks_view_model_test.dart
- task_filters_test.dart
- task_model_test.dart
- task_widgets_test.dart
- widget_test.dart

El archivo fake_task_repository.dart proporciona
un repositorio simulado para las pruebas.

Se comprueban el modelo, los estados del ViewModel,
el manejo de errores, los widgets y los filtros.

Resultado de la revisión inicial de la sesión 15:

- Análisis estático sin errores.
- 11 pruebas automatizadas aprobadas.

## Capturas de funcionamiento

### Lista de tareas

![Lista](evidencias/sesion_15/01_lista_tareas.png)

### Detalle de tarea

![Detalle](evidencias/sesion_15/02_detalle_tarea.png)

### Formulario

![Formulario](evidencias/sesion_15/03_formulario.png)

### Manejo de errores

![Errores](evidencias/sesion_15/04_manejo_errores.png)

### Búsqueda y filtros

![Filtros](evidencias/sesion_15/06_busqueda_filtros.png)

### Configuración

![Configuración](evidencias/sesion_15/07_configuracion.png)

## Proyecto académico

Proyecto incremental desarrollado durante el curso
de Flutter, aplicando arquitectura, navegación,
consumo de servicios REST, pruebas y buenas prácticas.

<details>
<summary>Historial de sesiones anteriores</summary>

Las siguientes notas corresponden a etapas anteriores del desarrollo y pueden contener información histórica.

## Alcance de TaskFlow

### Problema
Los estudiantes universitarios necesitan organizar sus actividades académicas, identificar las tareas pendientes y dar seguimiento a sus entregas.

### Usuario objetivo
Estudiantes universitarios que desean administrar sus tareas académicas de manera sencilla.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero visualizar mis tareas para organizar mis actividades.
   - Criterio: la lista muestra el título, la prioridad y el estado de cada tarea.

2. Como estudiante, quiero consultar el detalle de una tarea para conocer su información.
   - Criterio: al seleccionar una tarjeta, se muestra su descripción, prioridad, estado y usuario.

3. Como estudiante, quiero crear nuevas tareas para registrar mis actividades pendientes.
   - Criterio: el formulario permite guardar una tarea válida y visualizarla en el listado.

4. Como estudiante, quiero editar mis tareas para actualizar su información.
   - Criterio: los cambios guardados aparecen en el listado y en el detalle.

5. Como estudiante, quiero eliminar tareas que ya no necesito.
   - Criterio: después de confirmar la eliminación, la tarea desaparece del listado.

### Modelo de datos

La entidad Task contiene:

- id: identificador único de tipo entero.
- title: título de la tarea.
- description: descripción de la actividad.
- priority: prioridad Alta, Media o Baja.
- isCompleted: estado completada o pendiente.
- userId: identificador del usuario propietario.

### Pantallas previstas

1. Lista de tareas: muestra las actividades registradas.
2. Detalle de tarea: presenta la información completa de una actividad.
3. Formulario de tarea: permitirá crear y editar actividades.

### Requisitos funcionales

- Visualizar el listado de tareas.
- Consultar el detalle de una tarea.
- Crear nuevas tareas.
- Editar tareas existentes.
- Eliminar tareas.

### Requisitos no funcionales

- La interfaz debe ser sencilla y comprensible.
- La navegación debe permitir regresar al listado.
- Si una tarea no existe, la aplicación debe mostrar un mensaje.
- El código debe mantener una estructura organizada.

### Contrato de API previsto

GET /tasks - Consultar todas las tareas.

GET /tasks/:id - Consultar una tarea específica.

POST /tasks - Registrar una nueva tarea.

PATCH /tasks/:id - Actualizar una tarea.

DELETE /tasks/:id - Eliminar una tarea.

La API se integrará en sesiones posteriores.
Actualmente TaskFlow utiliza datos locales de prueba.

## API de tareas - Sesión 7

TaskFlow utiliza la API REST pública JSONPlaceholder para consultar tareas mediante HTTP.

### Configuración de la API

- URL base: https://jsonplaceholder.typicode.com
- Endpoint: /todos
- Método HTTP: GET
- Parámetro de consulta: userId=2
- URL de consulta: https://jsonplaceholder.typicode.com/todos?userId=2
- Cliente HTTP: Dio
- Formato de respuesta: JSON

### Datos recibidos

La API proporciona los siguientes campos:

- userId: identificador del usuario.
- id: identificador de la tarea.
- title: título de la tarea.
- completed: indica si la tarea está completada.

### Adaptación al modelo Task

TaskFlow convierte la respuesta JSON en objetos Task mediante el método fromJson().

Como la API no proporciona descripción ni prioridad, la aplicación utiliza los valores:

- Descripción: Sin descripción (API).
- Prioridad: Sin prioridad (API).

El campo completed se convierte en isCompleted.

### Arquitectura utilizada

La aplicación mantiene la arquitectura MVVM y Provider.

El recorrido de los datos es:

TaskApiService -> RemoteTaskRepository -> TasksViewModel -> TaskListScreen

TaskApiService realiza la consulta HTTP mediante Dio.

RemoteTaskRepository obtiene y administra las tareas recibidas.

TasksViewModel controla la carga, los errores y la actualización de los datos mediante notifyListeners().

TaskListScreen presenta las tareas en pantalla.

### Funcionamiento

Se configuró el usuario 2 para comprobar la consulta de tareas diferentes a las del ejemplo inicial.

La aplicación permite consultar el listado, abrir el detalle y cambiar el estado de una tarea.

Los cambios de estado se guardan temporalmente en memoria. No se envían al servidor y desaparecen al reiniciar la aplicación.

Las cinco tareas locales de la sesión anterior se conservan como respaldo en LocalTaskRepository.

## Sesion 13 - Preferencias y persistencia ligera

TaskFlow permite guardar el nombre del usuario mediante
SharedPreferencesAsync y la clave user_name.

- Nombre inicial: Estudiante.
- Lectura y escritura asincrona.
- Pantalla de configuracion mediante la ruta /settings.
- Recuperacion del nombre al reiniciar la aplicacion.
- Validacion para evitar nombres vacios.

El nombre es una preferencia local no sensible.
No representa una sesion autenticada y no se almacenan
contrasenas ni tokens de autenticacion.


## Sesion 14 - Busqueda, filtros y accesibilidad

Se incorporaron las siguientes funcionalidades:

- Busqueda por titulo sin distinguir mayusculas.
- Filtro de tareas pendientes.
- Combinacion de busqueda y estado.
- Boton Limpiar filtros.
- Mensaje cuando no existen coincidencias.
- Contador de tareas visibles y totales.
- Etiquetas accesibles e indicadores de estado.
- Cinco pruebas unitarias adicionales.

La lista visible se calcula desde la lista original.
Los filtros no eliminan tareas ni realizan nuevas
consultas a la API.


</details>
