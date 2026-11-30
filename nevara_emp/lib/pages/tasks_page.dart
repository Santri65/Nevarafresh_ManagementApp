import 'package:flutter/material.dart';
import 'package:nevara_emp/components/task_filter_sidebar.dart';
import 'package:nevara_emp/components/task_list.dart';
import 'package:nevara_emp/models/task.dart';

/// Presentational page for the tasks module.
///
/// All state lives in [TasksScreen]; this page only renders the data it
/// receives and reports user actions upward through callbacks.
/// In accordance with spec F-03, employees can consult and update assigned tasks,
/// but cannot create new tasks from this screen.
class TasksPage extends StatelessWidget {
  final List<Task> filteredTasks;
  final TaskFilter selectedFilter;
  final String emptyMessage;
  final bool isLoading;
  final Function(TaskFilter) onFilterSelected;
  final Function(Task) onToggleTask;
  final Function(Task, String) onStatusChanged;

  static const Color darkBackground = Color(0xFF16181E);
  static const Color darkSurface = Color(0xFF1B1F27);
  static const Color primaryTextColor = Color(0xFFF1F5F9);
  static const Color activeGreen = Color(0xFF81C784);
  static const Color emeraldBrand = Color(0xFF0F8478);

  const TasksPage({
    super.key,
    required this.filteredTasks,
    required this.selectedFilter,
    required this.emptyMessage,
    this.isLoading = false,
    required this.onFilterSelected,
    required this.onToggleTask,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 16,
        title: const Text(
          'Tareas',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: primaryTextColor,
          ),
        ),
        backgroundColor: darkSurface,
        foregroundColor: primaryTextColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 600;

            return Padding(
              padding: EdgeInsets.all(compact ? 12 : 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: compact ? 126 : 200,
                    child: TaskFilterSidebar(
                      selectedFilter: selectedFilter,
                      onFilterSelected: (filter) => onFilterSelected(filter),
                    ),
                  ),
                  SizedBox(width: compact ? 12 : 16),
                  Expanded(
                    child: isLoading
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(
                                color: activeGreen,
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            child: TaskList(
                              tasks: filteredTasks,
                              onToggleTask: (task) => onToggleTask(task),
                              onStatusChanged: (task, status) =>
                                  onStatusChanged(task, status),
                              emptyMessage: emptyMessage,
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
