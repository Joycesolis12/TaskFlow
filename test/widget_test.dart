import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:taskflow/features/tasks/data/local_task_repository.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';

void main() {
  testWidgets('TaskFlow carga y muestra las tareas locales', (tester) async {
    final repository = LocalTaskRepository();

    await repository.createTask(
      'Estudiar Flutter',
      'Repasar la sesion 11',
      'Alta',
    );

    await repository.createTask(
      'Realizar practica',
      'Comprobar el manejo de errores',
      'Media',
    );

    await repository.createTask(
      'Revisar codigo',
      'Verificar el funcionamiento',
      'Alta',
    );

    await repository.createTask(
      'Preparar evidencias',
      'Tomar capturas de pantalla',
      'Media',
    );

    await repository.createTask(
      'Subir a GitHub',
      'Guardar los cambios del proyecto',
      'Alta',
    );

    final viewModel = TasksViewModel(repository);

    await viewModel.loadTasks();

    expect(viewModel.errorMessage, isNull);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.tasks.length, 5);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: viewModel,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Estudiar Flutter'),
      100,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Estudiar Flutter'), findsOneWidget);
    expect(find.text('Buscar por título'), findsOneWidget);
    expect(find.text('Solo pendientes'), findsOneWidget);
    expect(find.text('Limpiar filtros'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
  });
}
