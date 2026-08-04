import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_form_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.user,
    required this.authService,
    required this.taskService,
    required this.onSignOut,
  });

  final AppUser user;
  final AuthService authService;
  final TaskService taskService;
  final VoidCallback onSignOut;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedStatus = 'All';
  String _sortBy = 'dueDate';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    await widget.taskService.loadTasks();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  List<TaskModel> get _filteredTasks {
    final tasks = widget.taskService.tasks.where((task) {
      final matchesSearch = task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'All' || task.category == _selectedCategory;
      final matchesStatus = _selectedStatus == 'All' ||
          (_selectedStatus == 'Completed' ? task.isCompleted : !task.isCompleted);
      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();

    tasks.sort((a, b) {
      if (_sortBy == 'dueDate') {
        return a.dueDate.compareTo(b.dueDate);
      }
      if (_sortBy == 'priority') {
        final priorityOrder = {'High': 2, 'Medium': 1, 'Low': 0};
        return (priorityOrder[b.priority] ?? 0).compareTo(priorityOrder[a.priority] ?? 0);
      }
      return a.title.compareTo(b.title);
    });

    return tasks;
  }

  Future<void> _openTaskForm([TaskModel? task]) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return TaskFormSheet(
          task: task,
          onSubmit: (newTask) async {
            if (task == null) {
              await widget.taskService.createTask(newTask);
            } else {
              await widget.taskService.updateTask(newTask);
            }
            if (mounted) {
              setState(() {});
            }
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(TaskModel task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('This will remove ${task.title} from your list.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.taskService.deleteTask(task.id);
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = widget.taskService.tasks.where((task) => task.isCompleted).length;
    final pendingCount = widget.taskService.tasks.length - completedCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Dashboard'),
        actions: [
          IconButton(onPressed: widget.onSignOut, icon: const Icon(Icons.logout_outlined)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTasks,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Welcome back, ${widget.user.displayName}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('You have ${widget.taskService.tasks.length} tasks in progress', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                        Chip(label: Text('$completedCount completed')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _SummaryCard(title: 'Pending', value: '$pendingCount', icon: Icons.pending_actions_outlined),
                        _SummaryCard(title: 'Completed', value: '$completedCount', icon: Icons.check_circle_outline),
                        _SummaryCard(title: 'High Priority', value: '${widget.taskService.tasks.where((task) => task.priority == 'High').length}', icon: Icons.flag_outlined),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search tasks',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => setState(() => _searchQuery = value),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedCategory,
                            decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                            items: ['All', 'Personal', 'Work', 'Study', 'Custom']
                                .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                                .toList(),
                            onChanged: (value) => setState(() => _selectedCategory = value ?? 'All'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedStatus,
                            decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                            items: ['All', 'Pending', 'Completed']
                                .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                                .toList(),
                            onChanged: (value) => setState(() => _selectedStatus = value ?? 'All'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _sortBy,
                      decoration: const InputDecoration(labelText: 'Sort by', border: OutlineInputBorder()),
                      items: [
                        DropdownMenuItem(value: 'dueDate', child: Text('Due date')),
                        DropdownMenuItem(value: 'priority', child: Text('Priority')),
                        DropdownMenuItem(value: 'title', child: Text('Title')),
                      ],
                      onChanged: (value) => setState(() => _sortBy = value ?? 'dueDate'),
                    ),
                    const SizedBox(height: 12),
                    if (_filteredTasks.isEmpty)
                      const EmptyState(title: 'No matching tasks', message: 'Adjust your filters or add a new task to get started.')
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredTasks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final task = _filteredTasks[index];
                          return Card(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              leading: Checkbox(
                                value: task.isCompleted,
                                onChanged: (_) async {
                                  await widget.taskService.toggleTask(task.id);
                                  if (mounted) {
                                    setState(() {});
                                  }
                                },
                              ),
                              title: Text(task.title, style: TextStyle(decoration: task.isCompleted ? TextDecoration.lineThrough : null, fontWeight: FontWeight.w600)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 6),
                                  if (task.description.isNotEmpty) Text(task.description),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      Chip(label: Text(task.category), visualDensity: VisualDensity.compact),
                                      Chip(label: Text(task.priority), visualDensity: VisualDensity.compact),
                                      Chip(label: Text('Due ${task.dueDate.day}/${task.dueDate.month}'), visualDensity: VisualDensity.compact),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'edit') {
                                    await _openTaskForm(task);
                                  } else if (value == 'delete') {
                                    await _confirmDelete(task);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'edit', child: Text('Edit task')),
                                  const PopupMenuItem(value: 'delete', child: Text('Delete task')),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskForm(),
        icon: const Icon(Icons.add_task_outlined),
        label: const Text('New Task'),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value, required this.icon});

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
