import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../utils/snack.dart';
import 'add_subject_dialog.dart';

/// Slides the Add Task form up from the bottom of the screen.
/// [initialDate] pre-fills the date field.
/// Pass [task] to open the same form in "edit" mode, pre-filled.
Future<void> showAddTaskSheet(
  BuildContext context, {
  required DateTime initialDate,
  Task? task,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    sheetAnimationStyle: AnimationStyle(
      duration: const Duration(milliseconds: 420),
      reverseDuration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ),
    builder: (_) => AddTaskSheet(initialDate: initialDate, task: task),
  );
}

/// The form inside the sheet: title, subject chips, date and time.
class AddTaskSheet extends StatefulWidget {
  final DateTime initialDate;

  final Task? task;
  const AddTaskSheet({super.key, required this.initialDate, this.task});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet>
    with SingleTickerProviderStateMixin {
  // How many sections animate in: header, title, subject, date, time, button.
  static const _sectionCount = 6;
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  late final AnimationController _entrance;
  late final List<CurvedAnimation> _sectionAnimations;

  Subject? _subject;
  late DateTime _date;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    final editing = widget.task;
    if (editing != null) {
      // Edit mode: start with the task's current values.
      _titleController.text = editing.title;
      _subject = editing.subject;
      _time = editing.time;
      _timeController.text = formatTime(editing.time);
      _date = editing.date;
    } else {
      _date = dateOnly(widget.initialDate);
    }
    _dateController.text = formatDate(_date);

    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _sectionAnimations = [
      for (var i = 0; i < _sectionCount; i++)
        CurvedAnimation(
          parent: _entrance,
          // Section i begins at i * 10% of the timeline and takes 40% of it.
          curve: Interval(i * 0.1, i * 0.1 + 0.4, curve: Curves.easeOutCubic),
        ),
    ];
    _entrance.forward();
  }

  @override
  void dispose() {
    for (final a in _sectionAnimations) {
      a.dispose();
    }
    _entrance.dispose();
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Widget _animated(int index, Widget child) {
    final animation = _sectionAnimations[index];
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    // After an await the sheet may have closed, so check mounted first.
    if (!mounted || picked == null) return;
    setState(() => _date = dateOnly(picked));
    _dateController.text = formatDate(_date);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (!mounted || picked == null) return;
    setState(() => _time = picked);
    _timeController.text = formatTime(picked);
  }

  Future<void> _createSubject(FormFieldState<Subject> field) async {
    final created = await showAddSubjectDialog(context);
    if (!mounted || created == null) return;
    _subject = created;
    field.didChange(created);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final store = context.read<TaskProvider>();
    final editing = widget.task;
    if (editing == null) {
      store.addTask(
        title: _titleController.text,
        subject: _subject!,
        date: _date,
        time: _time!,
      );
    } else {
      store.updateTask(
        id: editing.id,
        title: _titleController.text,
        subject: _subject!,
        date: _date,
        time: _time!,
      );
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    showAppSnack(
      messenger,
      editing == null
          ? 'Task added for ${formatDate(_date)}.'
          : 'Task updated.',
    );
  }

  InputDecoration _decoration(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.black45),
    prefixIcon: Icon(icon, color: AppColors.forest),
    filled: true,
    fillColor: AppColors.taskCard,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
  );

  // A field name above its input, so labels never overlap the box.
  Widget _labeled(String label, Widget field) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: Text(label, style: Theme.of(context).textTheme.titleMedium),
      ),
      field,
    ],
  );

  @override
  Widget build(BuildContext context) {
    // watch: when a new subject is created, the chips rebuild to include it.
    final subjects = context.watch<TaskProvider>().subjects;
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _animated(
                0,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.task == null ? 'New Task' : 'Edit Task',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: AppColors.forest),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Section 1: title (required, 3 to 60 characters).
              _animated(
                1,
                _labeled(
                  'Task title',
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 60,
                    decoration: _decoration(
                      'e.g. Math - Chapter 5 review',
                      Icons.edit_outlined,
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Please enter a task title.';
                      if (text.length < 3) {
                        return 'Title must be at least 3 characters.';
                      }
                      return null; // null means "valid"
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Section 2: subject chips instead of a dropdown, so every choice is visible at once.
              _animated(
                2,
                _labeled(
                  'Subject',
                  FormField<Subject>(
                    initialValue: widget.task?.subject,
                    validator: (value) =>
                        value == null ? 'Please choose a subject.' : null,
                    builder: (field) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final s in subjects)
                              ChoiceChip(
                                label: Text(
                                  s.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                selected: field.value == s,
                                // Chip colors match the subject's tag color.
                                backgroundColor: s.color.withValues(
                                  alpha: 0.45,
                                ),
                                selectedColor: s.color,
                                labelStyle: TextStyle(color: s.textColor),
                                checkmarkColor: s.textColor,
                                side: BorderSide(
                                  color: field.value == s
                                      ? s.textColor
                                      : Colors.transparent,
                                ),
                                onSelected: (_) {
                                  _subject = s;
                                  field.didChange(s);
                                },
                              ),
                            ActionChip(
                              avatar: const Icon(
                                Icons.add,
                                size: 18,
                                color: AppColors.forest,
                              ),
                              label: const Text('New subject'),
                              backgroundColor: Colors.white,
                              onPressed: () => _createSubject(field),
                            ),
                          ],
                        ),
                        // Show the validation message under the chips.
                        if (field.hasError)
                          Padding(
                            padding: const EdgeInsets.only(left: 12, top: 8),
                            child: Text(
                              field.errorText!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Section 3: date. Date and time are read-only fields.
              _animated(
                3,
                _labeled(
                  'Date',
                  TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    onTap: _pickDate,
                    decoration: _decoration(
                      'Pick a date',
                      Icons.calendar_today,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Section 4: time.
              _animated(
                4,
                _labeled(
                  'Time',
                  TextFormField(
                    controller: _timeController,
                    readOnly: true,
                    onTap: _pickTime,
                    decoration: _decoration('Pick a time', Icons.access_time),
                    validator: (_) =>
                        _time == null ? 'Please pick a time.' : null,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              // Section 5: save button, the last thing to appear.
              _animated(
                5,
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.forest,
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27),
                    ),
                  ),
                  child: Text(
                    widget.task == null ? 'Save Task' : 'Save Changes',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
