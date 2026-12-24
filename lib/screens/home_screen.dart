
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../widgets/task_item.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> tasks = [];

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  void loadTasks() {
    setState(() {
      tasks = DatabaseService.getTasks();
    });
  }

  Future<void> addTask() async {
    final task = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTaskScreen(),
      ),
    );

    if (task != null) {
      await DatabaseService.addTask(task);
      await NotificationService.scheduleNotification(
        id: task.id,
        title: task.title,
        date: task.reminderDate,
      );
      loadTasks();
    }
  }

  Future<void> editTask(Task task) async {
    final updatedTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(task: task),
      ),
    );

    if (updatedTask != null) {
      await NotificationService.cancelNotification(task.id);
      await DatabaseService.updateTask(updatedTask);

      if (!updatedTask.isCompleted) {
        await NotificationService.scheduleNotification(
          id: updatedTask.id,
          title: updatedTask.title,
          date: updatedTask.reminderDate,
        );
      }

      loadTasks();
    }
  }

  Future<void> deleteTask(Task task) async {
    await NotificationService.cancelNotification(task.id);
    await DatabaseService.deleteTask(task.id);
    loadTasks();
  }

  Future<void> toggleTask(Task task) async {
    task.isCompleted = !task.isCompleted;

    if (task.isCompleted) {
      await NotificationService.cancelNotification(task.id);
    } else {
      await NotificationService.scheduleNotification(
        id: task.id,
        title: task.title,
        date: task.reminderDate,
      );
    }

    await DatabaseService.updateTask(task);
    loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((task) => task.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مهامي'),
        centerTitle: true,
      ),
      body: tasks.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.task_alt,
                    size: 85,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'لا توجد مهام حتى الآن',
                    style: TextStyle(fontSize: 20),
                  ),
                  Text('اضغطي + لإضافة مهمة جديدة'),
                ],
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'إجمالي المهام: ${tasks.length}  |  المكتملة: $completed',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];

                      return TaskItem(
                        task: task,
                        onComplete: () => toggleTask(task),
                        onEdit: () => editTask(task),
                        onDelete: () => deleteTask(task),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: addTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}
