// app_settings.dart
import 'package:flutter/material.dart';

class AppSettings with ChangeNotifier {
  Color _primaryColor = const Color(0xFFDF9BF6);
  String _language = 'Русский';
  String _userEmail = '';
  String _userName = '';

  // Геттеры
  Color get primaryColor => _primaryColor;
  String get language => _language;
  String get userEmail => _userEmail;
  String get userName => _userName;

  // Цветовые темы
  final Map<String, Color> _themes = {
    'Фиолетовый': const Color(0xFFDF9BF6),
    'Синий': const Color(0xFF64B5F6),
    'Зеленый': const Color(0xFF81C784),
    'Оранжевый': const Color(0xFFFFB74D),
  };

  // Переводы
  final Map<String, Map<String, String>> _translations = {
    'Русский': {
      'settings': 'Настройки',
      'notifications': 'Уведомления',
      'enable_notifications': 'Включить уведомления',
      'appearance': 'Внешний вид',
      'theme': 'Тема',
      'dark_mode': 'Темный режим',
      'language': 'Язык',
      'app_language': 'Язык приложения',
      'data': 'Данные',
      'statistics': 'Статистика',
      'clear_data': 'Очистить все данные',
      'account': 'Аккаунт',
      'logout': 'Выйти из приложения',
      'about': 'О приложении',
      'version': 'Версия',
      'help': 'Помощь',
      'privacy': 'Политика конфиденциальности',
      'clear_data_title': 'Очистить все данные',
      'clear_data_message': 'Вы уверены, что хотите удалить все задачи? Это действие нельзя отменить.',
      'cancel': 'Отмена',
      'clear': 'Очистить',
      'logout_title': 'Выход из приложения',
      'logout_message': 'Вы уверены, что хотите выйти из приложения?',
      'total_tasks': 'Всего задач',
      'completed': 'Выполнено',
      'progress': 'Прогресс',
      'by_categories': 'По категориям',
      'close': 'Закрыть',
    },
    'English': {
      'settings': 'Settings',
      'notifications': 'Notifications',
      'enable_notifications': 'Enable notifications',
      'appearance': 'Appearance',
      'theme': 'Theme',
      'dark_mode': 'Dark mode',
      'language': 'Language',
      'app_language': 'App language',
      'data': 'Data',
      'statistics': 'Statistics',
      'clear_data': 'Clear all data',
      'account': 'Account',
      'logout': 'Logout',
      'about': 'About',
      'version': 'Version',
      'help': 'Help',
      'privacy': 'Privacy Policy',
      'clear_data_title': 'Clear all data',
      'clear_data_message': 'Are you sure you want to delete all tasks? This action cannot be undone.',
      'cancel': 'Cancel',
      'clear': 'Clear',
      'logout_title': 'Logout',
      'logout_message': 'Are you sure you want to logout?',
      'total_tasks': 'Total tasks',
      'completed': 'Completed',
      'progress': 'Progress',
      'by_categories': 'By categories',
      'close': 'Close',
    },
    'Deutsch': {
      'settings': 'Einstellungen',
      'notifications': 'Benachrichtigungen',
      'enable_notifications': 'Benachrichtigungen aktivieren',
      'appearance': 'Erscheinungsbild',
      'theme': 'Thema',
      'dark_mode': 'Dunkler Modus',
      'language': 'Sprache',
      'app_language': 'App-Sprache',
      'data': 'Daten',
      'statistics': 'Statistiken',
      'clear_data': 'Alle Daten löschen',
      'account': 'Konto',
      'logout': 'Abmelden',
      'about': 'Über',
      'version': 'Version',
      'help': 'Hilfe',
      'privacy': 'Datenschutzrichtlinie',
      'clear_data_title': 'Alle Daten löschen',
      'clear_data_message': 'Sind Sie sicher, dass Sie alle Aufgaben löschen möchten? Diese Aktion kann nicht rückgängig gemacht werden.',
      'cancel': 'Abbrechen',
      'clear': 'Löschen',
      'logout_title': 'Abmelden',
      'logout_message': 'Sind Sie sicher, dass Sie sich abmelden möchten?',
      'total_tasks': 'Alle Aufgaben',
      'completed': 'Abgeschlossen',
      'progress': 'Fortschritt',
      'by_categories': 'Nach Kategorien',
      'close': 'Schließen',
    },
  };

  // Методы для изменения настроек
  void setPrimaryColor(Color color) {
    _primaryColor = color;
    notifyListeners();
  }

  void setTheme(String themeName) {
    if (_themes.containsKey(themeName)) {
      _primaryColor = _themes[themeName]!;
      notifyListeners();
    }
  }

  void setLanguage(String language) {
    if (_translations.containsKey(language)) {
      _language = language;
      notifyListeners();
    }
  }

  void setUserInfo(String email, String name) {
    _userEmail = email;
    _userName = name;
    notifyListeners();
  }

  // Получение перевода
  String translate(String key) {
    return _translations[_language]?[key] ?? key;
  }

  // Получение списка доступных тем
  List<String> get availableThemes => _themes.keys.toList();

  // Получение списка доступных языков
  List<String> get availableLanguages => _translations.keys.toList();
}