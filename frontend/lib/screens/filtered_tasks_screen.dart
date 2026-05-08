import 'package:flutter/material.dart';
import '../services/api_service.dart';

class FilteredTasksScreen extends StatefulWidget {
  final String filterType;

  FilteredTasksScreen({required this.filterType});

  @override
  _FilteredTasksScreenState createState() => _FilteredTasksScreenState();
}

class _FilteredTasksScreenState extends State<FilteredTasksScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFilteredTasks();
  }

  void _loadFilteredTasks() async {
    final authService = await _api.getDashboardStats();
    final allTasks = await _api.getTasks();
    
    List<dynamic> filtered = [];
    final now = DateTime.now();

    for (var task in allTasks) {
      if (widget.filterType == 'Total Tasks') {
        filtered.add(task);
      } else if (widget.filterType == 'Pending Tasks' && task['status'] == 'Pending') {
        filtered.add(task);
      } else if (widget.filterType == 'Completed Tasks' && task['status'] == 'Completed') {
        filtered.add(task);
      } else if (widget.filterType == 'Overdue Tasks') {
        if (task['due_date'] != null) {
          final dueDate = DateTime.tryParse(task['due_date']);
          if (dueDate != null && dueDate.isBefore(now) && task['status'] != 'Completed') {
            filtered.add(task);
          }
        }
      } else if (widget.filterType == 'Tasks Assigned to You') {
        filtered.add(task); 
      }
    }

    setState(() {
      _tasks = filtered;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.filterType)),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 80, color: Colors.grey.shade400),
                      SizedBox(height: 16),
                      Text('No tasks found.', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final t = _tasks[index];
                    final assignedTo = t['assigned_to_detail'] != null ? t['assigned_to_detail']['username'] : 'Unassigned';
                    
                    Color statusColor;
                    if (t['status'] == 'Completed') statusColor = Colors.green;
                    else if (t['status'] == 'Pending') statusColor = Colors.orange;
                    else statusColor = Colors.blue;

                    return Card(
                      elevation: 3,
                      margin: EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: statusColor.withOpacity(0.3), width: 1),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.pushNamed(
                            context, 
                            '/task-details', 
                            arguments: {'taskId': t['id'], 'projectId': t['project']}
                          ).then((_) => _loadFilteredTasks());
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      t['title'], 
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      t['status'],
                                      style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(Icons.person, size: 16, color: Colors.grey),
                                  SizedBox(width: 6),
                                  Text(assignedTo, style: TextStyle(color: Colors.grey.shade700)),
                                  Spacer(),
                                  Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                                  SizedBox(width: 6),
                                  Text(t['due_date'] ?? 'No Due Date', style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
