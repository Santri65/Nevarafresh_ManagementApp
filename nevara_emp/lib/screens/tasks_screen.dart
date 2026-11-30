import 'package:flutter/material.dart';
import 'package:nevara_emp/models/task.dart';
import 'package:nevara_emp/pages/tasks_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Screen for consulting and updating the employee's operational tasks.
///
/// Implements spec F-03 with Supabase integration (Future: pedir y esperar):
/// - Fetches assigned tasks from Supabase asynchronously.
/// - Allows updating task state (Faltante, En proceso, Completada) persisting to Supabase.
/// - Falls back to demo tasks if table doesn't exist yet in Supabase.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  static const Color darkSurface = Color(0xFF1B1F27);

  TaskFilter _filter = TaskFilter.all;
  bool _isLoading = false;

  List<Task> _tasks = [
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

  @override
  void initState() {
    super.initState();
    _fetchTasks();
  }

  /// Asynchronously loads tasks from Supabase (Future: pedir y esperar).
  Future<void> _fetchTasks() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Pedir a Supabase y esperar la respuesta
      final data = await Supabase.instance.client
          .from('tareas')
          .select()
          .order('id');

      if (data.isNotEmpty) {
        setState(() {
          _tasks = data.map((row) => Task.fromMap(row)).toList();
        });
      }
    } on PostgrestException catch (e) {
      debugPrint('Supabase tareas aviso (${e.code}): ${e.message}');
    } catch (e) {
      debugPrint('Error al conectar con Supabase tareas: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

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

  Future<void> _toggleTask(Task task) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;

    final willBeCompleted = !_tasks[index].isCompleted;
    final newStatus = willBeCompleted ? Task.statusCompleted : Task.statusMissing;
    final newClosedDate = willBeCompleted ? _todayDate : null;

    setState(() {
      _tasks[index] = _tasks[index].copyWith(
        status: newStatus,
        closedDate: newClosedDate,
        clearClosedDate: !willBeCompleted,
      );
    });

    try {
      await Supabase.instance.client.from('tareas').update({
        'estado': newStatus,
        'fecha_cierre': newClosedDate,
      }).eq('id', task.id);
    } catch (_) {}
  }

  Future<void> _updateTaskStatus(Task task, String newStatus) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;

    final isNowCompleted =
        newStatus == Task.statusCompleted || newStatus == 'Terminado';
    final newClosedDate = isNowCompleted ? _todayDate : null;

    setState(() {
      _tasks[index] = _tasks[index].copyWith(
        status: newStatus,
        closedDate: newClosedDate,
        clearClosedDate: !isNowCompleted,
      );
    });

    try {
      await Supabase.instance.client.from('tareas').update({
        'estado': newStatus,
        'fecha_cierre': newClosedDate,
      }).eq('id', task.id);
    } catch (_) {}

    if (!mounted) return;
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
      isLoading: _isLoading,
      onFilterSelected: _onFilterSelected,
      onToggleTask: _toggleTask,
      onStatusChanged: _updateTaskStatus,
    );
  }
}
