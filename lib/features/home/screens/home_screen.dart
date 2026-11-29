import 'dart:async';

import 'package:dsw60362/core/constants/app_colors.dart';
import 'package:dsw60362/core/constants/app_routes.dart';
import 'package:dsw60362/data/models/task_item.dart';
import 'package:dsw60362/data/services/auth_preferences_service.dart';
import 'package:dsw60362/data/services/database_helper.dart';
import 'package:dsw60362/features/home/screens/task_form_screen.dart';
import 'package:dsw60362/features/home/widgets/task_tile.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthPreferencesService _authPreferences = AuthPreferencesService();

  List<TaskItem> _tasks = <TaskItem>[];
  String? _userEmail;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_loadInitialData());
  }

  Future<void> _loadInitialData() async {
    final email = await _authPreferences.getLoggedInEmail();
    final tasks = await DatabaseHelper.instance.getTasks();
    if (!mounted) {
      return;
    }
    setState(() {
      _userEmail = email;
      _tasks = tasks;
      _isLoading = false;
    });
  }

  Future<void> _refreshTasks() async {
    final tasks = await DatabaseHelper.instance.getTasks();
    if (!mounted) {
      return;
    }
    setState(() {
      _tasks = tasks;
    });
  }

  Future<void> _openTaskForm({TaskItem? task}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormScreen(initialTask: task),
      ),
    );
    if (changed ?? false) {
      await _refreshTasks();
    }
  }

  Future<void> _deleteTask(TaskItem task) async {
    final id = task.id;
    if (id == null) {
      return;
    }
    await DatabaseHelper.instance.deleteTask(id);
    await _refreshTasks();
  }

  Future<void> _handleLogout() async {
    await _authPreferences.logout();
    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.signIn,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Home',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (_userEmail != null && _userEmail!.isNotEmpty)
              Text(
                _userEmail!,
                style: TextStyle(
                  color: AppColors.primaryDark.withValues(alpha: 0.7),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Log out',
            onPressed: _handleLogout,
            icon: const Icon(
              Icons.logout_rounded,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        onPressed: _openTaskForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Task',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryDark),
              )
            : _tasks.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.inbox_outlined,
                        size: 56,
                        color: AppColors.primaryButton.withValues(alpha: 0.8),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No tasks yet',
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tap "New Task" below to create your first record.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.hintText),
                      ),
                    ],
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final task in _tasks)
                      TaskTile(
                        task: task,
                        onTap: () => _openTaskForm(task: task),
                        onDelete: () => _deleteTask(task),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
