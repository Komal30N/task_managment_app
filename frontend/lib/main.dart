import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/projects_list_screen.dart';
import 'screens/create_project_screen.dart';
import 'screens/project_details_screen.dart';
import 'screens/create_task_screen.dart';
import 'screens/task_details_screen.dart';
import 'screens/filtered_tasks_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Project Management App',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.themeMode,
          initialRoute: '/',
          routes: {
            '/': (context) => SplashScreen(),
            '/login': (context) => LoginScreen(),
            '/signup': (context) => SignupScreen(),
            '/dashboard': (context) => DashboardScreen(),
            '/projects': (context) => ProjectsListScreen(),
            '/create-project': (context) => CreateProjectScreen(),
          },
          onGenerateRoute: (settings) {
            // Handle dynamic routes
            if (settings.name == '/project-details') {
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (context) => ProjectDetailsScreen(projectId: args['id']),
              );
            }
            if (settings.name == '/create-task') {
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (context) => CreateTaskScreen(projectId: args['projectId']),
              );
            }
            if (settings.name == '/task-details') {
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (context) => TaskDetailsScreen(taskId: args['taskId'], projectId: args['projectId']),
              );
            }
            if (settings.name == '/filtered-tasks') {
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (context) => FilteredTasksScreen(filterType: args['filterType']),
              );
            }
            return null;
          },
        );
      },
    );
  }
}
