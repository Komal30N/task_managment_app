import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TaskDetailsScreen extends StatefulWidget {
  final int taskId;
  final int projectId;

  TaskDetailsScreen({required this.taskId, required this.projectId});

  @override
  _TaskDetailsScreenState createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _task;
  bool _isLoading = true;
  String _selectedStatus = 'Pending';

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  void _loadTask() async {
    final tasks = await _api.getTasks();
    try {
      final task = tasks.firstWhere((t) => t['id'] == widget.taskId);
      setState(() {
        _task = task;
        _selectedStatus = task['status'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _updateStatus(String status) async {
    setState(() => _isLoading = true);
    final success = await _api.updateTask(widget.taskId, {'status': status});
    if (success) {
      _loadTask();
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update status. Are you authorized?')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_task == null) return Scaffold(body: Center(child: Text('Task not found')));

    Color statusColor;
    if (_selectedStatus == 'Completed') statusColor = Colors.green;
    else if (_selectedStatus == 'Pending') statusColor = Colors.orange;
    else statusColor = Colors.blue;

    final assignedTo = _task!['assigned_to_detail'] != null ? _task!['assigned_to_detail']['username'] : 'Unassigned';

    return Scaffold(
      appBar: AppBar(title: Text('Task Details'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_task!['title'], style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),

            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                      SizedBox(width: 6),
                      Text(_selectedStatus, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                Chip(
                  avatar: Icon(Icons.person, size: 16, color: Theme.of(context).primaryColor),
                  label: Text(assignedTo),
                  backgroundColor: Theme.of(context).cardColor,
                ),
              ],
            ),
            SizedBox(height: 24),

            Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
            SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(_task!['description'] ?? 'No description provided.', style: TextStyle(fontSize: 16, height: 1.5)),
            ),
            SizedBox(height: 24),

            Row(
              children: [
                Icon(Icons.calendar_today, color: Colors.grey),
                SizedBox(width: 8),
                Text('Due Date:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                SizedBox(width: 8),
                Text(_task!['due_date'] ?? 'No Due Date', style: TextStyle(fontSize: 16)),
              ],
            ),
            
            SizedBox(height: 40),
            Divider(),
            SizedBox(height: 24),

            Text('Update Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _selectedStatus,
                  items: <String>['Pending', 'In Progress', 'Completed'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: TextStyle(fontSize: 16)),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null && newValue != _selectedStatus) {
                      _updateStatus(newValue);
                    }
                  },
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
