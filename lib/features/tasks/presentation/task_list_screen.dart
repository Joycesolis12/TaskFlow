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
        final viewModel = context.read<TasksViewModel>();

        if (viewModel.tasks.isEmpty && !viewModel.isLoading) {
          viewModel.loadTasks();
        }
      }
    });
  }

  Future<void> _addTask() async {
    final draft = await context.push<TaskDraft>('/new');

    if (!mounted || draft == null) return;

    try {
      await context.read<TasksViewModel>().createTask(
        draft.title,
        draft.description,
        draft.priority,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tarea creada correctamente')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo crear la tarea')),
      );
    }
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
        onPressed: _addTask,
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
