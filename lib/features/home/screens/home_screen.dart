import 'dart:async';

import 'package:dsw60362/core/constants/app_colors.dart';
import 'package:dsw60362/core/constants/app_routes.dart';
import 'package:dsw60362/core/constants/auth_constants.dart';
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
  final ScrollController _scrollController = ScrollController();

  List<TaskItem> _tasks = <TaskItem>[];
  String? _userEmail;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_loadInitialData());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final savedEmail = await _authPreferences.getLoggedInEmail();
    final activeEmail = (savedEmail != null && savedEmail.trim().isNotEmpty)
        ? savedEmail.trim()
        : AuthConstants.defaultEmail;
    final tasks = await DatabaseHelper.instance.getTasks(
      userEmail: activeEmail,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _userEmail = activeEmail;
      _tasks = tasks;
      _isLoading = false;
    });
  }

  Future<void> _refreshTasks() async {
    final email = _userEmail;
    if (email == null) {
      return;
    }
    final tasks = await DatabaseHelper.instance.getTasks(userEmail: email);
    if (!mounted) {
      return;
    }
    setState(() {
      _tasks = tasks;
    });
  }

  Future<void> _openTaskForm({TaskItem? task}) async {
    final email = _userEmail;
    if (email == null) {
      return;
    }
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormScreen(
          userEmail: email,
          initialTask: task,
        ),
      ),
    );
    if (changed ?? false) {
      await _refreshTasks();
    }
  }

  Future<void> _deleteTask(TaskItem task) async {
    final id = task.id;
    final email = _userEmail;
    if (id == null || email == null) {
      return;
    }
    await DatabaseHelper.instance.deleteTask(id: id, userEmail: email);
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
        surfaceTintColor: Colors.transparent,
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
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _handleLogout,
              icon: const Icon(
                Icons.logout_rounded,
                color: AppColors.primaryDark,
                size: 20,
              ),
              label: const Text(
                'Logout',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _openTaskForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 22),
                  label: const Text(
                    'Add New Task',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryDark,
                      ),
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
                              color: AppColors.primaryButton.withValues(
                                alpha: 0.8,
                              ),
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
                              'Tap "Add New Task" above to create your first record.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.hintText),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      thickness: 6,
                      radius: const Radius.circular(8),
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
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
            ),
          ],
        ),
      ),
    );
  }
}
