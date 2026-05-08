import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CreateProjectScreen extends StatefulWidget {
  @override
  _CreateProjectScreenState createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _techStackController = TextEditingController();
  final ApiService _api = ApiService();
  bool _isLoading = false;

  void _create() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Project name is required')));
      return;
    }

    setState(() => _isLoading = true);
    final success = await _api.createProject(_nameController.text, _descController.text, _techStackController.text);
    setState(() => _isLoading = false);

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to create project')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create Project'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New Project', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Start a new workspace to organize tasks and manage your team.', style: TextStyle(color: Colors.grey.shade600)),
            SizedBox(height: 32),

            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Project Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                prefixIcon: Icon(Icons.folder),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _techStackController,
              decoration: InputDecoration(
                labelText: 'Tech Stack',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                prefixIcon: Icon(Icons.code),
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
                      child: Text('Create Project', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  )
          ],
        ),
      ),
    );
  }
}
