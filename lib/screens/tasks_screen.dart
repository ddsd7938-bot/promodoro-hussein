import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/app_controller.dart';
import '../widgets/glass_card.dart';

class TasksScreen extends StatefulWidget {
  final AppController controller;
  final VoidCallback onFocusTaskStarted;

  const TasksScreen({
    super.key,
    required this.controller,
    required this.onFocusTaskStarted,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _filterMode = 0; // 0: All, 1: Active, 2: Done
  String? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.settings;
    final isAr = s.languageCode == 'ar';
    final isDark = s.darkMode;
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);
    final accent = Color(s.accentColorValue);

    final filtered = c.tasks.where((t) {
      if (_filterMode == 1 && t.isCompleted) return false;
      if (_filterMode == 2 && !t.isCompleted) return false;
      if (_categoryFilter != null && t.categoryId != _categoryFilter) return false;
      return true;
    }).toList();

    final goalProgress = s.dailyGoalSessions > 0
        ? (c.todayFocusSessionsCount / s.dailyGoalSessions).clamp(0.0, 1.0)
        : 0.0;

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isAr ? 'مهامي وأهدافي' : 'Tasks & Goals',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: fg),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => _openTaskEditor(context, c, isDark, isAr),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(isAr ? 'مهمة جديدة' : 'New Task'),
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor:
                          accent.computeLuminance() > 0.6 ? Colors.black : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Daily Goal Progress Card
              GlassCard(
                isDark: isDark,
                opacity: s.glassOpacity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isAr ? 'هدف الجلسات اليومي' : 'Daily Session Goal',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                        Text(
                          '${c.todayFocusSessionsCount} / ${s.dailyGoalSessions} 🍅',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: goalProgress,
                        minHeight: 8,
                        backgroundColor: fg.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation(accent),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Filter Tabs + Category Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterPill(
                      label: isAr ? 'الكل (${c.tasks.length})' : 'All (${c.tasks.length})',
                      selected: _filterMode == 0,
                      accent: accent,
                      fg: fg,
                      onTap: () => setState(() => _filterMode = 0),
                    ),
                    const SizedBox(width: 6),
                    _FilterPill(
                      label: isAr ? 'قيد التنفيذ' : 'Active',
                      selected: _filterMode == 1,
                      accent: accent,
                      fg: fg,
                      onTap: () => setState(() => _filterMode = 1),
                    ),
                    const SizedBox(width: 6),
                    _FilterPill(
                      label: isAr ? 'مكتملة' : 'Done',
                      selected: _filterMode == 2,
                      accent: accent,
                      fg: fg,
                      onTap: () => setState(() => _filterMode = 2),
                    ),
                    const SizedBox(width: 12),
                    for (final cat in TaskCategory.all)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: FilterChip(
                          avatar: Icon(cat.icon, size: 15, color: cat.color),
                          label: Text(
                            isAr ? cat.nameAr : cat.nameEn,
                            style: TextStyle(fontSize: 11.5, color: fg),
                          ),
                          selected: _categoryFilter == cat.id,
                          selectedColor: cat.color.withValues(alpha: 0.25),
                          backgroundColor: fg.withValues(alpha: 0.06),
                          side: BorderSide.none,
                          showCheckmark: false,
                          onSelected: (sel) => setState(
                            () => _categoryFilter = sel ? cat.id : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              if (filtered.isEmpty)
                GlassCard(
                  isDark: isDark,
                  opacity: s.glassOpacity,
                  padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
                  child: Column(
                    children: [
                      Icon(Icons.checklist_rounded, size: 48, color: fg.withValues(alpha: 0.35)),
                      const SizedBox(height: 10),
                      Text(
                        isAr ? 'لا توجد مهام في هذا القسم حالياً' : 'No tasks here yet',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: fg),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isAr
                            ? 'أضف مهمة جديدة وحدد عدد جلسات برومودورو لها'
                            : 'Add a task and estimate its Pomodoro rounds',
                        style: TextStyle(fontSize: 12.5, color: fg.withValues(alpha: 0.6)),
                      ),
                    ],
                  ),
                ),

              for (final task in filtered) ...[
                _TaskCard(
                  task: task,
                  isActive: c.activeTaskId == task.id,
                  accent: accent,
                  fg: fg,
                  isDark: isDark,
                  glassOpacity: s.glassOpacity,
                  isAr: isAr,
                  onToggleDone: () => c.toggleTaskCompleted(task.id),
                  onToggleSubTask: (subId) => c.toggleSubTask(task.id, subId),
                  onFocusNow: () {
                    c.selectActiveTask(task.id);
                    c.selectPhaseManually(TimerPhase.focus);
                    widget.onFocusTaskStarted();
                  },
                  onEdit: () => _openTaskEditor(context, c, isDark, isAr, existing: task),
                  onDelete: () => c.deleteTask(task.id),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _openTaskEditor(
    BuildContext context,
    AppController c,
    bool isDark,
    bool isAr, {
    PomodoroTask? existing,
  }) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    final subCtrl = TextEditingController();
    String categoryId = existing?.categoryId ?? 'study';
    TaskPriority priority = existing?.priority ?? TaskPriority.medium;
    int est = existing?.estimatedPomodoros ?? 4;
    final subList = List<SubTask>.from(existing?.subTasks ?? []);

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF121622) : Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final fg = isDark ? Colors.white : const Color(0xFF0F172A);
          final accent = Color(c.settings.accentColorValue);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              16,
              18,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: fg.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    existing == null
                        ? (isAr ? 'إضافة مهمة جديدة' : 'Add New Task')
                        : (isAr ? 'تعديل المهمة' : 'Edit Task'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: fg),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    style: TextStyle(color: fg),
                    decoration: InputDecoration(
                      labelText: isAr ? 'عنوان المهمة' : 'Task Title',
                      filled: true,
                      fillColor: fg.withValues(alpha: 0.06),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 2,
                    style: TextStyle(color: fg, fontSize: 13.5),
                    decoration: InputDecoration(
                      labelText: isAr ? 'ملاحظات (اختياري)' : 'Notes (optional)',
                      filled: true,
                      fillColor: fg.withValues(alpha: 0.06),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isAr ? 'التصنيف' : 'Category',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: fg),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final cat in TaskCategory.all)
                        ChoiceChip(
                          avatar: Icon(cat.icon, size: 15, color: cat.color),
                          label: Text(isAr ? cat.nameAr : cat.nameEn,
                              style: TextStyle(fontSize: 12, color: fg)),
                          selected: categoryId == cat.id,
                          selectedColor: cat.color.withValues(alpha: 0.25),
                          backgroundColor: fg.withValues(alpha: 0.06),
                          showCheckmark: false,
                          onSelected: (_) => setModalState(() => categoryId = cat.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isAr ? 'الأولوية' : 'Priority',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: fg),
                      ),
                      Row(
                        children: [
                          _PriorityChip(
                            label: isAr ? 'عالية' : 'High',
                            selected: priority == TaskPriority.high,
                            color: Colors.redAccent,
                            fg: fg,
                            onTap: () => setModalState(() => priority = TaskPriority.high),
                          ),
                          const SizedBox(width: 6),
                          _PriorityChip(
                            label: isAr ? 'متوسطة' : 'Medium',
                            selected: priority == TaskPriority.medium,
                            color: Colors.amber,
                            fg: fg,
                            onTap: () => setModalState(() => priority = TaskPriority.medium),
                          ),
                          const SizedBox(width: 6),
                          _PriorityChip(
                            label: isAr ? 'عادية' : 'Normal',
                            selected: priority == TaskPriority.normal,
                            color: Colors.tealAccent,
                            fg: fg,
                            onTap: () => setModalState(() => priority = TaskPriority.normal),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isAr ? 'عدد الجلسات المقدّرة' : 'Estimated Pomodoros',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: fg),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => setModalState(() {
                              if (est > 1) est--;
                            }),
                            icon: Icon(Icons.remove_circle_outline, color: fg),
                          ),
                          Text(
                            '$est 🍅',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                          IconButton(
                            onPressed: () => setModalState(() {
                              if (est < 16) est++;
                            }),
                            icon: Icon(Icons.add_circle_outline, color: fg),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: subCtrl,
                          style: TextStyle(color: fg, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: isAr ? 'إضافة خطوة فرعية...' : 'Add subtask...',
                            hintStyle: TextStyle(color: fg.withValues(alpha: 0.45)),
                            filled: true,
                            fillColor: fg.withValues(alpha: 0.06),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: () {
                          final txt = subCtrl.text.trim();
                          if (txt.isEmpty) return;
                          setModalState(() {
                            subList.add(SubTask(
                              id: 'sub_${DateTime.now().microsecondsSinceEpoch}',
                              title: txt,
                            ));
                            subCtrl.clear();
                          });
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  for (final sub in subList)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(sub.title, style: TextStyle(color: fg, fontSize: 13)),
                      trailing: IconButton(
                        icon: Icon(Icons.close, size: 16, color: fg.withValues(alpha: 0.6)),
                        onPressed: () => setModalState(() => subList.remove(sub)),
                      ),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        final t = titleCtrl.text.trim();
                        if (t.isEmpty) return;
                        if (existing == null) {
                          await c.addTask(
                            title: t,
                            notes: notesCtrl.text.trim(),
                            categoryId: categoryId,
                            priority: priority,
                            estimatedPomodoros: est,
                            subTaskTitles: subList.map((e) => e.title).toList(),
                          );
                        } else {
                          await c.updateTask(existing.copyWith(
                            title: t,
                            notes: notesCtrl.text.trim(),
                            categoryId: categoryId,
                            priority: priority,
                            estimatedPomodoros: est,
                            subTasks: subList,
                          ));
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        existing == null
                            ? (isAr ? 'حفظ المهمة' : 'Create Task')
                            : (isAr ? 'حفظ التعديلات' : 'Save Changes'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final PomodoroTask task;
  final bool isActive;
  final Color accent;
  final Color fg;
  final bool isDark;
  final double glassOpacity;
  final bool isAr;
  final VoidCallback onToggleDone;
  final ValueChanged<String> onToggleSubTask;
  final VoidCallback onFocusNow;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TaskCard({
    required this.task,
    required this.isActive,
    required this.accent,
    required this.fg,
    required this.isDark,
    required this.glassOpacity,
    required this.isAr,
    required this.onToggleDone,
    required this.onToggleSubTask,
    required this.onFocusNow,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cat = TaskCategory.byId(task.categoryId);
    final priorityColor = task.priority == TaskPriority.high
        ? Colors.redAccent
        : (task.priority == TaskPriority.medium ? Colors.amber : Colors.tealAccent);

    return GlassCard(
      isDark: isDark,
      opacity: glassOpacity,
      borderColor: isActive ? accent.withValues(alpha: 0.7) : null,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onToggleDone,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.isCompleted ? accent : Colors.transparent,
                    border: Border.all(
                      color: task.isCompleted ? accent : fg.withValues(alpha: 0.45),
                      width: 2,
                    ),
                  ),
                  child: task.isCompleted
                      ? const Icon(Icons.check, size: 15, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: task.isCompleted ? fg.withValues(alpha: 0.45) : fg,
                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: priorityColor, shape: BoxShape.circle),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert_rounded, color: fg.withValues(alpha: 0.65), size: 20),
                onSelected: (val) {
                  if (val == 'edit') onEdit();
                  if (val == 'delete') onDelete();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text(isAr ? 'تعديل' : 'Edit')),
                  PopupMenuItem(value: 'delete', child: Text(isAr ? 'حذف' : 'Delete')),
                ],
              ),
            ],
          ),
          if (task.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              task.notes,
              style: TextStyle(fontSize: 12.5, color: fg.withValues(alpha: 0.65)),
            ),
          ],
          if (task.subTasks.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final sub in task.subTasks)
              InkWell(
                onTap: () => onToggleSubTask(sub.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Icon(
                        sub.done ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                        size: 17,
                        color: sub.done ? accent : fg.withValues(alpha: 0.45),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          sub.title,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: fg.withValues(alpha: sub.done ? 0.45 : 0.8),
                            decoration: sub.done ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: cat.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(cat.icon, size: 13, color: cat.color),
                    const SizedBox(width: 4),
                    Text(
                      isAr ? cat.nameAr : cat.nameEn,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: cat.color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '🍅 ${task.completedPomodoros} / ${task.estimatedPomodoros}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg.withValues(alpha: 0.75)),
              ),
              const Spacer(),
              if (!task.isCompleted)
                FilledButton.tonalIcon(
                  onPressed: onFocusNow,
                  icon: Icon(Icons.play_arrow_rounded, size: 17, color: accent),
                  label: Text(
                    isActive
                        ? (isAr ? 'محددة الآن' : 'Active')
                        : (isAr ? 'ركّز الآن' : 'Focus'),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: accent.withValues(alpha: 0.16),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: const Size(0, 32),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final Color fg;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.accent,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : fg.withValues(alpha: 0.8),
        ),
      ),
      selected: selected,
      selectedColor: accent,
      backgroundColor: fg.withValues(alpha: 0.08),
      side: BorderSide.none,
      showCheckmark: false,
      onSelected: (_) => onTap(),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final Color fg;
  final VoidCallback onTap;

  const _PriorityChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 11.5, color: fg)),
      selected: selected,
      selectedColor: color.withValues(alpha: 0.25),
      backgroundColor: fg.withValues(alpha: 0.07),
      side: BorderSide(color: selected ? color : Colors.transparent),
      showCheckmark: false,
      onSelected: (_) => onTap(),
    );
  }
}
