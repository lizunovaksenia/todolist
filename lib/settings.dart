import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsScreen extends StatefulWidget {
  final Map<String, List<Map<String, dynamic>>> tasksByDate;
  final Function(Map<String, List<Map<String, dynamic>>>)? onTasksUpdated;

  const SettingsScreen({
    super.key,
    required this.tasksByDate,
    this.onTasksUpdated,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkModeEnabled = false;
  String _selectedLanguage = 'Русский';
  String _userName = 'Пользователь';
  String _userEmail = 'user@example.com';

  final List<String> _languages = ['Русский', 'English', 'Deutsch'];
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      setState(() {
        _userEmail = user.email ?? 'user@example.com';
        // Получаем имя из user_metadata
        _userName = user.userMetadata?['name']?.toString() ?? 'Пользователь';
      });
    }
  }

  void _clearAllData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Очистить все данные'),
        content: const Text('Вы уверены, что хотите удалить все задачи? Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              widget.onTasksUpdated?.call({});
              Navigator.pop(context);
              _showSnackBar('Все данные очищены');
            },
            child: const Text(
              'Очистить',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFDF9BF6),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showStatistics() {
    int totalTasks = 0;
    int completedTasks = 0;
    Map<String, int> categoryStats = {};

    widget.tasksByDate.forEach((date, tasks) {
      totalTasks += tasks.length;
      completedTasks += tasks.where((task) => task['isCompleted'] == true).length;

      for (var task in tasks) {
        final category = task['category'] ?? 'Без категории';
        categoryStats[category] = (categoryStats[category] ?? 0) + 1;
      }
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Статистика'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              _buildStatItem('Всего задач', totalTasks.toString()),
              _buildStatItem('Выполнено', '$completedTasks/$totalTasks'),
              _buildStatItem(
                  'Прогресс',
                  totalTasks > 0 ? '${((completedTasks / totalTasks) * 100).toStringAsFixed(1)}%' : '0%'
              ),
              const SizedBox(height: 16),
              const Text(
                'По категориям:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...categoryStats.entries.map((entry) =>
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entry.key),
                        Text(entry.value.toString()),
                      ],
                    ),
                  )
              ).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  void _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выход из приложения'),
        content: const Text('Вы уверены, что хотите выйти из приложения?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // Выход из Supabase
              await _supabase.auth.signOut();
              // Переход на страницу входа
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/auth',
                    (route) => false,
              );
            },
            child: const Text(
              'Выйти',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'Настройки',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Профиль пользователя
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDF9BF6),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _userEmail,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView(
                  children: [
                    const SizedBox(height: 16),

                    // Данные
                    _buildSettingSection(
                      icon: Icons.storage,
                      title: 'Данные',
                      children: [
                        _buildSettingButton(
                          icon: Icons.assessment,
                          title: 'Статистика',
                          onTap: _showStatistics,
                        ),
                        _buildSettingButton(
                          icon: Icons.delete,
                          title: 'Очистить все данные',
                          titleColor: Colors.red,
                          onTap: _clearAllData,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Аккаунт
                    _buildSettingSection(
                      icon: Icons.account_circle,
                      title: 'Аккаунт',
                      children: [
                        _buildSettingButton(
                          icon: Icons.exit_to_app,
                          title: 'Выйти из приложения',
                          titleColor: Colors.red,
                          onTap: _logout,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // О приложении
                    _buildSettingSection(
                      icon: Icons.info,
                      title: 'О приложении',
                      children: [
                        ListTile(
                          leading: const Icon(Icons.apps, size: 20),
                          title: const Text('Версия'),
                          trailing: Text(
                            '1.0.0',
                            style: TextStyle(
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        _buildSettingButton(
                          icon: Icons.help,
                          title: 'Помощь',
                          onTap: () {
                            _showComingSoonDialog('Помощь');
                          },
                        ),
                        _buildSettingButton(
                          icon: Icons.privacy_tip,
                          title: 'Политика конфиденциальности',
                          onTap: () {
                            _showComingSoonDialog('Политика конфиденциальности');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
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
                    onPressed: () {
                      Navigator.pushNamed(context, '/category');
                    },
                    icon: const Icon(Icons.menu, color: Colors.white),
                  ),
                  IconButton(
                    onPressed: () {},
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

  void _showComingSoonDialog(String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Скоро'),
        content: Text('Функция "$feature" будет доступна в ближайшее время'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFFDF9BF6), size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildSettingButton({
    required IconData icon,
    required String title,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, size: 20, color: const Color(0xFFDF9BF6)),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }
}