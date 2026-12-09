import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  late TasksViewModel model;

  setUp(() async {
    model = TasksViewModel(
      FakeTaskRepository([
        Task(
          id: 1,
          title: 'Estudiar Flutter',
          description: 'Repasar el codelab',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
        Task(
          id: 2,
          title: 'Practicar Flutter',
          description: 'Realizar ejercicios',
          priority: 'Media',
          isCompleted: true,
          userId: 1,
        ),
        Task(
          id: 3,
          title: 'Preparar informe',
          description: 'Guardar evidencias',
          priority: 'Media',
          isCompleted: false,
          userId: 1,
        ),
      ]),
    );

    await model.loadTasks();
  });

  tearDown(() {
    model.dispose();
  });

  test('Busqueda sin distinguir mayusculas', () {
    model.setQuery('flutter');

    final lowerResults = model.visibleTasks.map((task) => task.id).toList();

    model.setQuery(' FLUTTER ');

    expect(model.visibleTasks.length, 2);
    expect(model.visibleTasks.map((task) => task.id).toList(), lowerResults);
    expect(model.tasks.length, 3);
  });

  test('Filtro de tareas pendientes', () {
    model.setOnlyPending(true);

    expect(model.visibleTasks.length, 2);

    expect(model.visibleTasks.every((task) => !task.isCompleted), isTrue);
  });

  test('Busqueda y filtro combinados', () {
    model.setQuery('flutter');
    model.setOnlyPending(true);

    expect(model.visibleTasks.length, 1);
    expect(model.visibleTasks.first.title, 'Estudiar Flutter');
  });

  test('Cero coincidencias conserva lista original', () {
    model.setQuery('zzzz9999');

    expect(model.visibleTasks, isEmpty);
    expect(model.tasks.length, 3);
  });

  test('Limpiar filtros recupera todas las tareas', () {
    model.setQuery('flutter');
    model.setOnlyPending(true);

    model.clearFilters();

    expect(model.query, isEmpty);
    expect(model.onlyPending, isFalse);
    expect(model.visibleTasks.length, 3);
    expect(model.tasks.length, 3);
  });
}
