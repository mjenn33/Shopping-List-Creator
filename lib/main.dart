import 'package:flutter/material.dart';

void main() => runApp(const ShoppingListApp());

class ShoppingListApp extends StatelessWidget {
  const ShoppingListApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Shopping List',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const ShoppingListPage(),
      );
}

class ShoppingItem {
  ShoppingItem({required this.name, this.isChecked = false});

  final String name;
  bool isChecked;
}

class NamedShoppingList {
  NamedShoppingList({required this.label, List<ShoppingItem>? items})
      : items = items ?? [];

  final String label;
  final List<ShoppingItem> items;
}

class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({super.key});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  final List<NamedShoppingList> _lists = [
    NamedShoppingList(
      label: 'Groceries',
      items: [
        ShoppingItem(name: 'Milk'),
        ShoppingItem(name: 'Bread'),
        ShoppingItem(name: 'Apples'),
      ],
    ),
  ];
  int _selectedListIndex = 0;

  NamedShoppingList get _selectedList => _lists[_selectedListIndex];

  Future<void> _addItem() async {
    final name = await _askForName(
      title: 'Add item',
      hint: 'e.g. Coffee',
      confirmLabel: 'Add',
    );
    if (name == null || !mounted) return;
    setState(() => _selectedList.items.add(ShoppingItem(name: name)));
  }

  Future<void> _addList() async {
    final label = await _askForName(
      title: 'New list',
      hint: 'e.g. Weekend party',
      confirmLabel: 'Create',
    );
    if (label == null || !mounted) return;
    setState(() {
      _lists.add(NamedShoppingList(label: label));
      _selectedListIndex = _lists.length - 1;
    });
  }

  Future<String?> _askForName({
    required String title,
    required String hint,
    required String confirmLabel,
  }) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (_) => _submitName(controller, dialogContext),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => _submitName(controller, dialogContext),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  void _submitName(TextEditingController controller, BuildContext context) {
    final name = controller.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  void _showLists() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Your lists')),
            ...List.generate(_lists.length, (index) {
              final list = _lists[index];
              return ListTile(
                leading: Icon(
                  index == _selectedListIndex
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                title: Text(list.label),
                subtitle: Text('${list.items.length} item(s)'),
                onTap: () {
                  setState(() => _selectedListIndex = index);
                  Navigator.pop(sheetContext);
                },
                trailing: _lists.length == 1
                    ? null
                    : IconButton(
                        tooltip: 'Delete ${list.label}',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          setState(() {
                            _lists.removeAt(index);
                            if (index < _selectedListIndex) {
                              _selectedListIndex--;
                            } else if (_selectedListIndex >= _lists.length) {
                              _selectedListIndex = _lists.length - 1;
                            }
                          });
                          Navigator.pop(sheetContext);
                        },
                      ),
              );
            }),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Create new list'),
              onTap: () {
                Navigator.pop(sheetContext);
                _addList();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _selectedList.items;
    final remaining = items.where((item) => !item.isChecked).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedList.label),
        actions: [
          IconButton(
            tooltip: 'Switch lists',
            onPressed: _showLists,
            icon: const Icon(Icons.format_list_bulleted),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(child: Text('${_selectedList.label} is empty. Add an item to begin.'))
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                return Dismissible(
                  key: ObjectKey(item),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Theme.of(context).colorScheme.error,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: Icon(
                      Icons.delete,
                      color: Theme.of(context).colorScheme.onError,
                    ),
                  ),
                  onDismissed: (_) => setState(() => items.removeAt(index)),
                  child: CheckboxListTile(
                    value: item.isChecked,
                    title: Text(
                      item.name,
                      style: TextStyle(
                        decoration: item.isChecked
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    onChanged: (value) =>
                        setState(() => item.isChecked = value ?? false),
                    secondary: IconButton(
                      tooltip: 'Delete ${item.name}',
                      onPressed: () => setState(() => items.removeAt(index)),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: Text('Add item${remaining == 0 ? '' : ' ($remaining left)'}'),
      ),
    );
  }
}
