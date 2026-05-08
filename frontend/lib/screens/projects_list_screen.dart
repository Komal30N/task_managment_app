import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProjectsListScreen extends StatefulWidget {
  @override
  _ProjectsListScreenState createState() => _ProjectsListScreenState();
}

class _ProjectsListScreenState extends State<ProjectsListScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _projects = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  void _loadProjects() async {
    final projects = await _api.getProjects();
    setState(() {
      _projects = projects;
      _isLoading = false;
    });
  }

  void _deleteProject(int projectId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Project'),
        content: Text('Are you sure you want to permanently delete this project and all its tasks?'),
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
      final success = await _api.deleteProject(projectId);
      if (success) {
        _loadProjects();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Project deleted.')));
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete project. You must be an Admin.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Projects'), elevation: 0),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _projects.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_open, size: 80, color: Colors.grey.shade400),
                      SizedBox(height: 16),
                      Text('No projects found.', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                      SizedBox(height: 8),
                      Text('Create a new project to get started.', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async => _loadProjects(),
                  child: ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: _projects.length,
                    itemBuilder: (context, index) {
                      final project = _projects[index];
                      return Card(
                        elevation: 2,
                        margin: EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade200, width: 1),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/project-details',
                              arguments: {'id': project['id']},
                            ).then((_) => _loadProjects());
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                child: Icon(Icons.folder, color: Theme.of(context).primaryColor),
                              ),
                              title: Text(
                                project['name'],
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      project['description'] ?? 'No description provided.',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: Colors.grey.shade600),
                                    ),
                                    if (project['tech_stack'] != null && project['tech_stack'].toString().isNotEmpty) ...[
                                      SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: -8,
                                        children: project['tech_stack'].toString().split(',').take(3).map((tech) => Chip(
                                          label: Text(tech.trim(), style: TextStyle(fontSize: 10, color: Theme.of(context).primaryColor)),
                                          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                          padding: EdgeInsets.zero,
                                          visualDensity: VisualDensity.compact,
                                          side: BorderSide.none,
                                        )).toList(),
                                      )
                                    ]
                                  ],
                                ),
                              ),
                              trailing: IconButton(
                                icon: Icon(Icons.delete, color: Colors.red.shade300),
                                onPressed: () => _deleteProject(project['id']),
                                tooltip: 'Delete Project',
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/create-project').then((_) => _loadProjects());
        },
        child: Icon(Icons.add),
        tooltip: 'Create Project',
      ),
    );
  }
}
