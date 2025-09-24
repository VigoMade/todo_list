import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_list/bloc/todo_bloc.dart';
import 'package:todo_list/bloc/todo_event.dart';
import 'package:todo_list/model/todo.dart';

class AddEditScreen extends StatefulWidget {
  const AddEditScreen({super.key});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  bool _isDone = false;

  Todo? _editing;
  late final TodoBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<TodoBloc>(); 
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final arg = ModalRoute.of(context)?.settings.arguments;
    if (_editing == null && arg is Todo) {
      _editing = arg;
      _title.text = arg.title;
      _desc.text = arg.description ?? '';
      _isDone = arg.isDone;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editing != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Todo' : 'Tambah Todo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildFormFields(context),
              const SizedBox(height: 16),
              _buildActions(context,isEditing),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormFields(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: _title,
          decoration: const InputDecoration(
            labelText: 'Judul',
            border: OutlineInputBorder(),
          ),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _desc,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Deskripsi (opsional)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        CheckboxListTile(
          value: _isDone,
          onChanged: (v) => setState(() => _isDone = v ?? false),
          title: const Text('Selesai'),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context,bool isEditing) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.arrow_back),
            label: const Text('Batal'),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            icon: const Icon(Icons.save),
            label: Text(isEditing ? 'Update' : 'Simpan'),
            onPressed: () => _onSubmit(isEditing),
          ),
        ),
      ],
    );
  }


  void _onSubmit(bool isEditing) {
    if (!_formKey.currentState!.validate()) return;

    final title = _title.text.trim();
    final desc = _desc.text.trim();
    final normalizedDesc = desc.isEmpty ? null : desc;

    if (isEditing) {
      _bloc.add(
        TodoEdited(
          _editing!.copyWith(
            title: title,
            description: normalizedDesc,
            isDone: _isDone,
          ),
        ),
      );
    } else {
      _bloc.add(
        TodoAdded(
          Todo(
            title: title,
            description: normalizedDesc,
            isDone: _isDone,
          ),
        ),
      );
    }
    Navigator.pop(context);
  }
}
