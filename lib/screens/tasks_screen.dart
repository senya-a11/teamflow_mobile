import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_provider.dart';
import '../services/task_provider.dart';
import '../models/task.dart';
import 'login_screen.dart';
import 'create_task_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    await taskProvider.loadTasks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('TeamFlow'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTasks,
          ),
          PopupMenuButton(
            itemBuilder: (context) => []

          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Все', icon: Icon(Icons.list)),
            Tab(text: 'Активные', icon: Icon(Icons.pending_actions)),
            Tab(text: 'Выполненные', icon: Icon(Icons.check_circle)),
          ],
        ),
      ),
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          if (taskProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: _loadTasks,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTaskList(taskProvider.tasks),
                _buildTaskList(taskProvider.pendingTasks),
                _buildTaskList(taskProvider.completedTasks),
              ],
            ),
          );
        },
      ),
      floatingActionButton: authProvider.isTeamLeader
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CreateTaskScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Новая задача'),
            )
          : null,
    );
  }

  Widget _buildTaskList(List<Task> tasks) {
    if (tasks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Нет задач', style: TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        return TaskCard(task: tasks[index]);
      },
    );
  }
}

class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  Color _getPriorityColor() {
    if (task.isCompleted) return Colors.green;
    if (task.isOverdue) return Colors.red;
    if (task.isDueSoon) return Colors.orange;
    return Colors.blue;
  }

  IconData _getPriorityIcon() {
    if (task.isCompleted) return Icons.check_circle;
    if (task.isOverdue) return Icons.error;
    if (task.isDueSoon) return Icons.warning;
    return Icons.schedule;
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () => _showTaskDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_getPriorityIcon(), color: _getPriorityColor(), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (task.isCompleted)
                    const Chip(
                      label: Text('Выполнено', style: TextStyle(fontSize: 12)),
                      backgroundColor: Colors.green,
                      labelStyle: TextStyle(color: Colors.white),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                task.content,
                style: TextStyle(color: Colors.grey[700]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (task.assignedToName != null)
                    _buildInfoChip(
                      Icons.person,
                      'Исполнитель: ${task.assignedToName}',
                    ),
                  if (task.deadline != null)
                    _buildInfoChip(
                      Icons.calendar_today,
                      'До: ${DateFormat('dd.MM.yyyy HH:mm').format(task.deadline!)}',
                    ),
                ],
              ),
              if (!task.isCompleted && 
                  (authProvider.isTeamLeader || 
                   task.assignedTo == authProvider.user?.id)) ...[
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    final success = await taskProvider.completeTask(task.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(success 
                              ? 'Задача выполнена!' 
                              : 'Ошибка выполнения задачи'),
                          backgroundColor: success ? Colors.green : Colors.red,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Выполнено'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      visualDensity: VisualDensity.compact,
    );
  }

  void _showTaskDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(task.content),
              const SizedBox(height: 16),
              if (task.authorName != null) ...[
                _buildDetailRow('Автор:', task.authorName!),
                const SizedBox(height: 8),
              ],
              if (task.assignedByName != null) ...[
                _buildDetailRow('Назначил:', task.assignedByName!),
                const SizedBox(height: 8),
              ],
              if (task.assignedToName != null) ...[
                _buildDetailRow('Исполнитель:', task.assignedToName!),
                const SizedBox(height: 8),
              ],
              if (task.deadline != null) ...[
                _buildDetailRow(
                  'Дедлайн:',
                  DateFormat('dd.MM.yyyy HH:mm').format(task.deadline!),
                ),
                const SizedBox(height: 8),
              ],
              _buildDetailRow(
                'Статус:',
                task.isCompleted ? 'Выполнено' : 'В работе',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(value),
        ),
      ],
    );
  }
}
