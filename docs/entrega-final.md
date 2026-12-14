# Presentación escrita de TaskFlow

## 1. Proyecto

- **Repositorio:** https://github.com/Joycesolis12/TaskFlow
- **APK:** [Descargar APK de TaskFlow v1.0.0](https://github.com/Joycesolis12/TaskFlow/releases/tag/v1.0.0)
- **Problema que resuelve:** TaskFlow permite organizar las actividades académicas de manera sencilla. Facilita el registro, la consulta y el seguimiento de tareas pendientes y completadas.
- **Usuario objetivo:** Estudiantes universitarios que necesitan organizar sus actividades académicas.
- **Historial:** El repositorio cuenta con al menos 16 commits correspondientes al desarrollo del curso.

## 2. Resultado de la aplicación

### Listado remoto de tareas

![Listado remoto de tareas](capturas/01-lista.png)

La pantalla muestra las tareas obtenidas desde la API y permite consultar su estado.

### Detalle de una tarea

![Detalle de una tarea](capturas/02-detalle.png)

Al seleccionar una tarea, el usuario puede consultar su título, descripción, prioridad y estado.

### Formulario y validación

![Formulario y validación](capturas/03-formulario.png)

El formulario valida los campos obligatorios antes de permitir el registro de una tarea.

### Error recuperable y Reintentar

![Error recuperable y Reintentar](capturas/04-error.png)

Cuando ocurre un problema de conexión, la aplicación muestra un mensaje de error y permite reintentar la carga de las tareas.

## 3. Cómo funciona

- **Arquitectura:** Se utiliza MVVM con el flujo View → ViewModel → Repository → TaskApiService → API. Provider permite gestionar el estado y separar la interfaz de la lógica de negocio.

- **API y endpoints utilizados:** JSONPlaceholder (https://jsonplaceholder.typicode.com), mediante las siguientes operaciones:

  | Método | Endpoint | Función |
  |---|---|---|
  | GET | /todos?userId=2 | Consultar tareas |
  | POST | /todos | Crear una tarea |
  | PATCH | /todos/{id} | Actualizar una tarea |
  | DELETE | /todos/{id} | Eliminar una tarea |

- **Flujo comprobado:** Se verificó el listado remoto, la consulta del detalle, la validación del formulario y la recuperación ante errores de conexión en la aplicación instalada mediante el APK release.

- **Pruebas:** El comando flutter analyze finalizó sin errores y flutter test obtuvo 11 pruebas aprobadas.

- **Limitación conocida:** JSONPlaceholder simula las operaciones de escritura, por lo que los cambios no se almacenan permanentemente en el servidor. Las modificaciones de las tareas se mantienen temporalmente en memoria, mientras que el nombre del usuario se conserva localmente mediante SharedPreferences.

- **Compilación e instalación:** Se generó correctamente el APK mediante flutter build apk --release y se instaló en un dispositivo Android físico para comprobar su funcionamiento.

