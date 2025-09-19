import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'todo_view_model.dart';
import 'shared_page.dart';

class HomePage extends StatelessWidget {
  final TextEditingController _controller = TextEditingController();

  void _showAddTodoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Todo'),
        content: TextField(
          controller: _controller,
          decoration: InputDecoration(hintText: 'Enter task'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (_controller.text.isNotEmpty) {
                Provider.of<TodoViewModel>(context, listen: false).addTodo(_controller.text);
                _controller.clear();
                Navigator.pop(context);
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, int index, String currentTitle) {
    final controller = TextEditingController(text: currentTitle);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Todo'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: 'Edit task'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Provider.of<TodoViewModel>(context, listen: false).editTodo(index, controller.text);
                Navigator.pop(context);
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<TodoViewModel>(context)..loadTodos();

    return Scaffold(
      appBar: AppBar(title: Text('MyTodo')),
      body: ListView.builder(
        itemCount: viewModel.todos.length,
        itemBuilder: (context, index) {
          final todo = viewModel.todos[index];
          return ListTile(
            title: Text(todo.title),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.share),
                  onPressed: () {
                    viewModel.shareTodo(index);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SharedPage()),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(todo.isDone ? Icons.check_box : Icons.check_box_outline_blank),
                  onPressed: () => viewModel.toggleTodo(index),
                ),
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () => viewModel.deleteTodo(index),
                ),
              ],
            ),
            onTap: () => _showEditDialog(context, index, todo.title),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTodoDialog(context),
        child: Icon(Icons.add),
      ),
    );
  }
}