import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/smart_parser.dart';

class AddEditTaskSheet extends StatefulWidget {
  final Task? existingTask;

  const AddEditTaskSheet({super.key, this.existingTask});

  static Future<void> show(BuildContext context, {Task? task}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => AddEditTaskSheet(existingTask: task),
    );
  }

  @override
  State<AddEditTaskSheet> createState() => _AddEditTaskSheetState();
}

class _AddEditTaskSheetState extends State<AddEditTaskSheet> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _subTaskController = TextEditingController();
  final _uuid = const Uuid();

  late TaskCategory _category;
  late TaskPriority _priority;
  DateTime? _dueDate;
  int? _estimatedMinutes;
  late List<SubTask> _subtasks;
  ParsedTaskInput? _livePreview;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _titleController.text = t?.title ?? '';
    _notesController.text = t?.notes ?? '';
    _category = t?.category ?? TaskCategory.personal;
    _priority = t?.priority ?? TaskPriority.medium;
    _dueDate = t?.dueDate;
    _estimatedMinutes = t?.estimatedMinutes;
    _subtasks = List<SubTask>.from(t?.subtasks ?? []);
    _titleController.addListener(_onTitleChanged);
  }

  void _onTitleChanged() {
    if (_isEditing) return;
    final parsed = SmartTaskParser.parse(_titleController.text);
    setState(() {
      _livePreview = parsed.hasSmartTags ? parsed : null;
    });
  }

  void _applySmartParse() {
    final parsed = _livePreview;
    if (parsed == null) return;
    setState(() {
      if (parsed.title.isNotEmpty) {
        _titleController.text = parsed.title;
        _titleController.selection = TextSelection.fromPosition(
          TextPosition(offset: _titleController.text.length),
        );
      }
      if (parsed.priority != null) _priority = parsed.priority!;
      if (parsed.category != null) _category = parsed.category!;
      if (parsed.dueDate != null) _dueDate = parsed.dueDate!;
      if (parsed.estimatedMinutes != null) {
        _estimatedMinutes = parsed.estimatedMinutes!;
      }
      _livePreview = null;
    });
  }

  void _addSubTask() {
    final text = _subTaskController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _subtasks.add(SubTask(id: _uuid.v4(), title: text));
      _subTaskController.clear();
    });
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final initial = _dueDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(DateTime(now.year - 1)) ? now : initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    var titleText = _titleController.text.trim();
    if (titleText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task title.')),
      );
      return;
    }

    // Automatically apply any unapplied smart tags when adding a new task.
    if (!_isEditing && _livePreview != null) {
      final p = _livePreview!;
      if (p.title.isNotEmpty) titleText = p.title;
      if (p.priority != null) _priority = p.priority!;
      if (p.category != null) _category = p.category!;
      if (p.dueDate != null) _dueDate = p.dueDate!;
      if (p.estimatedMinutes != null) _estimatedMinutes = p.estimatedMinutes!;
    }

    final provider = context.read<TaskProvider>();
    if (_isEditing) {
      await provider.updateTask(
        widget.existingTask!.copyWith(
          title: titleText,
          notes: _notesController.text.trim(),
          category: _category,
          priority: _priority,
          dueDate: _dueDate,
          clearDueDate: _dueDate == null,
          estimatedMinutes: _estimatedMinutes,
          clearEstimatedMinutes: _estimatedMinutes == null,
          subtasks: _subtasks,
        ),
      );
    } else {
      await provider.addTask(
        title: titleText,
        notes: _notesController.text.trim(),
        category: _category,
        priority: _priority,
        dueDate: _dueDate,
        estimatedMinutes: _estimatedMinutes,
        subtasks: _subtasks,
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _subTaskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _isEditing ? 'Edit Task' : 'New Smart Task',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Task title',
                hintText: _isEditing
                    ? 'Update task title'
                    : 'e.g. Submit report tomorrow !urgent #study 45m',
                prefixIcon: const Icon(Icons.auto_awesome_outlined),
              ),
            ),
            if (_livePreview != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Smart tags detected',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: _applySmartParse,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('Apply'),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (_livePreview!.priority != null)
                          Chip(
                            label: Text(_livePreview!.priority!.label),
                            visualDensity: VisualDensity.compact,
                          ),
                        if (_livePreview!.category != null)
                          Chip(
                            label: Text('#${_livePreview!.category!.label}'),
                            visualDensity: VisualDensity.compact,
                          ),
                        if (_livePreview!.dueDate != null)
                          Chip(
                            label: Text(
                              DateFormat('MMM d')
                                  .format(_livePreview!.dueDate!),
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        if (_livePreview!.estimatedMinutes != null)
                          Chip(
                            label: Text('${_livePreview!.estimatedMinutes}m'),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Priority',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TaskPriority.values.map((p) {
                final selected = _priority == p;
                return ChoiceChip(
                  label: Text(p.label),
                  selected: selected,
                  selectedColor: p.color.withOpacity(0.22),
                  onSelected: (_) => setState(() => _priority = p),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Category',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TaskCategory.values.map((c) {
                final selected = _category == c;
                return ChoiceChip(
                  avatar: Icon(c.icon, size: 16, color: c.color),
                  label: Text(c.label),
                  selected: selected,
                  selectedColor: c.color.withOpacity(0.18),
                  onSelected: (_) => setState(() => _category = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Due Date',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: const Text('Today'),
                  onPressed: () => setState(() => _dueDate = todayDate),
                ),
                ActionChip(
                  label: const Text('Tomorrow'),
                  onPressed: () => setState(
                    () => _dueDate = todayDate.add(const Duration(days: 1)),
                  ),
                ),
                ActionChip(
                  label: const Text('Next Week'),
                  onPressed: () => setState(
                    () => _dueDate = todayDate.add(const Duration(days: 7)),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.calendar_month_rounded, size: 16),
                  label: Text(
                    _dueDate == null
                        ? 'Pick date'
                        : DateFormat('EEE, MMM d').format(_dueDate!),
                  ),
                  onPressed: _pickDueDate,
                ),
                if (_dueDate != null)
                  ActionChip(
                    avatar: const Icon(Icons.clear_rounded, size: 16),
                    label: const Text('Clear'),
                    onPressed: () => setState(() => _dueDate = null),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Estimated Duration',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [10, 15, 30, 45, 60, 90].map((mins) {
                final selected = _estimatedMinutes == mins;
                return ChoiceChip(
                  label: Text(mins >= 60 ? '${mins ~/ 60}h${mins % 60 == 0 ? '' : ' ${mins % 60}m'}' : '${mins}m'),
                  selected: selected,
                  onSelected: (isSelected) => setState(
                    () => _estimatedMinutes = isSelected ? mins : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Subtasks',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _subTaskController,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => _addSubTask(),
                    decoration: const InputDecoration(
                      hintText: 'Add a step...',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add_rounded),
                  onPressed: _addSubTask,
                ),
              ],
            ),
            if (_subtasks.isNotEmpty) ...[
              const SizedBox(height: 8),
              ..._subtasks.asMap().entries.map((entry) {
                final idx = entry.key;
                final sub = entry.value;
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Checkbox(
                    value: sub.isCompleted,
                    onChanged: (val) {
                      setState(() {
                        _subtasks[idx] =
                            sub.copyWith(isCompleted: val ?? false);
                      });
                    },
                  ),
                  title: Text(sub.title),
                  trailing: IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      setState(() => _subtasks.removeAt(idx));
                    },
                  ),
                );
              }),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: _save,
                icon: Icon(_isEditing ? Icons.save_rounded : Icons.add_task_rounded),
                label: Text(_isEditing ? 'Save Changes' : 'Add Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
