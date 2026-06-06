import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class AdminChallengeEditorScreen extends StatefulWidget {
  final String? challengeId;
  final Map<String, dynamic>? existingData;

  const AdminChallengeEditorScreen({
    super.key,
    this.challengeId,
    this.existingData,
  });

  @override
  State<AdminChallengeEditorScreen> createState() =>
      _AdminChallengeEditorScreenState();
}

class _AdminChallengeEditorScreenState
    extends State<AdminChallengeEditorScreen> {
  static const _bg = Color(0xFF06070A);
  static const _gold = Color(0xFFE7C44D);
  static const _surface = Color(0xFF111215);
  static const _inputBg = Color(0xFF1E1E23);
  static const _subtle = Color(0xFF8A8A8A);

  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  String _difficulty = 'Easy';
  int _totalDays = 7;
  final Map<int, List<TextEditingController>> _taskCtrs = {};
  bool _saving = false;

  static const _difficulties = ['Easy', 'Medium', 'Hard', 'Expert'];

  @override
  void initState() {
    super.initState();
    final d = widget.existingData;
    _nameCtrl = TextEditingController(text: d?['name'] ?? '');
    _descCtrl = TextEditingController(text: d?['description'] ?? '');
    _difficulty = d?['difficulty'] ?? 'Easy';
    _totalDays = d?['totalDays'] ?? 7;

    final tasks = d?['tasks'] as Map<String, dynamic>?;
    for (int day = 1; day <= _totalDays; day++) {
      final dayList = tasks?[day.toString()] as List<dynamic>?;
      if (dayList != null && dayList.isNotEmpty) {
        _taskCtrs[day] =
            dayList.map((t) => TextEditingController(text: t.toString())).toList();
      } else {
        _taskCtrs[day] = [TextEditingController()];
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    for (final list in _taskCtrs.values) {
      for (final c in list) c.dispose();
    }
    super.dispose();
  }

  void _adjustDays(int newDays) {
    if (newDays < 1 || newDays > 30) return;
    setState(() {
      for (int d = newDays + 1; d <= _totalDays; d++) {
        for (final c in _taskCtrs[d] ?? []) c.dispose();
        _taskCtrs.remove(d);
      }
      for (int d = _totalDays + 1; d <= newDays; d++) {
        _taskCtrs[d] = [TextEditingController()];
      }
      _totalDays = newDays;
    });
  }

  void _addTask(int day) {
    setState(() => _taskCtrs[day]!.add(TextEditingController()));
  }

  void _removeTask(int day, int idx) {
    if ((_taskCtrs[day]?.length ?? 0) <= 1) return;
    setState(() {
      _taskCtrs[day]![idx].dispose();
      _taskCtrs[day]!.removeAt(idx);
    });
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _snack('Challenge name is required');
      return;
    }

    final tasks = <String, List<String>>{};
    for (int d = 1; d <= _totalDays; d++) {
      final list = (_taskCtrs[d] ?? [])
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      if (list.isNotEmpty) tasks[d.toString()] = list;
    }

    final data = {
      'name': name,
      'description': _descCtrl.text.trim(),
      'difficulty': _difficulty,
      'totalDays': _totalDays,
      'tasks': tasks,
    };

    setState(() => _saving = true);
    try {
      if (widget.challengeId != null) {
        await AdminService.updateChallenge(widget.challengeId!, data);
      } else {
        await AdminService.addChallenge(data);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _snack('Error: ${e.toString()}');
      setState(() => _saving = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.challengeId != null;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _gold),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? 'Edit Challenge' : 'New Challenge',
          style: const TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(color: _gold, strokeWidth: 2),
                  )
                : const Text('SAVE',
                    style: TextStyle(color: _gold, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('CHALLENGE NAME'),
            const SizedBox(height: 8),
            _field(_nameCtrl, 'Enter challenge name'),
            const SizedBox(height: 16),

            _label('DESCRIPTION'),
            const SizedBox(height: 8),
            _field(_descCtrl, 'Enter description', maxLines: 3),
            const SizedBox(height: 16),

            _label('DIFFICULTY'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: _inputBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButton<String>(
                value: _difficulty,
                isExpanded: true,
                dropdownColor: _inputBg,
                underline: const SizedBox.shrink(),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                icon: const Icon(Icons.keyboard_arrow_down, color: _subtle),
                items: _difficulties
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) => setState(() => _difficulty = v!),
              ),
            ),
            const SizedBox(height: 16),

            _label('TOTAL DAYS'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: _inputBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, color: _gold),
                    onPressed: () => _adjustDays(_totalDays - 1),
                    constraints:
                        const BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        '$_totalDays days',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, color: _gold),
                    onPressed: () => _adjustDays(_totalDays + 1),
                    constraints:
                        const BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _label('TASKS BY DAY'),
            const SizedBox(height: 12),

            ...List.generate(_totalDays, (i) => _dayCard(i + 1)),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _dayCard(int day) {
    final ctrls = _taskCtrs[day] ?? [];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2A2A2F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A1F),
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Day $day',
                  style: const TextStyle(
                      color: _gold, fontSize: 12, fontWeight: FontWeight.w700),
                ),
                GestureDetector(
                  onTap: () => _addTask(day),
                  child: const Row(
                    children: [
                      Icon(Icons.add_circle_outline, color: _gold, size: 14),
                      SizedBox(width: 4),
                      Text('Add Task',
                          style: TextStyle(color: _gold, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: List.generate(
                ctrls.length,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: _gold.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                                color: _gold,
                                fontSize: 10,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: ctrls[i],
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            hintText: 'Enter task description...',
                            hintStyle:
                                const TextStyle(color: _subtle, fontSize: 12),
                            filled: true,
                            fillColor: _inputBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      if (ctrls.length > 1)
                        IconButton(
                          icon: const Icon(Icons.close,
                              color: Color(0xFF555555), size: 16),
                          onPressed: () => _removeTask(day, i),
                          constraints:
                              const BoxConstraints(minWidth: 30, minHeight: 30),
                          padding: EdgeInsets.zero,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          color: _subtle,
          fontSize: 9,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w600,
        ),
      );

  Widget _field(TextEditingController ctrl, String hint, {int maxLines = 1}) =>
      Container(
        decoration: BoxDecoration(
          color: _inputBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            hintText: hint,
            hintStyle: const TextStyle(color: _subtle, fontSize: 13),
          ),
        ),
      );
}
