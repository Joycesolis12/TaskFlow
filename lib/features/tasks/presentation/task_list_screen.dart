import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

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
        final viewModel = context.read<TasksViewModel>();

        if (viewModel.tasks.isEmpty && !viewModel.isLoading) {
          viewModel.loadTasks();
        }
      }
    });
  }

  Future<void> _addTask() async {
    await context.push('/new');
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
        actions: [
          IconButton(
            tooltip: 'Configuraci\u00f3n',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings),
          ),
          IconButton(
            onPressed: viewModel.isLoading || viewModel.isSaving
                ? null
                : viewModel.loadTasks,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar tareas',
          ),
        ],
      ),
      body: _buildBody(viewModel),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: viewModel.isSaving || viewModel.isLoading ? null : _addTask,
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
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(viewModel.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: viewModel.loadTasks,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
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
              leading: Icon(
                task.isCompleted ? Icons.check_circle : Icons.task_alt,
                color: task.isCompleted ? Colors.green : null,
              ),
              title: Text(task.title),
              subtitle: Text('Prioridad: ${task.priority}'),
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
