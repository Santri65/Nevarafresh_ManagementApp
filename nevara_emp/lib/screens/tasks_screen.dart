import 'package:flutter/material.dart';
import 'package:nevara_emp/models/task.dart';
import 'package:nevara_emp/pages/tasks_page.dart';

/// Screen for consulting and updating the employee's operational tasks.
///
/// Implements spec F-03: allows consulting assigned tasks and updating their state
/// (Faltante, En proceso, Completada). Shows assignment date for pending/in-progress tasks
/// and completion date when completed. Employees cannot create new tasks.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  static const Color darkSurface = Color(0xFF1B1F27);

  TaskFilter _filter = TaskFilter.all;

  final List<Task> _tasks = [
    const Task(
      id: 'TAR-001',
      description: 'Realizar conteo físico de frutas y verduras',
      priority: 'Alta',
      status: Task.statusMissing,
      assignedDate: '06/11/2026',
    ),
    const Task(
      id: 'TAR-002',
      description: 'Reponer productos de la góndola de lácteos',
      priority: 'Media',
      status: Task.statusInProgress,
      assignedDate: '06/11/2026',
    ),
    const Task(
      id: 'TAR-003',
      description: 'Revisar productos próximos a vencer en panadería',
      priority: 'Alta',
      status: Task.statusMissing,
      assignedDate: '05/11/2026',
    ),
    const Task(
      id: 'TAR-004',
      description: 'Registrar recepción de mercancía del proveedor',
      priority: 'Media',
      status: Task.statusCompleted,
      assignedDate: '05/11/2026',
      closedDate: '05/11/2026',
    ),
    const Task(
      id: 'TAR-005',
      description: 'Actualizar exhibición de la sección de carnes',
      priority: 'Baja',
      status: Task.statusCompleted,
      assignedDate: '04/11/2026',
      closedDate: '04/11/2026',
    ),
  ];

  List<Task> get _filteredTasks {
    switch (_filter) {
      case TaskFilter.missing:
        return _tasks.where((task) => task.isMissing).toList();
      case TaskFilter.inProgress:
        return _tasks.where((task) => task.isInProgress).toList();
      case TaskFilter.completed:
        return _tasks.where((task) => task.isCompleted).toList();
      case TaskFilter.all:
        return _tasks;
    }
  }

  String get _emptyMessage {
    switch (_filter) {
      case TaskFilter.missing:
        return 'No tienes tareas faltantes.';
      case TaskFilter.inProgress:
        return 'No tienes tareas en proceso.';
      case TaskFilter.completed:
        return 'Aún no has completado tareas.';
      case TaskFilter.all:
        return 'No hay tareas asignadas.';
    }
  }

  String get _todayDate {
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    return '$day/$month/${now.year}';
  }

  void _onFilterSelected(TaskFilter filter) {
    setState(() {
      _filter = filter;
    });
  }

  void _toggleTask(Task task) {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;

    setState(() {
      if (_tasks[index].isCompleted) {
        _tasks[index] = _tasks[index].copyWith(
          status: Task.statusMissing,
          clearClosedDate: true,
        );
      } else {
        _tasks[index] = _tasks[index].copyWith(
          status: Task.statusCompleted,
          closedDate: _todayDate,
        );
      }
    });
  }

  void _updateTaskStatus(Task task, String newStatus) {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;

    final isNowCompleted =
        newStatus == Task.statusCompleted || newStatus == 'Terminado';

    setState(() {
      _tasks[index] = _tasks[index].copyWith(
        status: newStatus,
        closedDate: isNowCompleted ? _todayDate : null,
        clearClosedDate: !isNowCompleted,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Estado de "${task.description}" actualizado a: $newStatus'),
        backgroundColor: darkSurface,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TasksPage(
      filteredTasks: _filteredTasks,
      selectedFilter: _filter,
      emptyMessage: _emptyMessage,
      onFilterSelected: _onFilterSelected,
      onToggleTask: _toggleTask,
      onStatusChanged: _updateTaskStatus,
    );
  }
}
