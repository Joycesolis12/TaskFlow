import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TasksViewModel>().loadTasks();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
        actions: [
          IconButton(
            onPressed: viewModel.loadTasks,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar tareas',
          ),
        ],
      ),
      body: _buildBody(viewModel),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final draft = await context.push<TaskDraft>('/new');

          if (!context.mounted || draft == null) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Formulario válido: ${draft.title}')),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
    );
  }

  Widget _buildBody(TasksViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(viewModel.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: viewModel.loadTasks,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (viewModel.isEmpty) {
      return const Center(child: Text('No hay tareas disponibles.'));
    }

    return RefreshIndicator(
      onRefresh: viewModel.loadTasks,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.tasks.length,
        itemBuilder: (context, index) {
          final task = viewModel.tasks[index];

          return Card(
            child: ListTile(
              leading: const Icon(Icons.task_alt),
              title: Text(task.title),
              onTap: () {
                context.push('/task/${task.id}');
              },
            ),
          );
        },
      ),
    );
  }
}
