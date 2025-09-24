import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_list/bloc/todo_bloc.dart';
import 'package:todo_list/bloc/todo_event.dart';
import 'package:todo_list/bloc/todo_state.dart';
import 'package:todo_list/model/todo.dart';

class MainTodoScreen extends StatefulWidget {
  const MainTodoScreen({super.key});

  @override
  State<MainTodoScreen> createState() => _MainTodoScreenState();
}

class _MainTodoScreenState extends State<MainTodoScreen> {
  final _q = TextEditingController();
  bool _onlyUndone = false;

  late final TodoBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<TodoBloc>();   
    _bloc.add(TodoLoaded());           
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: BlocConsumer<TodoBloc, TodoState>(
        listener: (context, state) {
          if (state.status == TodoStatus.failure && (state.message?.isNotEmpty ?? false)) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message!)));
          }
        },
        builder: (context, state) {
          switch (state.status) {
            case TodoStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case TodoStatus.failure:
              return _buildError(context,state.message ?? 'Terjadi kesalahan');
            case TodoStatus.initial:
            case TodoStatus.success:
              if (state.items.isEmpty) return const Center(child: Text('Belum ada todo'));
              return _buildList(context,state.items);
          }
        },
      ),
      floatingActionButton: _buildButton(context),
    );
  }


  PreferredSizeWidget _buildAppBar(BuildContext context) { 
    return AppBar(
        title: const Text('Todo List'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
          IconButton(
            icon: Icon(_onlyUndone ? Icons.filter_alt : Icons.filter_alt_off),
            onPressed: () { setState(() => _onlyUndone = !_onlyUndone); _reload(); },
          ),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(56), child: _buildSearchBar(context)),
      );
  }

  Widget _buildSearchBar(BuildContext context) {
   return Padding(
        padding: const EdgeInsets.all(8),
        child: TextField(
          controller: _q,
          decoration: InputDecoration(
            hintText: 'Cari…',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _q.text.isEmpty ? null : IconButton(icon: const Icon(Icons.clear), onPressed: () { _q.clear(); _reload(); setState(() {}); }),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (_) => _reload(),
          onSubmitted: (_) => _reload(),
        ),
      );
  }

  Widget _buildError(BuildContext context,String msg) { 
    return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(msg),
          const SizedBox(height: 8),
          FilledButton.icon(onPressed: _reload, icon: const Icon(Icons.refresh), label: const Text('Coba lagi')),
        ]),
      );
  }

  Widget _buildList(BuildContext context,List<Todo> items) { 
    return ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) => _buildItemTile(context,items[i]),
      );
  }

  Widget _buildItemTile(BuildContext context, Todo t) {
    return Dismissible(
      key: ValueKey(t.id),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(t),
      onDismissed: (_) => _bloc.add(TodoDeleted(t.id!)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          t.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: t.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: (t.description?.isNotEmpty ?? false)
            ? Text(
                t.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _statusBadge(context, t.isDone),
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              tooltip: 'Edit',
              onPressed: () => Navigator.pushNamed(context, '/edit', arguments: t),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(BuildContext context) {
    return FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/edit'),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      );
  }

  void _reload() {
    _bloc.add(TodoLoaded(
      q: _q.text.trim().isEmpty ? null : _q.text.trim(),
      onlyUndone: _onlyUndone,
    ));
  }

  Future<bool> _confirmDelete(Todo t) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Todo?'),
        content: Text('Yakin ingin menghapus "${t.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    return res ?? false;
  }

  Widget _statusBadge(BuildContext context,bool isDone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDone ? Colors.green.withOpacity(0.15) : Colors.orange.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: isDone ? Colors.green : Colors.orange),
      ),
      child: Text(
        isDone ? 'Selesai' : 'Belum',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDone ? Colors.green[800] : Colors.orange[800],
        ),
      ),
    );
  }
}
