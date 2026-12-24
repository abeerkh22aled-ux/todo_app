
import 'package:flutter/material.dart';
import '../models/task.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? task;

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  @override
  void initState() {
    super.initState();

    _titleController =
        TextEditingController(text: widget.task?.title ?? '');

    _descriptionController =
        TextEditingController(text: widget.task?.description ?? '');

    if (widget.task != null) {
      selectedDate = widget.task!.reminderDate;
      selectedTime = TimeOfDay.fromDateTime(widget.task!.reminderDate);
    } else {
      selectedDate = DateTime.now();
      selectedTime = TimeOfDay.now();
    }
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate!,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime!,
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  void saveTask() {
    if (!_formKey.currentState!.validate()) return;

    final date = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    if (date.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختاري وقتاً في المستقبل')),
      );
      return;
    }

    final task = Task(
      id: widget.task?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      reminderDate: date,
      isCompleted: widget.task?.isCompleted ?? false,
    );

    Navigator.pop(context, task);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'إضافة مهمة' : 'تعديل مهمة'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'عنوان المهمة',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'اكتبي عنوان المهمة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'وصف المهمة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.calendar_month),
                title: const Text('تاريخ التذكير'),
                subtitle: Text(
                  '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                ),
                onTap: pickDate,
              ),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('وقت التذكير'),
                subtitle: Text(selectedTime!.format(context)),
                onTap: pickTime,
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: saveTask,
                child: const Text('حفظ المهمة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
