import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart' as launcher;

class Todo {
  String title;
  bool isDone;
  String shareLink;

  Todo({required this.title, this.isDone = false, this.shareLink = ''});
}

class TodoViewModel with ChangeNotifier {
  List<Todo> _todos = [];
  List<Todo> get todos => _todos;

  Future<void> loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todoList = prefs.getStringList('todos') ?? [];
    _todos = todoList.map((json) {
      final data = json.split('|');
      return Todo(title: data[0], isDone: data[1] == 'true', shareLink: data[2]);
    }).toList();
    notifyListeners();
  }

  Future<void> addTodo(String title) async {
    final prefs = await SharedPreferences.getInstance();
    final todo = Todo(title: title, shareLink: 'https://example.com/share/${DateTime.now().millisecondsSinceEpoch}');
    _todos.add(todo);
    await prefs.setStringList('todos', _todos.map((t) => '${t.title}|${t.isDone}|${t.shareLink}').toList());
    notifyListeners();
  }

  Future<void> toggleTodo(int index) async {
    _todos[index].isDone = !_todos[index].isDone;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('todos', _todos.map((t) => '${t.title}|${t.isDone}|${t.shareLink}').toList());
    notifyListeners();
  }

  Future<void> editTodo(int index, String newTitle) async {
    _todos[index].title = newTitle;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('todos', _todos.map((t) => '${t.title}|${t.isDone}|${t.shareLink}').toList());
    notifyListeners();
  }

  Future<void> deleteTodo(int index) async {
    _todos.removeAt(index);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('todos', _todos.map((t) => '${t.title}|${t.isDone}|${t.shareLink}').toList());
    notifyListeners();
  }

  Future<void> shareTodo(int index) async {
    final todo = _todos[index];
    final url = Uri.parse('whatsapp://send?text=${Uri.encodeComponent(todo.title)}');
    if (await launcher.canLaunchUrl(url)) {
      await launcher.launchUrl(url);
    } else {
      // Fallback to a web URL if WhatsApp isn't installed
      final fallbackUrl = Uri.parse('https://example.com/share/${todo.shareLink.split('/').last}');
      if (await launcher.canLaunchUrl(fallbackUrl)) {
        await launcher.launchUrl(fallbackUrl);
      }
    }
  }
}