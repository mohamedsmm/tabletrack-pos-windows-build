import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../catalog/domain/models.dart';
import '../controllers/menu_editor_controller.dart';

/// The menu editor in the language of the sale screen: categories on the
/// leading edge, the items in the middle, and one panel that edits whatever is
/// selected. Every figure is the server's; nothing is priced on the device.
class MenuEditorView extends StatelessWidget {
  const MenuEditorView({
    super.key,
    required this.categories,
    required this.items,
    this.selectedCategoryId,
    this.selectedItem,
    this.draft,
    this.search = '',
    this.saving = false,
    this.error,
    this.onSelectCategory,
    this.onSelectItem,
    this.onAddItem,
    this.onAddCategory,
    this.onSearch,
    this.onSave,
    this.onDelete,
    this.onEditCategory,
    this.onDeleteCategory,
    this.onReorderCategories,
    this.onReorderItems,
    this.onDraftChanged,
    this.canPriceAllBranches = false,
  });

  final List<ItemCategory> categories;
  final List<MenuItem> items;
  final int? selectedCategoryId;
  final MenuItem? selectedItem;
  final MenuItemDraft? draft;
  final String search;
  final bool saving;
  final String? error;

  final void Function(int? categoryId)? onSelectCategory;
  final void Function(MenuItem item)? onSelectItem;
  final VoidCallback? onAddItem;
  final VoidCallback? onAddCategory;
  final ValueChanged<String>? onSearch;
  final VoidCallback? onSave;
  final VoidCallback? onDelete;

  /// The selected category's own controls: the server exposes edit, delete and
  /// reorder, so the panel carries them next to the row.
  final void Function(int categoryId)? onEditCategory;
  final void Function(int categoryId)? onDeleteCategory;
  final void Function(int oldIndex, int newIndex)? onReorderCategories;

  /// Drag-and-drop in the grid; [newIndex] is the slot the card was dropped on.
  final void Function(int itemId, int newIndex)? onReorderItems;
  final bool canPriceAllBranches;
  final void Function(MenuItemDraft Function(MenuItemDraft draft) change)? onDraftChanged;

  List<MenuItem> get _visible {
    final term = search.trim();
    return [
      for (final item in items)
        if ((selectedCategoryId == null ||
                item.categoryId == selectedCategoryId) &&
            (term.isEmpty || item.name.contains(term)))
          item,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: 268, child: _categories(p)),
        const SizedBox(width: 12),
        Expanded(child: _middle(p)),
        const SizedBox(width: 12),
        SizedBox(
          width: 372,
          child: draft == null
              ? const CardBox(child: EmptyState(message: 'اختر صنفًا لتعديله أو اضغط صنف جديد.'))
              : _ItemPanel(
                  // A new key per item resets the fields when another item is picked.
                  key: ValueKey(draft!.id ?? 'new'),
                  draft: draft!,
                  saving: saving,
                  error: error,
                  onChanged: onDraftChanged,
                  onSave: onSave,
                  onDelete: onDelete,
                  canPriceAllBranches: canPriceAllBranches,
                ),
        ),
      ],
    );
  }

  Widget _categories(Palette p) {
    return CardBox(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('الأقسام', style: T.h3.copyWith(color: p.t1)),
              const Spacer(),
              Text(
                '${categories.length}',
                style: T.tiny.copyWith(color: p.t4, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _categoryTile(p, null, 'كل الأصناف', items.length),
          const SizedBox(height: 2),
          Expanded(
            child: ReorderableListView.builder(
              padding: EdgeInsets.zero,
              buildDefaultDragHandles: false,
              itemCount: categories.length,
              onReorder: (oldIndex, newIndex) {
                // The list reports the slot the row lands in before it is
                // lifted out, so a downward move is one short.
                if (newIndex > oldIndex) newIndex -= 1;
                onReorderCategories?.call(oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final category = categories[index];
                return _categoryTile(
                  p,
                  category.id,
                  category.name,
                  category.itemCount,
                  key: ValueKey<int>(category.id),
                  index: index,
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SoftButton(
            label: 'قسم جديد',
            icon: Icons.add,
            height: 44,
            fontSize: 12.5,
            expand: true,
            onTap: onAddCategory,
          ),
        ],
      ),
    );
  }

  Widget _categoryTile(
    Palette p,
    int? id,
    String name,
    int count, {
    Key? key,
    int? index,
  }) {
    final active = selectedCategoryId == id;
    return Padding(
      key: key,
      padding: const EdgeInsets.only(bottom: 4),
      child: Tappable(
        onTap: () => onSelectCategory?.call(id),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 6, 5),
          decoration: BoxDecoration(
            color: active
                ? Palette.accent.withValues(alpha: 0.10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(R.chip),
            border: Border.all(
              color: active
                  ? Palette.accent.withValues(alpha: 0.35)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.small.copyWith(
                    color: active ? Palette.accent : p.t2,
                    fontSize: 12.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '$count',
                style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
              ),
              if (active && id != null) ...[
                _rowAction(
                  p,
                  Icons.edit_outlined,
                  'تعديل القسم',
                  () => onEditCategory?.call(id),
                ),
                _rowAction(
                  p,
                  Icons.delete_outline,
                  'حذف القسم',
                  () => onDeleteCategory?.call(id),
                ),
              ],
              if (index != null)
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(Icons.drag_indicator, size: 15, color: p.w14),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowAction(
    Palette p,
    IconData icon,
    String tooltip,
    VoidCallback onTap,
  ) {
    return Tooltip(
      message: tooltip,
      child: Tappable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          child: Icon(icon, size: 15, color: p.t3),
        ),
      ),
    );
  }

  Widget _middle(Palette p) {
    final visible = _visible;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('أصناف المنيو', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(width: 8),
              Text(
                // The total, so it reconciles with the category counts beside
                // it; the grid below shows whichever category is selected.
                '${items.length} صنف',
                style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
              ),
              const Spacer(),
              SizedBox(
                width: 250,
                child: PosField(
                  label: '',
                  height: 44,
                  hint: 'ابحث عن صنف',
                  hintStyle: T.small.copyWith(color: p.t5, fontSize: 12),
                  onChanged: onSearch,
                ),
              ),
              const SizedBox(width: 8),
              SoftButton(
                label: 'صنف جديد',
                icon: Icons.add,
                height: 44,
                fontSize: 12.5,
                onTap: onAddItem,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: visible.isEmpty
                ? const EmptyState(
                    message: 'لا أصناف في القسم ده.',
                    icon: Icons.local_dining_outlined,
                  )
                : GridView.builder(
                    padding: EdgeInsets.zero,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 210,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.86,
                        ),
                    itemCount: visible.length,
                    itemBuilder: (context, index) =>
                        _draggableCard(p, visible[index], index),
                  ),
          ),
        ],
      ),
    );
  }

  /// Wraps a card so it can be dragged onto another card's slot. The server
  /// owns the order through `PUT /pos/items/reorder`, so the drop only reports
  /// where the card landed.
  Widget _draggableCard(Palette p, MenuItem item, int index) {
    final card = _itemCard(p, item);
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != item.id,
      onAcceptWithDetails: (details) =>
          onReorderItems?.call(details.data, index),
      builder: (context, candidate, rejected) {
        return LongPressDraggable<int>(
          data: item.id,
          feedback: SizedBox(
            width: 190,
            height: 200,
            child: Material(
              color: Colors.transparent,
              child: Opacity(opacity: 0.92, child: _itemCard(p, item)),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: card),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(R.tile),
              border: Border.all(
                color: candidate.isEmpty
                    ? Colors.transparent
                    : Palette.accent.withValues(alpha: 0.6),
                width: 1.4,
              ),
            ),
            child: card,
          ),
        );
      },
    );
  }

  Widget _itemCard(Palette p, MenuItem item) {
    final active = selectedItem?.id == item.id;
    final photo = item.photoUrl;
    return Tappable(
      onTap: () => onSelectItem?.call(item),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(R.tile),
          border: Border.all(
            color: active ? Palette.accent.withValues(alpha: 0.5) : p.w06,
            width: active ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: p.w04,
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: photo == null
                    ? Icon(Icons.image_outlined, size: 20, color: p.w14)
                    : Image.network(
                        photo,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Icon(
                          Icons.image_not_supported_outlined,
                          size: 20,
                          color: p.w14,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.small.copyWith(
                color: p.t1,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (item.hasVariations) ...[
              const SizedBox(height: 4),
              // Variations belong to their parent, so the card names them in a
              // pill that hugs its own text instead of a full-width band.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: p.w04,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 150),
                    child: Text(
                      [for (final v in item.variations) v.name].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.tiny.copyWith(color: p.t3, fontSize: 9.5),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 3),
            Row(
              children: [
                MoneyText(
                  item.priceFor(0),
                  symbol: true,
                  style: T.tiny.copyWith(color: p.t3, fontSize: 11.5),
                ),
                const Spacer(),
                if (!item.isAvailable)
                  Text(
                    'موقوف',
                    style: T.tiny.copyWith(
                      color: const Color(0xFFC7401F),
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemPanel extends StatefulWidget {
  const _ItemPanel({
    super.key,
    required this.draft,
    required this.saving,
    this.error,
    this.onChanged,
    this.onSave,
    this.onDelete,
    this.canPriceAllBranches = false,
  });

  final MenuItemDraft draft;
  final bool saving;
  final String? error;
  final void Function(MenuItemDraft Function(MenuItemDraft draft) change)? onChanged;
  final VoidCallback? onSave;
  final VoidCallback? onDelete;
  final bool canPriceAllBranches;

  @override
  State<_ItemPanel> createState() => _ItemPanelState();
}

class _ItemPanelState extends State<_ItemPanel> {
  late final _name = TextEditingController(text: widget.draft.name);
  late final _price = TextEditingController(text: widget.draft.priceText);
  late final _description = TextEditingController(text: widget.draft.description);

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  void _change(MenuItemDraft Function(MenuItemDraft draft) change) =>
      widget.onChanged?.call(change);

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final draft = widget.draft;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                draft.isNew ? 'صنف جديد' : 'تعديل الصنف',
                style: T.h3.copyWith(color: p.t1),
              ),
              const Spacer(),
              if (!draft.isNew)
                Text(
                  '#${draft.id}',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PosField(
                    label: 'اسم الصنف',
                    height: 48,
                    hint: 'مثال: شاورما فراخ',
                    controller: _name,
                    onChanged: (value) => _change((d) => d.copyWith(name: value)),
                  ),
                  const SizedBox(height: 10),
                  PosField(
                    label: 'السعر (ج.م)',
                    height: 48,
                    hint: '0.00',
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) => _change((d) => d.copyWith(priceText: value)),
                  ),
                  const SizedBox(height: 10),
                  PosField(
                    label: 'الوصف',
                    height: 48,
                    hint: 'اختياري',
                    controller: _description,
                    onChanged: (value) => _change((d) => d.copyWith(description: value)),
                  ),
                  const SizedBox(height: 12),
                  _toggleRow(p, 'متاح للبيع', draft.isAvailable,
                      () => _change((d) => d.copyWith(isAvailable: !d.isAvailable))),
                  _toggleRow(p, 'في المخزون', draft.inStock,
                      () => _change((d) => d.copyWith(inStock: !d.inStock))),
                  _toggleRow(p, 'ضريبة مشمولة في السعر', draft.taxInclusive,
                      () => _change((d) => d.copyWith(taxInclusive: !d.taxInclusive))),
                  if (widget.canPriceAllBranches && !draft.isNew)
                    _toggleRow(p, 'تطبيق السعر على الصنف نفسه في كل الفروع', draft.allBranchesPrice,
                        () => _change((d) => d.copyWith(allBranchesPrice: !d.allBranchesPrice))),
                  if (draft.categoryId == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'اختر القسم من القائمة قبل الحفظ.',
                        style: T.tiny.copyWith(color: const Color(0xFFB45309), fontSize: 11),
                      ),
                    ),
                  const SizedBox(height: 12),
                  SectionLabel('المتغيرات'),
                  const SizedBox(height: 6),
                  if (draft.variations.isEmpty)
                    Text(
                      'لا متغيرات. الصنف بسعر واحد.',
                      style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                    )
                  else
                    for (final variation in draft.variations)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: p.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: p.w06),
                          ),
                          child: Row(
                            children: [
                              Text(variation.name,
                                  style: T.small.copyWith(color: p.t2, fontSize: 12)),
                              const Spacer(),
                              MoneyText(
                                variation.price,
                                symbol: true,
                                style: T.tiny.copyWith(color: p.t3, fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                  const SizedBox(height: 12),
                  SectionLabel('مجموعات الإضافات'),
                  const SizedBox(height: 6),
                  Text(
                    draft.modifierGroups.isEmpty
                        ? 'لا مجموعات مربوطة.'
                        : draft.modifierGroups.map((group) => group.name).join(' · '),
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'المتغيرات والإضافات والصور تُعدّل من لوحة التحكم.',
                    style: T.tiny.copyWith(color: p.t5, fontSize: 10.5),
                  ),
                  if (widget.error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      widget.error!,
                      style: T.tiny.copyWith(
                        color: const Color(0xFFC7401F),
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (!draft.isNew)
                SizedBox(
                  width: 96,
                  child: GhostButton(
                    label: 'حذف',
                    height: 48,
                    onTap: widget.saving ? null : widget.onDelete,
                  ),
                ),
              if (!draft.isNew) const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  label: widget.saving ? 'جارٍ الحفظ…' : 'حفظ الصنف',
                  height: 48,
                  fontSize: 13.5,
                  color: Palette.accent,
                  foreground: Palette.onAccent,
                  onTap: widget.saving || !draft.canSave ? null : widget.onSave,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _toggleRow(Palette p, String label, bool value, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t2, fontSize: 12.5)),
          const Spacer(),
          PosSwitch(value: value, onChanged: (_) => onTap()),
        ],
      ),
    );
  }
}
