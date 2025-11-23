import 'package:flutter/material.dart';
import 'task.dart';

class CategoryScreen extends StatefulWidget {
  final Map<String, List<Map<String, dynamic>>> tasksByDate;
  final Function(Map<String, List<Map<String, dynamic>>>)? onTasksUpdated;

  const CategoryScreen({
    super.key,
    required this.tasksByDate,
    this.onTasksUpdated,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late DateTime _currentDate;
  late List<DateTime> _currentWeek;
  late DateTime _selectedDate;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _currentDate = DateTime.now();
    _selectedDate = _currentDate;
    _updateWeekDates();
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
      _selectedCategory = null;
    });
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = _selectedCategory == category ? null : category;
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

  int _getTaskCountForCategory(String category) {
    final tasksForSelectedDate = widget.tasksByDate[_getDateKey(_selectedDate)] ?? [];
    return tasksForSelectedDate.where((task) => task['category'] == category).length;
  }

  int _getTaskCountForDate(DateTime date) {
    return widget.tasksByDate[_getDateKey(date)]?.length ?? 0;
  }

  List<Map<String, dynamic>> _getTasksForCategory(String category) {
    final tasksForSelectedDate = widget.tasksByDate[_getDateKey(_selectedDate)] ?? [];
    return tasksForSelectedDate.where((task) => task['category'] == category).toList();
  }

  List<Map<String, dynamic>> _getCategories() {
    return [
      {
        'name': 'Идеи',
        'icon': Icons.lightbulb_outline,
        'color': const Color(0xFFFFD700),
        'taskCount': _getTaskCountForCategory('Идеи'),
      },
      {
        'name': 'Питание',
        'icon': Icons.restaurant,
        'color': const Color(0xFFFF6B6B),
        'taskCount': _getTaskCountForCategory('Питание'),
      },
      {
        'name': 'Работа',
        'icon': Icons.work_outline,
        'color': const Color(0xFF4ECDC4),
        'taskCount': _getTaskCountForCategory('Работа'),
      },
      {
        'name': 'Спорт',
        'icon': Icons.directions_run,
        'color': const Color(0xFF45B7D1),
        'taskCount': _getTaskCountForCategory('Спорт'),
      },
      {
        'name': 'Учеба',
        'icon': Icons.school,
        'color': const Color(0xFF96CEB4),
        'taskCount': _getTaskCountForCategory('Учеба'),
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final categories = _getCategories();
    final selectedCategoryTasks = _selectedCategory != null
        ? _getTasksForCategory(_selectedCategory!)
        : <Map<String, dynamic>>[];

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
          'Категории',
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
            // Заголовок с выбранной датой
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                '${_selectedDate.day} ${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Навигация по неделе
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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

            // Дни недели - уменьшаем высоту
            SizedBox(
              height: 70, // Уменьшаем высоту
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

            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Выбери категорию',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Основной контент - используем Expanded с ограничением
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _selectedCategory == null
                    ? _buildCategoriesList(categories)
                    : _buildTasksList(selectedCategoryTasks),
              ),
            ),

            // Нижняя панель навигации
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
                      Navigator.pushNamed(context, '/calendar');
                    },
                    icon: const Icon(Icons.calendar_today, color: Colors.white),
                  ),
                  IconButton(
                    onPressed: () {},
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
        width: 60, // Уменьшаем ширину
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withOpacity(0.73)
              : isToday
              ? Colors.white.withOpacity(0.3)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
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
                fontSize: 16, // Уменьшаем шрифт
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
                fontSize: 12, // Уменьшаем шрифт
              ),
            ),
            if (taskCount > 0)
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFDF9BF6) : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  taskCount.toString(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFFDF9BF6),
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesList(List<Map<String, dynamic>> categories) {
    return ListView(
      children: categories.map((category) {
        return _buildCategoryItem(category);
      }).toList(),
    );
  }

  Widget _buildCategoryItem(Map<String, dynamic> category) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8), // Уменьшаем отступ
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: category['color'].withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            category['icon'],
            color: category['color'],
            size: 20,
          ),
        ),
        title: Text(
          category['name'],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16, // Уменьшаем шрифт
          ),
        ),
        subtitle: Text(
          '${category['taskCount']} ${_getTaskWord(category['taskCount'])}',
          style: const TextStyle(
            fontSize: 12, // Уменьшаем шрифт
            color: Colors.grey,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: () => _selectCategory(category['name']),
      ),
    );
  }

  Widget _buildTasksList(List<Map<String, dynamic>> tasks) {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() { _selectedCategory = null; }),
              icon: const Icon(Icons.arrow_back),
            ),
            Text(
              _selectedCategory!,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const Spacer(),
            Text(
              '${tasks.length} ${_getTaskWord(tasks.length)}',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        Expanded(
          child: tasks.isNotEmpty
              ? ListView(
            children: tasks.map((task) {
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
                  size: 40, // Уменьшаем иконку
                ),
                SizedBox(height: 8),
                Text(
                  'Нет задач в этой категории\nна выбранную дату',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14, // Уменьшаем шрифт
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskItem(Map<String, dynamic> task) {
    final taskId = task['id'] ?? '';
    final taskTime = task['time'] ?? '';
    final taskTitle = task['title'] ?? '';
    final taskDescription = task['description'] ?? '';
    final isCompleted = task['isCompleted'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6DAFF).withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFDF9BF6),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              taskTime,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  taskTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                    color: isCompleted ? Colors.grey : Colors.black,
                  ),
                ),
                if (taskDescription.isNotEmpty)
                  Text(
                    taskDescription,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                    ),
                  ),
              ],
            ),
          ),
          Checkbox(
            value: isCompleted,
            onChanged: (value) => _toggleTaskCompletion(taskId, task['date'] ?? DateTime.now()),
            activeColor: const Color(0xFFDF9BF6),
          ),
        ],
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
}