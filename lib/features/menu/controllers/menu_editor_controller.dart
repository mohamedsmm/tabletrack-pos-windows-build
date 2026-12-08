import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/data/menu_admin_repository.dart';
import '../../catalog/domain/models.dart';

/// What the editor panel is holding: either a new item or the one being
/// edited. The values are the panel's own text, not the server's, so the
/// cashier can type a price before anything is saved.
class MenuItemDraft {
  const MenuItemDraft({
    this.id,
    this.name = '',
    this.priceText = '',
    this.description = '',
    this.categoryId,
    this.isAvailable = true,
    this.inStock = true,
    this.taxInclusive = false,
    this.imagePath,
    this.photoUrl,
    this.variations = const [],
    this.modifierGroups = const [],
  });

  final int? id;
  final String name;
  final String priceText;
  final String description;
  final int? categoryId;
  final bool isAvailable;
  final bool inStock;
  final bool taxInclusive;

  /// A file the cashier picked on this device, uploaded with the save.
  final String? imagePath;
  final String? photoUrl;
  final List<Variation> variations;
  final List<ModifierGroup> modifierGroups;

  bool get isNew => id == null;

  /// The price in the server's unit (major, e.g. 180 for 180.00), or null when
  /// the field is empty or not a number.
  num? get price => num.tryParse(priceText.trim().replaceAll(',', '.'));

  bool get canSave =>
      name.trim().isNotEmpty && price != null && categoryId != null;

  factory MenuItemDraft.fromItem(MenuItem item) => MenuItemDraft(
    id: item.id,
    name: item.name,
    priceText: item.priceFor(0).format(),
    description: item.description ?? '',
    categoryId: item.categoryId,
    isAvailable: item.isAvailable,
    inStock: true,
    imagePath: null,
    photoUrl: item.photoUrl,
    variations: item.variations,
    modifierGroups: item.modifierGroups,
  );

  MenuItemDraft copyWith({
    String? name,
    String? priceText,
    String? description,
    int? categoryId,
    bool? isAvailable,
    bool? inStock,
    bool? taxInclusive,
    String? imagePath,
    List<Variation>? variations,
    List<ModifierGroup>? modifierGroups,
  }) => MenuItemDraft(
    id: id,
    name: name ?? this.name,
    priceText: priceText ?? this.priceText,
    description: description ?? this.description,
    categoryId: categoryId ?? this.categoryId,
    isAvailable: isAvailable ?? this.isAvailable,
    inStock: inStock ?? this.inStock,
    taxInclusive: taxInclusive ?? this.taxInclusive,
    imagePath: imagePath ?? this.imagePath,
    photoUrl: photoUrl,
    variations: variations ?? this.variations,
    modifierGroups: modifierGroups ?? this.modifierGroups,
  );
}

class MenuEditorState {
  const MenuEditorState({
    this.categories = const [],
    this.items = const [],
    this.selectedCategoryId,
    this.draft,
    this.search = '',
    this.loading = true,
    this.saving = false,
    this.error,
    this.notice,
  });

  final List<ItemCategory> categories;
  final List<MenuItem> items;
  final int? selectedCategoryId;
  final MenuItemDraft? draft;
  final String search;
  final bool loading;
  final bool saving;
  final String? error;
  final String? notice;

  List<MenuItem> get visible {
    final term = search.trim();
    return [
      for (final item in items)
        if ((selectedCategoryId == null ||
                item.categoryId == selectedCategoryId) &&
            (term.isEmpty || item.name.contains(term)))
          item,
    ];
  }

  /// The item the panel shows; the draft wins while it exists so an edit is
  /// never overwritten by a refresh.
  MenuItem? get selectedItem {
    final id = draft?.id;
    if (id == null) return null;
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  MenuEditorState copyWith({
    List<ItemCategory>? categories,
    List<MenuItem>? items,
    Object? selectedCategoryId = _keep,
    Object? draft = _keep,
    String? search,
    bool? loading,
    bool? saving,
    Object? error = _keep,
    Object? notice = _keep,
  }) => MenuEditorState(
    categories: categories ?? this.categories,
    items: items ?? this.items,
    selectedCategoryId: selectedCategoryId == _keep
        ? this.selectedCategoryId
        : selectedCategoryId as int?,
    draft: draft == _keep ? this.draft : draft as MenuItemDraft?,
    search: search ?? this.search,
    loading: loading ?? this.loading,
    saving: saving ?? this.saving,
    error: error == _keep ? this.error : error as String?,
    notice: notice == _keep ? this.notice : notice as String?,
  );

  static const Object _keep = Object();
}

/// The menu editor's state: it reads the catalogue the device already holds and
/// sends every change to the server on the documented routes, then refreshes
/// the cache so the sale screen sells the new menu immediately.
class MenuEditorController extends Notifier<MenuEditorState> {
  MenuAdminRepository get _admin =>
      MenuAdminRepository(ref.read(servicesProvider).api);

  CatalogRepository get _catalog {
    final services = ref.read(servicesProvider);
    return CatalogRepository(services.api, services.db);
  }

  @override
  MenuEditorState build() => const MenuEditorState();

  Future<void> load() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final catalog = _catalog;
      final categories = await catalog.categories();
      final items = await catalog.items();
      state = state.copyWith(
        categories: categories,
        items: items,
        loading: false,
      );
    } on ApiException catch (error) {
      state = state.copyWith(loading: false, error: error.displayMessage);
    }
  }

  void selectCategory(int? id) => state = state.copyWith(
    selectedCategoryId: id,
    draft: null,
    error: null,
    notice: null,
  );

  void setSearch(String search) => state = state.copyWith(search: search);

  void selectItem(MenuItem item) => state = state.copyWith(
    draft: MenuItemDraft.fromItem(item),
    selectedCategoryId: item.categoryId ?? state.selectedCategoryId,
    error: null,
    notice: null,
  );

  void newItem() => state = state.copyWith(
    draft: MenuItemDraft(categoryId: state.selectedCategoryId),
    error: null,
    notice: null,
  );

  void clearDraft() => state = state.copyWith(draft: null, error: null);

  void updateDraft(MenuItemDraft Function(MenuItemDraft draft) change) {
    final draft = state.draft;
    if (draft == null) return;
    state = state.copyWith(draft: change(draft));
  }

  void attachImage(String path) =>
      updateDraft((d) => d.copyWith(imagePath: path));

  /// Saves the panel's draft: a new item posts, an existing one updates. Every
  /// figure comes from the draft the cashier typed; nothing is calculated here.
  Future<bool> saveDraft() async {
    final draft = state.draft;
    if (draft == null || !draft.canSave) return false;
    state = state.copyWith(saving: true, error: null, notice: null);
    try {
      final image = draft.imagePath == null ? null : File(draft.imagePath!);
      final description = draft.description.trim();
      if (draft.isNew) {
        await _admin.createItem(
          name: draft.name.trim(),
          price: draft.price!,
          menuId: _menuId(draft.categoryId!),
          categoryId: draft.categoryId!,
          description: description.isEmpty ? null : description,
          isAvailable: draft.isAvailable,
          inStock: draft.inStock,
          taxInclusive: draft.taxInclusive,
          image: image,
        );
      } else {
        await _admin.updateItem(
          draft.id!,
          name: draft.name.trim(),
          price: draft.price!,
          categoryId: draft.categoryId,
          description: description.isEmpty ? null : description,
          isAvailable: draft.isAvailable,
          inStock: draft.inStock,
          taxInclusive: draft.taxInclusive,
          image: image,
        );
      }
      await _refresh();
      state = state.copyWith(
        saving: false,
        draft: null,
        notice: 'تم حفظ الصنف.',
      );
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(saving: false, error: error.displayMessage);
      return false;
    }
  }

  /// Deletes the item being edited, or the one tapped in the grid.
  Future<bool> deleteItem(int id) async {
    state = state.copyWith(saving: true, error: null, notice: null);
    try {
      await _admin.deleteItem(id);
      await _refresh();
      state = state.copyWith(
        saving: false,
        draft: null,
        notice: 'تم حذف الصنف.',
      );
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(saving: false, error: error.displayMessage);
      return false;
    }
  }

  Future<bool> addCategory(String name) async {
    if (name.trim().isEmpty) return false;
    state = state.copyWith(saving: true, error: null, notice: null);
    try {
      await _admin.createCategory(name: name.trim());
      await _refresh();
      state = state.copyWith(saving: false, notice: 'تمت إضافة القسم.');
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(saving: false, error: error.displayMessage);
      return false;
    }
  }

  Future<bool> renameCategory(int id, String name) async {
    if (name.trim().isEmpty) return false;
    state = state.copyWith(saving: true, error: null, notice: null);
    try {
      await _admin.updateCategory(id, name: name.trim());
      await _refresh();
      state = state.copyWith(saving: false, notice: 'تم تعديل القسم.');
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(saving: false, error: error.displayMessage);
      return false;
    }
  }

  /// The server refuses while the category still holds items (422 with its own
  /// message), so the caller shows what it answered instead of a silent delete.
  Future<bool> deleteCategory(int id) async {
    state = state.copyWith(saving: true, error: null, notice: null);
    try {
      await _admin.deleteCategory(id);
      await _refresh();
      state = state.copyWith(
        saving: false,
        selectedCategoryId: state.selectedCategoryId == id
            ? null
            : state.selectedCategoryId,
        notice: 'تم حذف القسم.',
      );
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(saving: false, error: error.displayMessage);
      return false;
    }
  }

  Future<bool> reorderCategories(int oldIndex, int newIndex) async {
    final ids = [for (final category in state.categories) category.id];
    if (oldIndex < 0 || oldIndex >= ids.length) return false;
    final id = ids.removeAt(oldIndex);
    ids.insert(newIndex.clamp(0, ids.length), id);
    try {
      await _admin.reorderCategories(ids);
      await _refresh();
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(error: error.displayMessage);
      return false;
    }
  }

  /// Drops one card onto another slot and sends the whole order, because the
  /// route takes the list rather than a move.
  Future<bool> reorderItems(int itemId, int newIndex) async {
    final visible = [for (final item in state.visible) item.id];
    final from = visible.indexOf(itemId);
    if (from < 0) return false;
    visible.removeAt(from);
    visible.insert(newIndex.clamp(0, visible.length), itemId);
    // Items the filter hid keep their place after the ones on screen.
    final rest = [
      for (final item in state.items)
        if (!visible.contains(item.id)) item.id,
    ];
    try {
      await _admin.reorderItems([...visible, ...rest]);
      await _refresh();
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(error: error.displayMessage);
      return false;
    }
  }

  /// The item's own price in the editor is what the server shows for the base
  /// order type; the sale screen still prices by order type from the cache.
  int _menuId(int categoryId) {
    for (final item in state.items) {
      if (item.categoryId == categoryId && item.menuId != null) {
        return item.menuId!;
      }
    }
    return state.items.isEmpty ? 0 : (state.items.first.menuId ?? 0);
  }

  Future<void> _refresh() async {
    await _catalog.refreshAll();
    final categories = await _catalog.categories();
    final items = await _catalog.items();
    state = state.copyWith(categories: categories, items: items);
  }
}

final menuEditorProvider =
    NotifierProvider<MenuEditorController, MenuEditorState>(
      MenuEditorController.new,
    );
