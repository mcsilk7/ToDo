import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../widgets/calendar_widget.dart';
import '../widgets/task_list.dart';
import '../widgets/add_task_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  List<Task> _tasks = [];
  bool _showCalendar = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksString = prefs.getString('tasks');
    if (tasksString != null) {
      final List decoded = jsonDecode(tasksString);
      setState(() {
        _tasks = decoded.map((e) => Task.fromJson(e)).toList();
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString('tasks', encoded);
  }

  void _addTask(String title, int priority) {
    setState(() {
      _tasks.add(Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        date: _selectedDay,
        priority: priority,
      ));
    });
    _saveTasks();
  }

  void _toggleTask(String id) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == id);
      task.isDone = !task.isDone;
    });
    _saveTasks();
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks.removeWhere((t) => t.id == id);
    });
    _saveTasks();
  }

  List<Task> get _tasksForSelectedDay {
    final filtered = _tasks.where((task) {
      return task.date.year == _selectedDay.year &&
          task.date.month == _selectedDay.month &&
          task.date.day == _selectedDay.day;
    }).toList();

    filtered.sort((a, b) {
      if (a.isDone != b.isDone) {
        return a.isDone ? 1 : -1;
      }
      return b.priority.compareTo(a.priority);
    });

    return filtered;
  }

  // Grupuje wszystkie zadania po dniach (posortowane)
  Map<DateTime, List<Task>> get _groupedTasks {
    final Map<DateTime, List<Task>> grouped = {};
    
    for (var task in _tasks) {
      final dateKey = DateTime(task.date.year, task.date.month, task.date.day);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(task);
    }

    // Sortuj zadania w każdej grupie
    grouped.forEach((key, value) {
      value.sort((a, b) {
        if (a.isDone != b.isDone) {
          return a.isDone ? 1 : -1;
        }
        return b.priority.compareTo(a.priority);
      });
    });

    // Posortuj klucze (daty) - najnowsze na górze
    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) => a.compareTo(b));
    
    return {for (var k in sortedKeys) k: grouped[k]!};
  }

  int get _completedCount =>
      _tasksForSelectedDay.where((t) => t.isDone).length;

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AddTaskDialog(onAdd: _addTask),
    );
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) return 'Dzisiaj';
    if (date == tomorrow) return 'Jutro';
    if (date == yesterday) return 'Wczoraj';
    
    return DateFormat('EEEE, d MMMM').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // Header z gradientem
              Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x402B73AD),
                      blurRadius: 15,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.check_circle_outline,
                                  color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'My Todo',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _showCalendar = !_showCalendar;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: _showCalendar
                                  ? Colors.white.withOpacity(0.3)
                                  : Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withOpacity(
                                    _showCalendar ? 0.6 : 0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _showCalendar
                                      ? Icons.calendar_month_rounded
                                      : Icons.calendar_today_outlined,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _showCalendar ? 'Ukryj' : 'Pokaż',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _statItem(
                              'Wszystkie',
                              _showCalendar
                                  ? '${_tasksForSelectedDay.length}'
                                  : '${_tasks.length}',
                              Icons.list_alt_rounded,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: Colors.white.withOpacity(0.3),
                          ),
                          Expanded(
                            child: _statItem(
                              'Wykonane',
                              _showCalendar
                                  ? '$_completedCount'
                                  : '${_tasks.where((t) => t.isDone).length}',
                              Icons.check_circle_rounded,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: Colors.white.withOpacity(0.3),
                          ),
                          Expanded(
                            child: _statItem(
                              'Pozostałe',
                              _showCalendar
                                  ? '${_tasksForSelectedDay.length - _completedCount}'
                                  : '${_tasks.where((t) => !t.isDone).length}',
                              Icons.pending_actions_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Kalendarz
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _showCalendar
                      ? Padding(
                          key: const ValueKey('calendar'),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: CalendarWidget(
                            selectedDay: _selectedDay,
                            focusedDay: _focusedDay,
                            allTasks: _tasks,
                            onDaySelected: (selected, focused) {
                              setState(() {
                                _selectedDay = selected;
                                _focusedDay = focused;
                              });
                            },
                          ),
                        )
                      : const SizedBox(
                          key: ValueKey('empty'),
                          width: double.infinity,
                        ),
                ),
              ),
              SizedBox(height: _showCalendar ? 16 : 0),
              // Lista zadań - zależna od trybu
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _showCalendar
                    ? TaskList(
                        selectedDay: _selectedDay,
                        tasks: _tasksForSelectedDay,
                        onToggle: _toggleTask,
                        onDelete: _deleteTask,
                      )
                    : _buildAllTasksView(),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.accentGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: _showAddTaskDialog,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
        ),
      ),
    );
  }

  // Widok wszystkich zadań pogrupowanych po dniach
  Widget _buildAllTasksView() {
    final grouped = _groupedTasks;

    if (grouped.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.inbox_rounded,
                  size: 50,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Brak zadań',
                style: TextStyle(
                  color: AppColors.dark,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dodaj nowe zadanie przyciskiem +',
                style: TextStyle(
                  color: AppColors.dark.withOpacity(0.6),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        final date = entry.key;
        final dayTasks = entry.value;

        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: TaskList(
            selectedDay: date,
            tasks: dayTasks,
            onToggle: _toggleTask,
            onDelete: _deleteTask,
            customHeaderText: _formatDateHeader(date),
          ),
        );
      }).toList(),
    );
  }

  Widget _statItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}