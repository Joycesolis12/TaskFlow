import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../domain/task.dart';
import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  Future<void> _editTask(BuildContext context, Task task) async {
    final viewModel = context.read<TasksViewModel>();

    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _EditTaskDialog(task: task, viewModel: viewModel),
    );

    if (!context.mounted) return;

    if (updated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tarea actualizada correctamente')),
      );
    }
  }

  Future<void> _deleteTask(BuildContext context, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: const Text('¿Estás segura de que deseas eliminar esta tarea?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final viewModel = context.read<TasksViewModel>();

    if (viewModel.isSaving) return;

    try {
      await viewModel.deleteTask(id);

      if (!context.mounted) return;

      context.pop();
    } catch (error) {
      debugPrint('Error al eliminar: $error');

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar la tarea')),
      );
    }
  }

  Future<void> _toggleTask(BuildContext context, int id) async {
    final viewModel = context.read<TasksViewModel>();

    try {
      viewModel.toggleCompleted(id);
    } catch (error) {
      debugPrint('Error al cambiar estado: $error');

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo cambiar el estado')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final task = viewModel.findTask(taskId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de tarea'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: task == null
          ? const Center(child: Text('No se encontró esta tarea.'))
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(task.description),
                const SizedBox(height: 16),
                Chip(label: Text('Prioridad: ${task.priority}')),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      task.isCompleted
                          ? Icons.check_circle
                          : Icons.pending_actions,
                      color: task.isCompleted ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      task.isCompleted
                          ? 'Estado: completada'
                          : 'Estado: pendiente',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (viewModel.isSaving) const LinearProgressIndicator(),
                FilledButton(
                  onPressed: viewModel.isSaving
                      ? null
                      : () => _toggleTask(context, task.id),
                  child: Text(
                    task.isCompleted
                        ? 'Marcar como pendiente'
                        : 'Marcar como completada',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: viewModel.isSaving
                      ? null
                      : () => _editTask(context, task),
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar tarea'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: viewModel.isSaving
                      ? null
                      : () => _deleteTask(context, task.id),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar tarea'),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: viewModel.isSaving ? null : () => context.pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Volver al listado'),
                ),
              ],
            ),
    );
  }
}

class _EditTaskDialog extends StatefulWidget {
  const _EditTaskDialog({required this.task, required this.viewModel});

  final Task task;
  final TasksViewModel viewModel;

  @override
  State<_EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<_EditTaskDialog> {
  late final TextEditingController _controller;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(text: widget.task.title);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || widget.viewModel.isSaving) return;

    final title = _controller.text.trim();

    if (title.length < 3) {
      setState(() {
        _errorMessage = 'Ingresa al menos 3 caracteres';
      });
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await widget.viewModel.updateTask(widget.task.copyWith(title: title));

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint('Error al editar: $error');

      if (!mounted) return;

      setState(() {
        _isSaving = false;
        _errorMessage = 'No se pudo actualizar la tarea';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,
      child: AlertDialog(
        title: const Text('Editar tarea'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              enabled: !_isSaving,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Título',
                border: const OutlineInputBorder(),
                errorText: _errorMessage,
              ),
            ),
            if (_isSaving) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isSaving
                ? null
                : () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            child: Text(_isSaving ? 'Guardando...' : 'Guardar'),
          ),
        ],
      ),
    );
  }
}
