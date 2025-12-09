import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database_helper.dart';
import '../models/game.dart';
import 'game_form_screen.dart';

class GameListScreen extends StatefulWidget {
  const GameListScreen({super.key});

  @override
  State<GameListScreen> createState() => _GameListScreenState();
}

class _GameListScreenState extends State<GameListScreen> {
  final _db = DatabaseHelper.instance;
  final _searchController = TextEditingController();

  String? _platformFilter;
  String? _statusFilter;
  String _sortBy = 'title';
  bool _desc = false;

  Future<List<Game>> _loadGames() {
    return _db.getGames(
      query: _searchController.text,
      platform: _platformFilter,
      status: _statusFilter,
      sortBy: _sortBy,
      desc: _desc,
    );
  }

  void _openForm({Game? game}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameFormScreen(existing: game),
      ),
    );
    setState(() {}); // обновить список после возврата
  }

  Future<void> _deleteGame(int id) async {
    await _db.deleteGame(id);
    setState(() {});
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Collection'),
        actions: [
          IconButton(
            tooltip: 'Очистить поиск',
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              setState(() {});
            },
          ),
          PopupMenuButton<String>(
            tooltip: 'Сортировка',
            onSelected: (value) {
              if (value.startsWith('sort:')) {
                _sortBy = value.substring(5);
              } else if (value == 'dir') {
                _desc = !_desc;
              }
              setState(() {});
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                  value: 'sort:title', child: Text('Сортировать по названию')),
              const PopupMenuItem(
                  value: 'sort:rating', child: Text('Сортировать по рейтингу')),
              const PopupMenuItem(
                  value: 'sort:acquired_at',
                  child: Text('Сортировать по дате приобретения')),
              const PopupMenuItem(
                  value: 'dir', child: Text('Изменить направление сортировки')),
            ],
            icon: const Icon(Icons.sort),
          ),
        ],
      ),
      body: Column(
        children: [
          // Поиск
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Поиск по названию',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.check),
                  onPressed: () => setState(() {}),
                ),
              ),
              onSubmitted: (_) => setState(() {}),
            ),
          ),
          // Фильтры
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _platformFilter,
                    decoration: const InputDecoration(
                      labelText: 'Платформа',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Любая')),
                      DropdownMenuItem(value: 'PC', child: Text('PC')),
                      DropdownMenuItem(value: 'PS5', child: Text('PS5')),
                      DropdownMenuItem(value: 'Xbox', child: Text('Xbox')),
                      DropdownMenuItem(value: 'Switch', child: Text('Switch')),
                      DropdownMenuItem(value: 'Mobile', child: Text('Mobile')),
                    ],
                    onChanged: (val) => setState(() => _platformFilter = val),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _statusFilter,
                    decoration: const InputDecoration(
                      labelText: 'Статус',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Любой')),
                      DropdownMenuItem(value: 'Backlog', child: Text('Backlog')),
                      DropdownMenuItem(value: 'Playing', child: Text('Playing')),
                      DropdownMenuItem(
                          value: 'Completed', child: Text('Completed')),
                      DropdownMenuItem(value: 'Dropped', child: Text('Dropped')),
                    ],
                    onChanged: (val) => setState(() => _statusFilter = val),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<Game>>(
              future: _loadGames(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final games = snapshot.data ?? [];
                if (games.isEmpty) {
                  return const Center(child: Text('Список пуст. Добавьте игры.'));
                }
                return ListView.separated(
                  itemCount: games.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final g = games[index];
                    return ListTile(
                      leading: g.imageUrl != null && g.imageUrl!.isNotEmpty
                          ? Image.network(
                        g.imageUrl!,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      )
                          : CircleAvatar(
                        child: Text(
                          g.rating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      title: Text(g.title),
                      subtitle: Text(
                        g.description ??
                            '${g.platform} • ${g.status}' +
                                (g.acquiredAt != null
                                    ? ' • ${dateFormat.format(g.acquiredAt!)}'
                                    : ''),
                      ),
                      onTap: () => _openForm(game: g),
                      trailing: IconButton(
                        tooltip: 'Удалить',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(context, g),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Добавить игру'),
        onPressed: () => _openForm(),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Game g) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удаление игры'),
        content: Text('Удалить "${g.title}"?'),
        actions: [
          TextButton(
            child: const Text('Отмена'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text('Удалить'),
            onPressed: () async {
              Navigator.pop(context);
              await _deleteGame(g.id!);
            },
          ),
        ],
      ),
    );
  }
}