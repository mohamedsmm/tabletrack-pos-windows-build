import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/menu_editor_controller.dart';
import 'menu_editor_view.dart';

class MenuEditorScreen extends ConsumerStatefulWidget {
  const MenuEditorScreen({super.key});

  @override
  ConsumerState<MenuEditorScreen> createState() => _MenuEditorScreenState();
}

class _MenuEditorScreenState extends ConsumerState<MenuEditorScreen> {
  MenuEditorController get _controller => ref.read(menuEditorProvider.notifier);

  @override
  void initState() {
    super.initState();
    Future.microtask(_controller.load);
  }

  void _report(bool done) {
    final state = ref.read(menuEditorProvider);
    final message = done ? state.notice : state.error;
    if (message == null) return;
    ref.read(noticeProvider.notifier).show(message, isError: !done, isSuccess: done);
  }

  Future<void> _addCategory() async {
    final name = await askText(context, title: 'قسم جديد', label: 'اسم القسم');
    if (name == null || name.isEmpty) return;
    _report(await _controller.addCategory(name));
  }

  Future<void> _renameCategory(int id) async {
    final category = ref.read(menuEditorProvider).categories.firstWhere((c) => c.id == id);
    final name = await askText(
      context,
      title: 'تعديل القسم',
      label: 'اسم القسم',
      initial: category.name,
    );
    if (name == null || name.isEmpty) return;
    _report(await _controller.renameCategory(id, name));
  }

  Future<void> _deleteCategory(int id) async {
    final confirmed = await askConfirm(
      context,
      title: 'حذف القسم',
      message: 'لا يمكن حذف قسم ما زالت فيه أصناف.',
    );
    if (!confirmed) return;
    _report(await _controller.deleteCategory(id));
  }

  Future<void> _deleteItem() async {
    final id = ref.read(menuEditorProvider).draft?.id;
    if (id == null) return;
    final confirmed = await askConfirm(
      context,
      title: 'حذف الصنف',
      message: 'سيُحذف الصنف من المنيو على كل الأجهزة.',
    );
    if (!confirmed) return;
    _report(await _controller.deleteItem(id));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(menuEditorProvider);
    if (state.loading && state.items.isEmpty) {
      return const Panel(child: Center(child: CircularProgressIndicator()));
    }
    return Panel(
      padding: const EdgeInsets.all(12),
      child: MenuEditorView(
        categories: state.categories,
        items: state.items,
        selectedCategoryId: state.selectedCategoryId,
        selectedItem: state.selectedItem,
        draft: state.draft,
        search: state.search,
        saving: state.saving,
        error: state.error,
        onSelectCategory: _controller.selectCategory,
        onSelectItem: _controller.selectItem,
        onAddItem: _controller.newItem,
        onAddCategory: _addCategory,
        onSearch: _controller.setSearch,
        onSave: () async => _report(await _controller.saveDraft()),
        onDelete: _deleteItem,
        onEditCategory: _renameCategory,
        onDeleteCategory: _deleteCategory,
        onReorderCategories: _controller.reorderCategories,
        onReorderItems: _controller.reorderItems,
        onDraftChanged: _controller.updateDraft,
      ),
    );
  }
}

// SUMMARY
// Menu editor page for managers: loads the catalogue, lets them add, rename,
// reorder and delete categories and items, and saves item edits to the server.
