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

  bool _allowed(String permission) {
    if (ref.read(sessionProvider).can(permission)) return true;
    ref.read(noticeProvider.notifier).show('لا تملك صلاحية تنفيذ هذا الإجراء.', isError: true);
    return false;
  }

  Future<void> _addCategory() async {
    if (!_allowed('Create Item Category')) return;
    final name = await askText(context, title: 'قسم جديد', label: 'اسم القسم');
    if (name == null || name.isEmpty) return;
    _report(await _controller.addCategory(name));
  }

  Future<void> _renameCategory(int id) async {
    if (!_allowed('Update Item Category')) return;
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
    if (!_allowed('Delete Item Category')) return;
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
    if (id == null || !_allowed('Delete Menu Item')) return;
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
        onAddItem: () {
          if (_allowed('Create Menu Item')) _controller.newItem();
        },
        onAddCategory: _addCategory,
        onSearch: _controller.setSearch,
        onSave: () async {
          final isNew = ref.read(menuEditorProvider).draft?.id == null;
          if (!_allowed(isNew ? 'Create Menu Item' : 'Update Menu Item')) return;
          _report(await _controller.saveDraft());
        },
        onDelete: _deleteItem,
        onEditCategory: _renameCategory,
        onDeleteCategory: _deleteCategory,
        onReorderCategories: (from, to) {
          if (_allowed('Update Item Category')) _controller.reorderCategories(from, to);
        },
        onReorderItems: (from, to) {
          if (_allowed('Update Menu Item')) _controller.reorderItems(from, to);
        },
        onDraftChanged: _controller.updateDraft,
        canPriceAllBranches: ref.watch(sessionProvider).isRestaurantAdmin,
      ),
    );
  }
}

// SUMMARY
// Menu editor page for managers: loads the catalogue, lets them add, rename,
// reorder and delete categories and items, and saves item edits to the server.
