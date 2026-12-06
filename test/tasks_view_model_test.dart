import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('Lista vacia despues de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    addTearDown(model.dispose);

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
    expect(model.isLoading, isFalse);
    expect(model.tasks, isEmpty);
  });

  test('ViewModel controla un error del repositorio', () async {
    final model = TasksViewModel(FakeTaskRepository([], shouldFail: true));

    addTearDown(model.dispose);

    await model.loadTasks();

    expect(model.errorMessage, isNotNull);
    expect(model.isLoading, isFalse);
    expect(model.tasks, isEmpty);
  });
}
