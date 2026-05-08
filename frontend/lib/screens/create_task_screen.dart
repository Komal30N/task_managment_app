import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CreateTaskScreen extends StatefulWidget {
  final int projectId;
  CreateTaskScreen({required this.projectId});

  @override
  _CreateTaskScreenState createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _assignController = TextEditingController();
  final _dueController = TextEditingController();
  final ApiService _api = ApiService();
  bool _isLoading = false;

  void _create() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Task title is required')));
      return;
    }

    setState(() => _isLoading = true);
    int? assignedTo = int.tryParse(_assignController.text);
    String? due = _dueController.text.trim().isEmpty ? null : _dueController.text.trim();
    
    final success = await _api.createTask(widget.projectId, assignedTo, _titleController.text, _descController.text, due);
    setState(() => _isLoading = false);

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to create task. Check if user is a member and date format is YYYY-MM-DD.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create New Task'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Task Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Fill out the information below to add a new task to your project.', style: TextStyle(color: Colors.grey.shade600)),
            SizedBox(height: 24),

            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
              ),
              maxLines: 4,
            ),
            SizedBox(height: 24),
            Text('Assignment & Deadline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            TextField(
              controller: _assignController,
              decoration: InputDecoration(
                labelText: 'Assign To (User ID)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.person),
                filled: true,
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _dueController,
              decoration: InputDecoration(
                labelText: 'Due Date (YYYY-MM-DD)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.calendar_today),
                filled: true,
              ),
            ),
            SizedBox(height: 32),
            _isLoading
                ? Center(child: CircularProgressIndicator())
                : SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _create,
                      child: Text('Create Task', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  )
          ],
        ),
      ),
    );
  }
}
