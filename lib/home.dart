import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'task.dart';
import 'category.dart';
import 'calendar.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, List<Map<String, dynamic>>> tasksByDate;
  final Function(Map<String, List<Map<String, dynamic>>>)? onTasksUpdated;

  const HomeScreen({
    super.key,
    required this.tasksByDate,
    this.onTasksUpdated,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _currentDate;
  late List<DateTime> _currentWeek;
  late DateTime _selectedDate;
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _currentDate = DateTime.now();
    _selectedDate = _currentDate;
    _updateWeekDates();
    _loadTasksFromSupabase();
  }

  // Загрузка задач из Supabase
  Future<void> _loadTasksFromSupabase() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final response = await _supabase
          .from('to_do_list')
          .select()
          .eq('user_id', user.id)
          .order('date', ascending: true);

      if (response != null) {
        final Map<String, List<Map<String, dynamic>>> loadedTasks = {};

        for (final task in response) {
          final date = DateTime.parse(task['date']).toLocal();
          final dateKey = _getDateKey(date);

          if (!loadedTasks.containsKey(dateKey)) {
            loadedTasks[dateKey] = [];
          }

          loadedTasks[dateKey]!.add({
            'id': task['id'],
            'title': task['title'],
            'description': task['description'] ?? '',
            'time': task['time'] ?? '',
            'category': task['category'] ?? '',
            'date': date,
            'isCompleted': task['is_completed'] ?? false,
          });
        }

        widget.onTasksUpdated?.call(loadedTasks);
      }
    } catch (e) {
      print('Error loading tasks: $e');
    }
  }

  // Сохранение задачи в Supabase
  Future<void> _saveTaskToSupabase(Map<String, dynamic> taskData) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      await _supabase.from('to_do_list').insert({
        'user_id': user.id,
        'title': taskData['title'],
        'description': taskData['description'],
        'time': taskData['time'],
        'category': taskData['category'],
        'date': taskData['date'].toIso8601String().split('T')[0],
        'is_completed': taskData['isCompleted'],
      });
    } catch (e) {
      print('Error saving task: $e');
      throw Exception('Не удалось сохранить задачу');
    }
  }

  // Обновление задачи в Supabase
  Future<void> _updateTaskInSupabase(String taskId, Map<String, dynamic> updates) async {
    try {
      await _supabase
          .from('to_do_list')
          .update(updates)
          .eq('id', taskId);
    } catch (e) {
      print('Error updating task: $e');
      throw Exception('Не удалось обновить задачу');
    }
  }

  // Удаление задачи из Supabase
  Future<void> _deleteTaskFromSupabase(String taskId) async {
    try {
      await _supabase
          .from('to_do_list')
          .delete()
          .eq('id', taskId);
    } catch (e) {
      print('Error deleting task: $e');
      throw Exception('Не удалось удалить задачу');
    }
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  void _addTask(Map<String, dynamic> taskData) async {
    try {
      // Сначала сохраняем в Supabase
      await _saveTaskToSupabase(taskData);

      // Затем обновляем локальное состояние
      final updatedTasks = Map<String, List<Map<String, dynamic>>>.from(widget.tasksByDate);
      final dateKey = _getDateKey(taskData['date']);

      if (updatedTasks.containsKey(dateKey)) {
        updatedTasks[dateKey]!.add(taskData);
      } else {
        updatedTasks[dateKey] = [taskData];
      }

      widget.onTasksUpdated?.call(updatedTasks);

      // Показываем уведомление об успехе
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Задача создана!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _updateWeekDates() {
    final monday = _currentDate.subtract(Duration(days: _currentDate.weekday - 1));
    _currentWeek = List.generate(7, (index) => monday.add(Duration(days: index)));
  }

  void _nextWeek() {
    setState(() {
      _currentDate = _currentDate.add(const Duration(days: 7));
      _updateWeekDates();
    });
  }

  void _previousWeek() {
    setState(() {
      _currentDate = _currentDate.subtract(const Duration(days: 7));
      _updateWeekDates();
    });
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  void _deleteTask(String taskId, DateTime date) async {
    try {
      // Удаляем из Supabase
      await _deleteTaskFromSupabase(taskId);

      // Удаляем локально
      final updatedTasks = Map<String, List<Map<String, dynamic>>>.from(widget.tasksByDate);
      final dateKey = _getDateKey(date);
      updatedTasks[dateKey]?.removeWhere((task) => task['id'] == taskId);

      widget.onTasksUpdated?.call(updatedTasks);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Задача удалена'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка при удалении: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _toggleTaskCompletion(String taskId, DateTime date) async {
    try {
      final updatedTasks = Map<String, List<Map<String, dynamic>>>.from(widget.tasksByDate);
      final dateKey = _getDateKey(date);
      final tasks = updatedTasks[dateKey];

      if (tasks != null) {
        final taskIndex = tasks.indexWhere((task) => task['id'] == taskId);
        if (taskIndex != -1) {
          final newCompletionStatus = !(tasks[taskIndex]['isCompleted'] ?? false);

          // Обновляем в Supabase
          await _updateTaskInSupabase(taskId, {
            'is_completed': newCompletionStatus,
            'updated_at': DateTime.now().toIso8601String(),
          });

          // Обновляем локально
          tasks[taskIndex]['isCompleted'] = newCompletionStatus;
          widget.onTasksUpdated?.call(updatedTasks);
        }
      }
    } catch (e) {
      print('Error toggling task completion: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка при обновлении задачи: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool _isSelected(DateTime date) {
    return date.year == _selectedDate.year &&
        date.month == _selectedDate.month &&
        date.day == _selectedDate.day;
  }

  String _getWeekdayName(int weekday) {
    switch (weekday) {
      case 1: return 'Пн';
      case 2: return 'Вт';
      case 3: return 'Ср';
      case 4: return 'Чт';
      case 5: return 'Пт';
      case 6: return 'Сб';
      case 7: return 'Вс';
      default: return '';
    }
  }

  String _getMonthName(int month) {
    switch (month) {
      case 1: return 'Январь';
      case 2: return 'Февраль';
      case 3: return 'Март';
      case 4: return 'Апрель';
      case 5: return 'Май';
      case 6: return 'Июнь';
      case 7: return 'Июль';
      case 8: return 'Август';
      case 9: return 'Сентябрь';
      case 10: return 'Октябрь';
      case 11: return 'Ноябрь';
      case 12: return 'Декабрь';
      default: return '';
    }
  }

  String _getSelectedDateTitle() {
    if (_isToday(_selectedDate)) {
      return 'Сегодня';
    } else if (_selectedDate.day == _currentDate.add(const Duration(days: 1)).day) {
      return 'Завтра';
    } else {
      return '${_selectedDate.day} ${_getMonthName(_selectedDate.month).substring(0, 3)}';
    }
  }

  int _getTaskCountForDate(DateTime date) {
    return widget.tasksByDate[_getDateKey(date)]?.length ?? 0;
  }

  List<Map<String, dynamic>> _getTasksForSelectedDate() {
    return widget.tasksByDate[_getDateKey(_selectedDate)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final tasksForSelectedDate = _getTasksForSelectedDate();
    final taskCount = _getTaskCountForDate(_selectedDate);

    return Scaffold(
      backgroundColor: const Color(0xFFDF9BF6),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getSelectedDateTitle(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$taskCount ${_getTaskWord(taskCount)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskScreen(onTaskCreated: _addTask),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.73),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Создать'),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _previousWeek,
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                  ),
                  Text(
                    '${_getMonthName(_currentWeek.first.month)} ${_currentWeek.first.year}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: _nextWeek,
                    icon: const Icon(Icons.chevron_right, color: Colors.white),
                  ),
                ],
              ),
            ),

            Container(
              height: 100,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _currentWeek.map((date) {
                  final taskCount = _getTaskCountForDate(date);
                  return _buildDateItem(
                    date.day.toString(),
                    _getWeekdayName(date.weekday),
                    taskCount: taskCount,
                    isToday: _isToday(date),
                    isSelected: _isSelected(date),
                    isCurrentMonth: date.month == _currentDate.month,
                    onTap: () => _selectDate(date),
                  );
                }).toList(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Мои задачи',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (tasksForSelectedDate.isNotEmpty)
                    Text(
                      '${tasksForSelectedDate.length} ${_getTaskWord(tasksForSelectedDate.length)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: tasksForSelectedDate.isNotEmpty
                    ? ListView(
                  children: tasksForSelectedDate.map((task) {
                    return _buildTaskItem(
                      task,
                      onDelete: () => _deleteTask(task['id'] ?? '', task['date'] ?? DateTime.now()),
                      onToggle: () => _toggleTaskCompletion(task['id'] ?? '', task['date'] ?? DateTime.now()),
                    );
                  }).toList(),
                )
                    : const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_note,
                        color: Colors.grey,
                        size: 48,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'На этот день задач нет',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Создайте первую задачу',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Container(
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/home');
                    },
                    icon: const Icon(Icons.home, color: Colors.white),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CalendarScreen(
                            tasksByDate: widget.tasksByDate,
                            onTasksUpdated: widget.onTasksUpdated,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_today, color: Colors.white),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoryScreen(
                            tasksByDate: widget.tasksByDate,
                            onTasksUpdated: widget.onTasksUpdated,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.menu, color: Colors.white),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/settings');
                    },
                    icon: const Icon(Icons.settings, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTaskWord(int count) {
    if (count % 10 == 1 && count % 100 != 11) return 'задача';
    if (count % 10 >= 2 && count % 10 <= 4 && (count % 100 < 10 || count % 100 >= 20)) {
      return 'задачи';
    }
    return 'задач';
  }

  Widget _buildDateItem(
      String day,
      String weekday, {
        required int taskCount,
        required bool isToday,
        required bool isSelected,
        required bool isCurrentMonth,
        required VoidCallback onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withOpacity(0.73)
              : isToday
              ? Colors.white.withOpacity(0.3)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.5),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day,
              style: TextStyle(
                color: isSelected
                    ? Colors.black
                    : isCurrentMonth
                    ? Colors.white
                    : Colors.white.withOpacity(0.5),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              weekday,
              style: TextStyle(
                color: isSelected
                    ? Colors.black
                    : isCurrentMonth
                    ? Colors.white
                    : Colors.white.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
            if (taskCount > 0)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFDF9BF6) : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  taskCount.toString(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFFDF9BF6),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskItem(
      Map<String, dynamic> task, {
        required VoidCallback onDelete,
        required VoidCallback onToggle,
      }) {
    final taskId = task['id'] ?? '';
    final taskTime = task['time'] ?? '';
    final taskTitle = task['title'] ?? '';
    final taskDescription = task['description'] ?? '';
    final taskCategory = task['category'] ?? '';
    final isCompleted = task['isCompleted'] ?? false;

    return Dismissible(
      key: Key(taskId),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) => onDelete(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF6DAFF).withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDF9BF6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                taskTime,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    taskTitle,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: isCompleted
                          ? Colors.grey
                          : Colors.black,
                    ),
                  ),
                  if (taskDescription.isNotEmpty)
                    Text(
                      taskDescription,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  if (taskCategory.isNotEmpty)
                    Text(
                      taskCategory,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            Checkbox(
              value: isCompleted,
              onChanged: (value) => onToggle(),
              activeColor: const Color(0xFFDF9BF6),
            ),
          ],
        ),
      ),
    );
  }
}