import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() async {
    final stats = await _api.getDashboardStats();
    setState(() {
      _stats = stats;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          )
        ],
      ),
      drawer: _buildDrawer(context),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _stats == null
              ? Center(child: Text('Failed to load dashboard stats.'))
              : RefreshIndicator(
                  onRefresh: () async => _loadStats(),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16.0),
                    physics: AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Project Progress', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        SizedBox(height: 20),
                        _buildChart(),
                        SizedBox(height: 30),
                        Text('Your Overview', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        SizedBox(height: 16),
                        _buildStatGrid(context),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildChart() {
    int completed = _stats!['completed_tasks'] ?? 0;
    int pending = _stats!['pending_tasks'] ?? 0;
    int total = _stats!['total_tasks'] ?? 0;
    int inProgress = total - completed - pending;
    if (inProgress < 0) inProgress = 0;

    if (total == 0) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Center(child: Text('No tasks available yet to chart.')),
        ),
      );
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 40,
                  sections: [
                    if (completed > 0)
                      PieChartSectionData(
                        color: Colors.green,
                        value: completed.toDouble(),
                        title: '$completed\nDone',
                        radius: 50,
                        titleStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    if (pending > 0)
                      PieChartSectionData(
                        color: Colors.orange,
                        value: pending.toDouble(),
                        title: '$pending\nWait',
                        radius: 50,
                        titleStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    if (inProgress > 0)
                      PieChartSectionData(
                        color: Colors.blue,
                        value: inProgress.toDouble(),
                        title: '$inProgress\nProg',
                        radius: 50,
                        titleStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegend(Colors.green, 'Completed'),
                SizedBox(width: 12),
                _buildLegend(Colors.orange, 'Pending'),
                SizedBox(width: 12),
                _buildLegend(Colors.blue, 'In Progress'),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String text) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildStatGrid(BuildContext context) {
    int crossAxisCount = MediaQuery.of(context).size.width > 600 ? 4 : 2;
    int total = _stats!['total_tasks'] ?? 0;

    return GridView.count(
      crossAxisCount: crossAxisCount,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildGridCard('Total Tasks', _stats!['total_tasks'].toString(), Icons.list, Colors.blue),
        _buildGridCard('Completed Tasks', _stats!['completed_tasks'].toString(), Icons.check_circle, Colors.green),
        _buildGridCard('Pending Tasks', _stats!['pending_tasks'].toString(), Icons.pending_actions, Colors.orange),
        _buildGridCard('Overdue Tasks', _stats!['overdue_tasks'].toString(), Icons.warning, Colors.red),
        _buildGridCard('Tasks Assigned to You', _stats!['user_assigned_tasks'].toString(), Icons.person, Theme.of(context).primaryColor),
      ],
    );
  }

  Widget _buildGridCard(String title, String count, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.pushNamed(context, '/filtered-tasks', arguments: {'filterType': title}).then((_) => _loadStats());
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.1), color.withOpacity(0.02)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              SizedBox(height: 8),
              Text(
                count, 
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)
              ),
              SizedBox(height: 4),
              Text(
                title, 
                textAlign: TextAlign.center, 
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Theme.of(context).primaryColor),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.dashboard, size: 50, color: Colors.white),
                SizedBox(height: 10),
                Text('Project Manager', style: TextStyle(color: Colors.white, fontSize: 20)),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.home),
            title: Text('Dashboard'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(Icons.folder),
            title: Text('My Projects'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/projects');
            },
          ),
        ],
      ),
    );
  }
}
