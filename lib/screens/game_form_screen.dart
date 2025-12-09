import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database_helper.dart';
import '../models/game.dart';

class GameFormScreen extends StatefulWidget {
  final Game? existing;

  const GameFormScreen({super.key, this.existing});

  @override
  State<GameFormScreen> createState() => _GameFormScreenState();
}

class _GameFormScreenState extends State<GameFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _ratingCtrl = TextEditingController();
  DateTime? _acquiredAt;
  String _platform = 'PC';
  String _status = 'Backlog';

  final _db = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    final g = widget.existing;
    if (g != null) {
      _titleCtrl.text = g.title;
      _ratingCtrl.text = g.rating.toStringAsFixed(1);
      _platform = g.platform;
      _status = g.status;
      _acquiredAt = g.acquiredAt;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _ratingCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final rating = double.parse(_ratingCtrl.text);

    final game = Game(
      id: widget.existing?.id,
      title: _titleCtrl.text.trim(),
      platform: _platform,
      status: _status,
      rating: rating,
      acquiredAt: _acquiredAt,
    );

    if (widget.existing == null) {
      await _db.insertGame(game);
    } else {
      await _db.updateGame(game);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Добавить игру' : 'Редактировать игру'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Название
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Название',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Введите название';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              // Платформа
              DropdownButtonFormField<String>(
                value: _platform,
                decoration: const InputDecoration(
                  labelText: 'Платформа',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'PC', child: Text('PC')),
                  DropdownMenuItem(value: 'PS5', child: Text('PS5')),
                  DropdownMenuItem(value: 'Xbox', child: Text('Xbox')),
                  DropdownMenuItem(value: 'Switch', child: Text('Switch')),
                  DropdownMenuItem(value: 'Mobile', child: Text('Mobile')),
                ],
                onChanged: (val) => setState(() => _platform = val!),
              ),
              const SizedBox(height: 12),
              // Статус
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Статус',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Backlog', child: Text('Backlog')),
                  DropdownMenuItem(value: 'Playing', child: Text('Playing')),
                  DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                  DropdownMenuItem(value: 'Dropped', child: Text('Dropped')),
                ],
                onChanged: (val) => setState(() => _status = val!),
              ),
              const SizedBox(height: 12),
              // Рейтинг
              TextFormField(
                controller: _ratingCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Рейтинг (0.0 - 10.0)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Введите рейтинг';
                  final value = double.tryParse(v);
                  if (value == null) return 'Некорректное число';
                  if (value < 0 || value > 10) return 'Диапазон 0.0–10.0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              // Дата приобретения
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Дата приобретения'),
                subtitle: Text(_acquiredAt != null ? df.format(_acquiredAt!) : 'Не указано'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Выбрать дату',
                      icon: const Icon(Icons.date_range),
                      onPressed: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _acquiredAt ?? now,
                          firstDate: DateTime(1990),
                          lastDate: DateTime(now.year + 2),
                        );
                        if (picked != null) {
                          setState(() => _acquiredAt = picked);
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Очистить',
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _acquiredAt = null),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Сохранить
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Сохранить'),
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}