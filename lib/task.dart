import 'package:flutter/material.dart';

class TaskScreen extends StatefulWidget {
  final Function(Map<String, dynamic>)? onTaskCreated;

  const TaskScreen({super.key, this.onTaskCreated});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  late DateTime _currentMonth;
  late DateTime _selectedDate;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  String? _selectedCategory;
  TimeOfDay? _selectedTime;

  final List<String> _categories = [
    'Идеи',
    'Питание',
    'Работа',
    'Спорт',
    'Учеба'
  ];

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(2025, DateTime.now().month, 1);
    _selectedDate = DateTime(2025, DateTime.now().month, DateTime.now().day);
    _timeController.text = '10:00-11:30';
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

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 10, minute: 0),
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        final endTime = TimeOfDay(hour: (picked.hour + 1) % 24, minute: picked.minute);
        _timeController.text = '${_formatTime(picked)}-${_formatTime(endTime)}';
      });
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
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
      case 1: return 'пн';
      case 2: return 'вт';
      case 3: return 'ср';
      case 4: return 'чт';
      case 5: return 'пт';
      case 6: return 'сб';
      case 7: return 'вс';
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

  void _createTask() {
    if (_titleController.text.isEmpty) {
      _showErrorDialog('Введите название задачи');
      return;
    }

    if (_selectedCategory == null) {
      _showErrorDialog('Выберите категорию');
      return;
    }

    if (_timeController.text.isEmpty) {
      _showErrorDialog('Выберите время выполнения');
      return;
    }

    final taskData = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': _titleController.text,
      'description': _descriptionController.text,
      'time': _timeController.text,
      'category': _selectedCategory!,
      'date': _selectedDate,
      'isCompleted': false,
    };

    if (widget.onTaskCreated != null) {
      widget.onTaskCreated!(taskData);
    }

    _showSuccessDialog();
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ошибка'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Успешно'),
        content: const Text('Задача создана!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final calendarDays = _getCalendarDays();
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
          'Создать задачу',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Календарь
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      // Заголовок месяца с навигацией
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: _previousMonth,
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Text(
                              '${_getMonthName(_currentMonth.month)} ${_currentMonth.year}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              onPressed: _nextMonth,
                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
                      ),

                      // Заголовки дней недели
                      Table(
                        children: [
                          TableRow(
                            children: List.generate(7, (index) {
                              return Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  _getWeekdayName(index + 1),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),

                      // Дни месяца
                      Expanded(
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

                                    return GestureDetector(
                                      onTap: () => _selectDate(date),
                                      child: Container(
                                        margin: const EdgeInsets.all(2),
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: _isSelected(date)
                                              ? const Color(0xFFDF9BF6)
                                              : _isToday(date)
                                              ? const Color(0xFFF6DAFF)
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(
                                            color: _isSelected(date)
                                                ? const Color(0xFFDF9BF6)
                                                : Colors.transparent,
                                          ),
                                        ),
                                        child: Text(
                                          date.day.toString(),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: _isSelected(date)
                                                ? Colors.white
                                                : isCurrentMonth
                                                ? Colors.black
                                                : Colors.grey,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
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
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Поля ввода
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListView(
                    children: [
                      // Выбор категории
                      const Text(
                        'Категория',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          hintText: 'Выберите категорию',
                        ),
                        items: _categories.map((String category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedCategory = newValue;
                          });
                        },
                      ),

                      const SizedBox(height: 16),

                      // Выбор времени
                      const Text(
                        'Время выполнения',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _timeController,
                        readOnly: true,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          hintText: 'Выберите время',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.access_time),
                            onPressed: () => _selectTime(context),
                          ),
                        ),
                        onTap: () => _selectTime(context),
                      ),

                      const SizedBox(height: 16),

                      // Название задачи
                      const Text(
                        'Название задачи',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          hintText: 'Введите название задачи',
                        ),
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.sentences,
                        enableInteractiveSelection: true,
                      ),

                      const SizedBox(height: 16),

                      // Описание задачи
                      const Text(
                        'Описание задачи',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          hintText: 'Введите описание задачи',
                        ),
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        enableInteractiveSelection: true,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Кнопка создания
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.73),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Создать задачу',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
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
}