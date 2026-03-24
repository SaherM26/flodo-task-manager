import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchText = '';
  TaskStatus? selectedStatus;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);
    List<Task> tasks = provider.tasks;

    //Search
    if (searchText.isNotEmpty) {
      tasks = tasks
          .where(
            (t) => t.title.toLowerCase().contains(searchText.toLowerCase()),
          )
          .toList();
    }

    //Filter
    if (selectedStatus != null) {
      tasks = tasks.where((t) => t.status == selectedStatus).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Task Manager"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),

      //ADD BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TaskFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          //Search
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: const InputDecoration(
                hintText: "Search by title...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),

          //Filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: DropdownButtonFormField<TaskStatus>(
              hint: const Text("Filter by status"),
              value: selectedStatus,
              items: TaskStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedStatus = value;
                });
              },
            ),
          ),

          const SizedBox(height: 10),

          //Task List
          Expanded(
            child: tasks.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.task_alt, size: 50, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("No tasks yet"),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];

                      //Blocked Logic
                      bool isBlocked = false;
                      if (task.blockedByTaskId != null) {
                        final blockedTask = provider.getTaskById(
                          task.blockedByTaskId!,
                        );
                        if (blockedTask != null &&
                            blockedTask.status != TaskStatus.done) {
                          isBlocked = true;
                        }
                      }

                      return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        color: isBlocked ? Colors.grey[300] : Colors.white,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          title: Text(
                            task.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "${task.description}\nDue: ${task.dueDate.toLocal().toString().split(' ')[0]}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              //EDIT
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: isBlocked
                                    ? null
                                    : () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                TaskFormScreen(task: task),
                                          ),
                                        );
                                      },
                              ),

                              //DELETE
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  provider.deleteTask(task.id);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
