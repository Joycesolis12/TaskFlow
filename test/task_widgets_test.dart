import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('Formulario pide un titulo', (tester) async {
    final repository = FakeTaskRepository([]);
    final model = TasksViewModel(repository);

    addTearDown(model.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );

    await tester.pumpAndSettle();

    final saveButton = find.text('Guardar');

    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Escribe un t\u00edtulo.'), findsOneWidget);

    expect(repository.items, isEmpty);
  });

  testWidgets('Lista muestra estado vacio', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));

    addTearDown(model.dispose);

    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No hay tareas disponibles.'), findsOneWidget);
  });
}
