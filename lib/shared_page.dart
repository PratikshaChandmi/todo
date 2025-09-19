import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'todo_view_model.dart';

class SharedPage extends StatelessWidget {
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
    final viewModel = Provider.of<TodoViewModel>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Shared Todo')),
      body: ListView.builder(
        itemCount: viewModel.todos.length,
        itemBuilder: (context, index) {
          final todo = viewModel.todos[index];
          return ListTile(
            title: Text(todo.title),
            trailing: IconButton(
              icon: Icon(Icons.edit), // Pencil icon for editing
              onPressed: () => _showEditDialog(context, index, todo.title),
            ),
            onTap: () => _showEditDialog(context, index, todo.title),
          );
        },
      ),
    );
  }
}