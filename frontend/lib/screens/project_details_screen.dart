import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProjectDetailsScreen extends StatefulWidget {
  final int projectId;
  ProjectDetailsScreen({required this.projectId});

  @override
  _ProjectDetailsScreenState createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _project;
  List<dynamic> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final project = await _api.getProjectDetails(widget.projectId);
    final allTasks = await _api.getTasks();
    setState(() {
      _project = project;
      if (project != null) {
        _tasks = allTasks.where((t) => t['project'] == widget.projectId).toList();
      }
      _isLoading = false;
    });
  }

  void _addMember() {
    final _userIdController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Add Member'),
        content: TextField(
          controller: _userIdController,
          decoration: InputDecoration(
            labelText: 'User ID',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              int? userId = int.tryParse(_userIdController.text);
              if (userId != null) {
                final success = await _api.addMember(widget.projectId, userId, 'Member');
                Navigator.pop(context);
                if (success) {
                  _loadData();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add member. Check user ID.')));
                }
              }
            },
            child: Text('Add'),
          )
        ],
      ),
    );
  }

  void _removeMember(int userId) async {
    await _api.removeMember(widget.projectId, userId);
    _loadData();
  }

  void _removeCompletedTasks() async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Completed Tasks'),
        content: Text('Are you sure you want to permanently delete all completed tasks from this project?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true), 
            child: Text('Delete', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          )
        ],
      )
    ) ?? false;

    if (confirm) {
      setState(() => _isLoading = true);
      final success = await _api.removeCompletedTasks(widget.projectId);
      if (success) {
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Completed tasks removed.')));
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to remove tasks.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_project == null) return Scaffold(body: Center(child: Text('Project not found')));

    bool isAdmin = false;
    for (var m in _project!['members']) {
      if (m['role'] == 'Admin') isAdmin = true;
    }

    bool hasCompletedTasks = _tasks.any((t) => t['status'] == 'Completed');

    return Scaffold(
      appBar: AppBar(title: Text(_project!['name']), elevation: 0),
      body: RefreshIndicator(
        onRefresh: () async => _loadData(),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.description, color: Theme.of(context).primaryColor),
                          SizedBox(width: 8),
                          Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      SizedBox(height: 12),
                      Text(_project!['description'] ?? 'No description provided.', style: TextStyle(fontSize: 15, height: 1.4)),
                      if (_project!['tech_stack'] != null && _project!['tech_stack'].toString().isNotEmpty) ...[
                        SizedBox(height: 16),
                        Divider(),
                        SizedBox(height: 8),
                        Text('Tech Stack', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: _project!['tech_stack'].toString().split(',').map((tech) => Chip(
                            avatar: Icon(Icons.code, size: 16, color: Theme.of(context).primaryColor),
                            label: Text(tech.trim(), style: TextStyle(fontWeight: FontWeight.bold)),
                            backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                            side: BorderSide.none,
                          )).toList(),
                        )
                      ]
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Team Members', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  if (isAdmin) IconButton(icon: Icon(Icons.person_add, color: Theme.of(context).primaryColor), onPressed: _addMember),
                ],
              ),
              SizedBox(height: 8),
              SizedBox(
                height: 60,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: (_project!['members'] as List).map((m) {
                    bool isMAdmin = m['role'] == 'Admin';
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ActionChip(
                        avatar: CircleAvatar(
                          backgroundColor: isMAdmin ? Theme.of(context).primaryColor : Colors.grey.shade300,
                          child: Text(
                            m['user_detail']['username'][0].toUpperCase(), 
                            style: TextStyle(color: isMAdmin ? Colors.white : Colors.black, fontSize: 12)
                          )
                        ),
                        label: Text(m['user_detail']['username']),
                        backgroundColor: Theme.of(context).cardColor,
                        onPressed: (isAdmin && !isMAdmin) ? () => _removeMember(m['user']) : () {},
                        tooltip: (isAdmin && !isMAdmin) ? 'Tap to remove' : m['role'],
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 24),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tasks', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  if (isAdmin) Row(
                    children: [
                      if (hasCompletedTasks)
                        IconButton(icon: Icon(Icons.delete_sweep, color: Colors.red), tooltip: 'Remove Completed Tasks', onPressed: _removeCompletedTasks),
                      IconButton(icon: Icon(Icons.add_task, color: Theme.of(context).primaryColor), tooltip: 'Add Task', onPressed: () {
                        Navigator.pushNamed(context, '/create-task', arguments: {'projectId': widget.projectId}).then((_) => _loadData());
                      }),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 8),
              if (_tasks.isEmpty) 
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(Icons.assignment_turned_in_outlined, size: 48, color: Colors.grey),
                        SizedBox(height: 8),
                        Text('No tasks yet.', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ..._tasks.map((t) {
                Color statusColor;
                if (t['status'] == 'Completed') statusColor = Colors.green;
                else if (t['status'] == 'Pending') statusColor = Colors.orange;
                else statusColor = Colors.blue;

                final assignedTo = t['assigned_to_detail'] != null ? t['assigned_to_detail']['username'] : 'Unassigned';

                return Card(
                  elevation: 2,
                  margin: EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: statusColor.withOpacity(0.3), width: 1),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.pushNamed(context, '/task-details', arguments: {'taskId': t['id'], 'projectId': widget.projectId}).then((_) => _loadData());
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
                                child: Text(t['title'], style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                                child: Text(t['status'], style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(Icons.person, size: 14, color: Colors.grey),
                              SizedBox(width: 4),
                              Text(assignedTo, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                              Spacer(),
                              Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                              SizedBox(width: 4),
                              Text(t['due_date'] ?? 'No Due Date', style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList()
            ],
          ),
        ),
      ),
    );
  }
}
