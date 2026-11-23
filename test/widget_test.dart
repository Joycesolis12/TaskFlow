import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/features/tasks/data/local_task_repository.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

void main() {
  testWidgets('TaskFlow carga y muestra las tareas locales', (tester) async {
    final viewModel = TasksViewModel(LocalTaskRepository());

    await viewModel.loadTasks();

    expect(viewModel.errorMessage, isNull);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.tasks.length, 5);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: viewModel,
        child: const TaskFlowApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(Card), findsWidgets);
  });
}
