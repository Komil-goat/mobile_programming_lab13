import 'package:flutter/material.dart';

class _ShoppingItem {
  const _ShoppingItem(this.name, this.subtitle);

  final String name;
  final String subtitle;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  GlobalKey<AnimatedGridState> _gridKey = GlobalKey<AnimatedGridState>();
  final _textController = TextEditingController();
  final _items = <_ShoppingItem>[
    const _ShoppingItem('Milk', '2 litres'),
    const _ShoppingItem('Bread', 'whole wheat'),
    const _ShoppingItem('Rice', '1 kg'),
    const _ShoppingItem('Apples', '6 pieces'),
  ];
  bool _clearing = false;
  bool _gridMode = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _textController.text.trim();
    if (text.isEmpty || _clearing) return;
    _items.insert(0, _ShoppingItem(text, 'just added'));
    if (_gridMode) {
      _gridKey.currentState?.insertItem(
        0,
        duration: const Duration(milliseconds: 300),
      );
    } else {
      _listKey.currentState?.insertItem(
        0,
        duration: const Duration(milliseconds: 300),
      );
    }
    _textController.clear();
    setState(() {});
  }

  void _removeAt(int index) {
    if (index < 0 || index >= _items.length) return;
    final removed = _items.removeAt(index);
    if (_gridMode) {
      _gridKey.currentState?.removeItem(
        index,
        (context, animation) => _buildRemovedItem(removed, animation),
        duration: const Duration(milliseconds: 300),
      );
    } else {
      _listKey.currentState?.removeItem(
        index,
        (context, animation) => _buildRemovedItem(removed, animation),
        duration: const Duration(milliseconds: 300),
      );
    }
    setState(() {});
  }

  Future<void> _clearAll() async {
    if (_clearing || _items.isEmpty) return;
    setState(() => _clearing = true);
    while (mounted && _items.isNotEmpty) {
      _removeAt(0);
      await Future.delayed(const Duration(milliseconds: 80));
    }
    if (mounted) {
      setState(() => _clearing = false);
    }
  }

  void _toggleGrid() {
    setState(() {
      _gridMode = !_gridMode;
      _listKey = GlobalKey<AnimatedListState>();
      _gridKey = GlobalKey<AnimatedGridState>();
    });
  }

  Widget _buildRow(_ShoppingItem item, {required bool removing}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.radio_button_unchecked),
        title: Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          removing ? 'removing...' : item.subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: removing
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Remove',
                onPressed: () => _removeAt(_items.indexOf(item)),
              ),
      ),
    );
  }

  Widget _buildInsertedItem(_ShoppingItem item, Animation<double> animation) {
    return SlideTransition(
      position: animation.drive(
        Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero),
      ),
      child: _buildRow(item, removing: false),
    );
  }

  Widget _buildRemovedItem(_ShoppingItem item, Animation<double> animation) {
    final faded = FadeTransition(
      opacity: animation,
      child: _buildRow(item, removing: true),
    );
    if (_gridMode) {
      return ScaleTransition(scale: animation, child: faded);
    }
    return SizeTransition(sizeFactor: animation, child: faded);
  }

  @override
  Widget build(BuildContext context) {
    final footerText = _items.isEmpty
        ? 'Your shopping list is empty'
        : '${_items.length} ${_items.length == 1 ? 'item' : 'items'}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            onPressed: _clearing ? null : _toggleGrid,
            icon: Icon(_gridMode ? Icons.view_list : Icons.grid_view),
            tooltip: _gridMode ? 'List view' : 'Grid view',
          ),
          TextButton(
            onPressed: _items.isEmpty || _clearing ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: 'Add an item...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _addItem(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _addItem,
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _gridMode
                  ? AnimatedGrid(
                      key: _gridKey,
                      initialItemCount: _items.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 2.0,
                          ),
                      itemBuilder: (context, index, animation) =>
                          _buildInsertedItem(_items[index], animation),
                    )
                  : AnimatedList(
                      key: _listKey,
                      initialItemCount: _items.length,
                      itemBuilder: (context, index, animation) =>
                          _buildInsertedItem(_items[index], animation),
                    ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                footerText,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
