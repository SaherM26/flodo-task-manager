import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late Box draftBox;

  String title = '';
  String description = '';
  DateTime? dueDate;
  TaskStatus status = TaskStatus.todo;
  String? blockedByTaskId;

  @override
  void initState() {
    super.initState();

    draftBox = Hive.box('draft');

    if (widget.task != null) {
      title = widget.task!.title;
      description = widget.task!.description;
      dueDate = widget.task!.dueDate;
      status = widget.task!.status;
      blockedByTaskId = widget.task!.blockedByTaskId;
    } else {
      title = draftBox.get('title', defaultValue: '');
      description = draftBox.get('description', defaultValue: '');
      dueDate = draftBox.get('dueDate');
      status = draftBox.get('status', defaultValue: TaskStatus.todo);
      blockedByTaskId = draftBox.get('blockedBy');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);
    final tasks = provider.tasks;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? "Add Task" : "Edit Task"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Title
              TextFormField(
                initialValue: title,
                decoration: const InputDecoration(labelText: "Title"),
                validator: (value) => value!.isEmpty ? "Enter title" : null,
                onChanged: (value) {
                  title = value;
                  draftBox.put('title', value);
                },
              ),

              // Description
              TextFormField(
                initialValue: description,
                decoration: const InputDecoration(labelText: "Description"),
                onChanged: (value) {
                  description = value;
                  draftBox.put('description', value);
                },
              ),

              const SizedBox(height: 10),

              // Date Picker
              ListTile(
                title: Text(
                  dueDate == null
                      ? "Select Due Date"
                      : "Due: ${dueDate!.toLocal().toString().split(' ')[0]}",
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      dueDate = picked;
                    });
                    draftBox.put('dueDate', picked);
                  }
                },
              ),

              // Status Dropdown
              DropdownButtonFormField<TaskStatus>(
                value: status,
                items: TaskStatus.values.map((s) {
                  return DropdownMenuItem(value: s, child: Text(s.name));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    status = value!;
                  });
                  draftBox.put('status', value);
                },
              ),

              const SizedBox(height: 10),

              // Blocked By Dropdown (no self-block)
              DropdownButtonFormField<String>(
                value: blockedByTaskId,
                hint: const Text("Blocked By (optional)"),
                items: tasks.where((t) => t.id != widget.task?.id).map((t) {
                  return DropdownMenuItem(value: t.id, child: Text(t.title));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    blockedByTaskId = value;
                  });
                  draftBox.put('blockedBy', value);
                },
              ),

              const SizedBox(height: 20),

              // Save Button
              ElevatedButton(
                onPressed: provider.isLoading
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate() ||
                            dueDate == null)
                          return;

                        if (widget.task == null) {
                          await provider.addTask(
                            title: title,
                            description: description,
                            dueDate: dueDate!,
                            status: status,
                            blockedByTaskId: blockedByTaskId,
                          );
                        } else {
                          final updatedTask = Task(
                            id: widget.task!.id,
                            title: title,
                            description: description,
                            dueDate: dueDate!,
                            status: status,
                            blockedByTaskId: blockedByTaskId,
                          );

                          await provider.updateTask(updatedTask);
                        }

                        await draftBox.clear();
                        Navigator.pop(context);
                      },
                child: provider.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Save"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
