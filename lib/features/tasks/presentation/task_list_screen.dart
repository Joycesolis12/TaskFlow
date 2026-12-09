import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';
import 'task_search_controls.dart';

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

    final visibleTasks = viewModel.visibleTasks;

    return Column(
      children: [
        const TaskSearchControls(),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '${visibleTasks.length} de ${viewModel.tasks.length} tareas',
          ),
        ),

        if (visibleTasks.isEmpty)
          const Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No hay resultados para estos filtros.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: viewModel.loadTasks,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                itemCount: visibleTasks.length,
                itemBuilder: (context, index) {
                  final task = visibleTasks[index];

                  return Card(
                    child: ListTile(
                      leading: Semantics(
                        label: task.isCompleted
                            ? 'Tarea completada'
                            : 'Tarea pendiente',
                        child: Icon(
                          task.isCompleted
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: task.isCompleted ? Colors.green : null,
                        ),
                      ),
                      title: Text(task.title),
                      subtitle: Text(
                        'Prioridad: ${task.priority}\n'
                        '${task.isCompleted ? "Completada" : "Pendiente"}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        context.push('/task/${task.id}');
                      },
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
