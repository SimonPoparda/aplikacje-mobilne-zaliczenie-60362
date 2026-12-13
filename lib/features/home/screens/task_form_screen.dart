import 'package:dsw60362/core/constants/app_colors.dart';
import 'package:dsw60362/core/utils/validators.dart';
import 'package:dsw60362/data/models/task_item.dart';
import 'package:dsw60362/data/services/database_helper.dart';
import 'package:dsw60362/features/auth/widgets/auth_primary_button.dart';
import 'package:material_ui/material_ui.dart';

class TaskFormScreen extends StatefulWidget {
  const new({
    required this.userEmail,
    super.key,
    this.initialTask,
  });

  final String userEmail;
  final TaskItem? initialTask;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  String? _titleError;
  String? _descriptionError;

  bool get _isEditing => widget.initialTask != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.initialTask?.title ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.initialTask?.description ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    final titleError = Validators.validateRequired(
      _titleController.text,
      'Task title',
    );
    final descriptionError = Validators.validateRequired(
      _descriptionController.text,
      'Description',
    );

    setState(() {
      _titleError = titleError;
      _descriptionError = descriptionError;
    });

    if (titleError != null || descriptionError != null) {
      return;
    }

    final now = DateTime.now();
    if (_isEditing) {
      final updated = widget.initialTask!.copyWith(
        userEmail: widget.userEmail,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        updatedAt: now,
      );
      await DatabaseHelper.instance.updateTask(updated);
    } else {
      final created = TaskItem(
        userEmail: widget.userEmail,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        updatedAt: now,
      );
      await DatabaseHelper.instance.insertTask(created);
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _deleteTask() async {
    final id = widget.initialTask?.id;
    if (id == null) {
      return;
    }
    await DatabaseHelper.instance.deleteTask(
      id: id,
      userEmail: widget.userEmail,
    );
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(true);
  }

  InputDecoration _buildDecoration({
    required String label,
    required String hint,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: errorText,
      labelStyle: const TextStyle(color: AppColors.primaryDark),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: AppColors.primaryBorder, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: AppColors.primaryDark, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
        title: Text(
          _isEditing ? 'Edit Task' : 'New Task',
          style: const TextStyle(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          if (_isEditing)
            IconButton(
              tooltip: 'Delete record',
              onPressed: _deleteTask,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                onChanged: (_) {
                  if (_titleError != null) {
                    setState(() => _titleError = null);
                  }
                },
                decoration: _buildDecoration(
                  label: 'Task Title',
                  hint: 'Enter task name',
                  errorText: _titleError,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _descriptionController,
                maxLines: 4,
                onChanged: (_) {
                  if (_descriptionError != null) {
                    setState(() => _descriptionError = null);
                  }
                },
                decoration: _buildDecoration(
                  label: 'Task Description',
                  hint: 'Enter task details',
                  errorText: _descriptionError,
                ),
              ),
              const SizedBox(height: 32),
              AuthPrimaryButton(
                label: _isEditing ? 'Save Changes' : 'Add Task',
                onPressed: _saveTask,
              ),
              if (_isEditing) ...<Widget>[
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _deleteTask,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error, width: 1.5),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text(
                    'Delete Task',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
