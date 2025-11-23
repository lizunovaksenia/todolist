import 'package:flutter/material.dart';
import 'task.dart';

class CalendarScreen extends StatefulWidget {
  final Map<String, List<Map<String, dynamic>>> tasksByDate;
  final Function(Map<String, List<Map<String, dynamic>>>)? onTasksUpdated;

  const CalendarScreen({
    super.key,
    required this.tasksByDate,
    this.onTasksUpdated,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _currentMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
    _selectedDate = DateTime.now();
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  void _addTask(Map<String, dynamic> taskData) {
    final updatedTasks = Map<String, List<Map<String, dynamic>>>.from(widget.tasksByDate);
    final dateKey = _getDateKey(taskData['date']);

    if (updatedTasks.containsKey(dateKey)) {
      updatedTasks[dateKey]!.add(taskData);
    } else {
      updatedTasks[dateKey] = [taskData];
    }

    widget.onTasksUpdated?.call(updatedTasks);
    setState(() {});
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    });
  }

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    });
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  void _toggleTaskCompletion(String taskId, DateTime date) {
    final updatedTasks = Map<String, List<Map<String, dynamic>>>.from(widget.tasksByDate);
    final dateKey = _getDateKey(date);
    final tasks = updatedTasks[dateKey];

    if (tasks != null) {
      final task = tasks.firstWhere(
            (task) => task['id'] == taskId,
        orElse: () => <String, dynamic>{},
      );
      if (task.isNotEmpty) {
        task['isCompleted'] = !(task['isCompleted'] ?? false);
        widget.onTasksUpdated?.call(updatedTasks);
        setState(() {});
      }
    }
  }

  void _deleteTask(String taskId, DateTime date) {
    final updatedTasks = Map<String, List<Map<String, dynamic>>>.from(widget.tasksByDate);
    final dateKey = _getDateKey(date);
    updatedTasks[dateKey]?.removeWhere((task) => task['id'] == taskId);

    widget.onTasksUpdated?.call(updatedTasks);
    setState(() {});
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

  bool _isCurrentMonth(DateTime date) {
    return date.month == _currentMonth.month && date.year == _currentMonth.year;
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

  List<DateTime> _getCalendarDays() {
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);

    final firstMonday = firstDayOfMonth.subtract(Duration(days: firstDayOfMonth.weekday - 1));
    final lastSunday = lastDayOfMonth.add(Duration(days: 7 - lastDayOfMonth.weekday));

    final List<DateTime> days = [];
    DateTime currentDay = firstMonday;

    while (currentDay.isBefore(lastSunday) || currentDay.isAtSameMomentAs(lastSunday)) {
      days.add(currentDay);
      currentDay = currentDay.add(const Duration(days: 1));
    }

    return days;
  }

  int _getTaskCountForDate(DateTime date) {
    return widget.tasksByDate[_getDateKey(date)]?.length ?? 0;
  }

  List<Map<String, dynamic>> _getTasksForSelectedDate() {
    return widget.tasksByDate[_getDateKey(_selectedDate)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final calendarDays = _getCalendarDays();
    final tasksForSelectedDate = _getTasksForSelectedDate();
    final weeks = _groupDaysByWeeks(calendarDays);

    return Scaffold(
      backgroundColor: const Color(0xFFDF9BF6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Календарь',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TaskScreen(onTaskCreated: _addTask),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _previousMonth,
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                  ),
                  Text(
                    '${_getMonthName(_currentMonth.month)} ${_currentMonth.year}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: _nextMonth,
                    icon: const Icon(Icons.chevron_right, color: Colors.white),
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(7, (index) {
                  return Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        _getWeekdayName(index + 1),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            Expanded(
              flex: 2,
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.builder(
                  itemCount: weeks.length,
                  itemBuilder: (context, weekIndex) {
                    return Table(
                      children: [
                        TableRow(
                          children: List.generate(7, (dayIndex) {
                            final dateIndex = weekIndex * 7 + dayIndex;
                            if (dateIndex >= calendarDays.length) {
                              return const SizedBox.shrink();
                            }
                            final date = calendarDays[dateIndex];
                            final isCurrentMonth = _isCurrentMonth(date);
                            final taskCount = _getTaskCountForDate(date);

                            return GestureDetector(
                              onTap: () => _selectDate(date),
                              child: Container(
                                margin: const EdgeInsets.all(2),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _isSelected(date)
                                      ? const Color(0xFFDF9BF6)
                                      : _isToday(date)
                                      ? const Color(0xFFF6DAFF)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: _isSelected(date)
                                        ? const Color(0xFFDF9BF6)
                                        : Colors.transparent,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      date.day.toString(),
                                      style: TextStyle(
                                        color: _isSelected(date)
                                            ? Colors.white
                                            : isCurrentMonth
                                            ? Colors.black
                                            : Colors.grey,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (taskCount > 0)
                                      Container(
                                        margin: const EdgeInsets.only(top: 2),
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: _isSelected(date) ? Colors.white : const Color(0xFFDF9BF6),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          taskCount.toString(),
                                          style: TextStyle(
                                            color: _isSelected(date) ? const Color(0xFFDF9BF6) : Colors.white,
                                            fontSize: 8,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            Expanded(
              flex: 3,
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_selectedDate.day} ${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          '${tasksForSelectedDate.length} ${_getTaskWord(tasksForSelectedDate.length)}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Expanded(
                      child: tasksForSelectedDate.isNotEmpty
                          ? ListView(
                        children: tasksForSelectedDate.map((task) {
                          return _buildTaskItem(task);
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
                          ],
                        ),
                      ),
                    ),
                  ],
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
                    onPressed: () {},
                    icon: const Icon(Icons.calendar_today, color: Colors.white),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/category');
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

  Widget _buildTaskItem(Map<String, dynamic> task) {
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
      onDismissed: (direction) => _deleteTask(taskId, task['date'] ?? DateTime.now()),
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
              onChanged: (value) => _toggleTaskCompletion(taskId, task['date'] ?? DateTime.now()),
              activeColor: const Color(0xFFDF9BF6),
            ),
          ],
        ),
      ),
    );
  }

  List<List<DateTime>> _groupDaysByWeeks(List<DateTime> days) {
    final List<List<DateTime>> weeks = [];
    for (int i = 0; i < days.length; i += 7) {
      final end = i + 7;
      weeks.add(
        days.sublist(i, end > days.length ? days.length : end),
      );
    }
    return weeks;
  }

  String _getTaskWord(int count) {
    if (count % 10 == 1 && count % 100 != 11) return 'задача';
    if (count % 10 >= 2 && count % 10 <= 4 && (count % 100 < 10 || count % 100 >= 20)) {
      return 'задачи';
    }
    return 'задач';
  }
}