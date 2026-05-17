import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const QuickPhrasesApp());

class QuickPhrasesApp extends StatelessWidget {
  const QuickPhrasesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '快捷短语',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const QuickPhrasesPage(),
    );
  }
}

class Phrase {
  final String id;
  final String text;
  final String category;

  const Phrase({
    required this.id,
    required this.text,
    required this.category,
  });

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'category': category};

  factory Phrase.fromJson(Map<String, dynamic> json) => Phrase(
        id: json['id'] as String,
        text: json['text'] as String,
        category: json['category'] as String,
      );
}

class QuickPhrasesPage extends StatefulWidget {
  const QuickPhrasesPage({super.key});

  @override
  State<QuickPhrasesPage> createState() => _QuickPhrasesPageState();
}

class _QuickPhrasesPageState extends State<QuickPhrasesPage> {
  static const List<String> categories = ['个人信息', '快递', '工作', '社交'];

  int _currentIndex = 0;
  List<Phrase> _phrases = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadPhrases();
  }

  Future<void> _loadPhrases() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('phrases') ?? [];
    setState(() {
      _phrases = data
          .map((s) => Phrase.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
      _loaded = true;
    });
  }

  Future<void> _savePhrases() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'phrases',
      _phrases.map((p) => jsonEncode(p.toJson())).toList(),
    );
  }

  List<Phrase> get _filtered =>
      _phrases.where((p) => p.category == categories[_currentIndex]).toList();

  void _addPhrase() {
    final textCtrl = TextEditingController();
    String category = categories[_currentIndex];

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('添加短语'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: textCtrl,
                decoration: const InputDecoration(
                  labelText: '短语内容',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialog(() => category = v);
                },
                decoration: const InputDecoration(
                  labelText: '分类',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (textCtrl.text.trim().isNotEmpty) {
                  setState(() {
                    _phrases.add(Phrase(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      text: textCtrl.text.trim(),
                      category: category,
                    ));
                  });
                  _savePhrases();
                  Navigator.pop(ctx);
                }
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _editPhrase(Phrase phrase) {
    final textCtrl = TextEditingController(text: phrase.text);
    String category = phrase.category;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('编辑短语'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: textCtrl,
                decoration: const InputDecoration(
                  labelText: '短语内容',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialog(() => category = v);
                },
                decoration: const InputDecoration(
                  labelText: '分类',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (textCtrl.text.trim().isNotEmpty) {
                  setState(() {
                    final idx = _phrases.indexWhere((p) => p.id == phrase.id);
                    if (idx != -1) {
                      _phrases[idx] = Phrase(
                        id: phrase.id,
                        text: textCtrl.text.trim(),
                        category: category,
                      );
                    }
                  });
                  _savePhrases();
                  Navigator.pop(ctx);
                }
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _deletePhrase(Phrase phrase) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除短语'),
        content: Text('确定要删除「${phrase.text}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              setState(() => _phrases.removeWhere((p) => p.id == phrase.id));
              _savePhrases();
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: Text('快捷短语 - ${categories[_currentIndex]}'),
        centerTitle: true,
      ),
      body: filtered.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.text_snippet_outlined,
                      size: 64, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(height: 16),
                  Text('暂无短语',
                      style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 8),
                  Text('点击右下角 + 添加',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(
                              color: Theme.of(context).colorScheme.outline)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: filtered.length,
              itemBuilder: (ctx, i) {
                final phrase = filtered[i];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  child: ListTile(
                    title: Text(phrase.text,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'edit') _editPhrase(phrase);
                        if (action == 'delete') _deletePhrase(phrase);
                      },
                      itemBuilder: (ctx) => const [
                        PopupMenuItem(
                            value: 'edit', child: Text('编辑')),
                        PopupMenuItem(
                            value: 'delete', child: Text('删除')),
                      ],
                    ),
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: phrase.text));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('已复制: ${phrase.text}'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPhrase,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.person), label: '个人信息'),
          NavigationDestination(
              icon: Icon(Icons.local_shipping), label: '快递'),
          NavigationDestination(icon: Icon(Icons.work), label: '工作'),
          NavigationDestination(icon: Icon(Icons.people), label: '社交'),
        ],
      ),
    );
  }
}
