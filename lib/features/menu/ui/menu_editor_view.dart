import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../catalog/domain/models.dart';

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
    this.search = '',
    this.saving = false,
    this.error,
    this.onSelectCategory,
    this.onSelectItem,
    this.onAddItem,
    this.onAddCategory,
    this.onSearch,
    this.onSave,
    this.onCancel,
    this.onDelete,
    this.onPickImage,
    this.onEditCategory,
    this.onDeleteCategory,
    this.onReorderCategories,
    this.onReorderItems,
  });

  final List<ItemCategory> categories;
  final List<MenuItem> items;
  final int? selectedCategoryId;
  final MenuItem? selectedItem;
  final String search;
  final bool saving;
  final String? error;

  final void Function(int? categoryId)? onSelectCategory;
  final void Function(MenuItem item)? onSelectItem;
  final VoidCallback? onAddItem;
  final VoidCallback? onAddCategory;
  final ValueChanged<String>? onSearch;
  final VoidCallback? onSave;
  final VoidCallback? onCancel;
  final VoidCallback? onDelete;
  final VoidCallback? onPickImage;

  /// The selected category's own controls: the server exposes edit, delete and
  /// reorder, so the panel carries them next to the row.
  final void Function(int categoryId)? onEditCategory;
  final void Function(int categoryId)? onDeleteCategory;
  final void Function(int oldIndex, int newIndex)? onReorderCategories;

  /// Drag-and-drop in the grid; [newIndex] is the slot the card was dropped on.
  final void Function(int itemId, int newIndex)? onReorderItems;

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
        SizedBox(width: 372, child: _panel(p)),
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
      child: GestureDetector(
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
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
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
    return GestureDetector(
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

  /// Price field: the box stays empty until there is a price, the placeholder
  /// is a muted format hint rather than a value, and the currency sits outside
  /// the box so it never reads as part of the number.
  Widget _priceField(Palette p, MenuItem? item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('السعر', style: T.small.copyWith(color: p.t4)),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: p.w04,
                  borderRadius: BorderRadius.circular(R.field),
                  border: Border.all(color: p.w06),
                ),
                child: TextField(
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.right,
                  cursorColor: Palette.accent,
                  style: T.body.copyWith(color: p.t1),
                  controller: TextEditingController(
                    text: item == null ? '' : item.priceFor(0).format(),
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: '0.00',
                    hintStyle: T.small.copyWith(color: p.t5, fontSize: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('ج.م', style: T.small.copyWith(color: p.t4)),
          ],
        ),
      ],
    );
  }

  Widget _panel(Palette p) {
    final item = selectedItem;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                item == null ? 'صنف جديد' : 'تعديل الصنف',
                style: T.h3.copyWith(color: p.t1),
              ),
              const Spacer(),
              if (item != null)
                Text(
                  '#${item.id}',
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
                    controller: TextEditingController(text: item?.name ?? ''),
                  ),
                  const SizedBox(height: 10),
                  _priceField(p, item),
                  const SizedBox(height: 10),
                  PosField(
                    label: 'الوصف',
                    height: 48,
                    hint: 'اختياري',
                    controller: TextEditingController(
                      text: item?.description ?? '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionLabel('الصورة'),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: onPickImage,
                    child: Container(
                      height: 74,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.card,
                        borderRadius: BorderRadius.circular(R.tile),
                        border: Border.all(
                          color: p.w06,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 18,
                            color: p.t4,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'اختر صورة (حتى 2 ميجا)',
                            style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _toggleRow(p, 'متاح للبيع', item?.isAvailable ?? true),
                  _toggleRow(p, 'في المخزون', true),
                  _toggleRow(p, 'ضريبة مشمولة', true),
                  const SizedBox(height: 12),
                  SectionLabel('المتغيرات'),
                  const SizedBox(height: 6),
                  if (item == null || item.variations.isEmpty)
                    Text(
                      'لا متغيرات. الصنف بسعر واحد.',
                      style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                    )
                  else
                    for (final variation in item.variations)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: p.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: p.w06),
                          ),
                          child: Row(
                            children: [
                              Text(
                                variation.name,
                                style: T.small.copyWith(
                                  color: p.t2,
                                  fontSize: 12,
                                ),
                              ),
                              const Spacer(),
                              MoneyText(
                                variation.price,
                                symbol: true,
                                style: T.tiny.copyWith(
                                  color: p.t3,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  const SizedBox(height: 6),
                  SoftButton(
                    label: 'إضافة متغير',
                    icon: Icons.add,
                    height: 40,
                    fontSize: 11.5,
                    expand: true,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  SectionLabel('مجموعات الإضافات'),
                  const SizedBox(height: 6),
                  Text(
                    item == null || item.modifierGroups.isEmpty
                        ? 'لا مجموعات مربوطة.'
                        : item.modifierGroups
                              .map((group) => group.name)
                              .join(' · '),
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      error!,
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
              if (item != null)
                SizedBox(
                  width: 96,
                  child: GhostButton(
                    label: 'حذف',
                    height: 48,
                    onTap: saving ? null : onDelete,
                  ),
                ),
              if (item != null) const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  label: saving ? 'جارٍ الحفظ…' : 'حفظ الصنف',
                  height: 48,
                  fontSize: 13.5,
                  color: Palette.accent,
                  foreground: const Color(0xFF0A0A0B),
                  onTap: saving ? null : onSave,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _toggle(Palette p, bool value) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 46,
        height: 28,
        padding: const EdgeInsets.all(3),
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: value ? Palette.accent : p.w06,
          borderRadius: BorderRadius.circular(R.pill),
        ),
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            // The thumb stays light in both states; only the track carries the
            // accent, so the row never reads as a heavy black dot.
            color: value ? const Color(0xFFFFFFFF) : p.card,
            shape: BoxShape.circle,
            border: Border.all(color: p.w06),
          ),
        ),
      ),
    );
  }

  Widget _toggleRow(Palette p, String label, bool value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t2, fontSize: 12.5)),
          const Spacer(),
          _toggle(p, value),
        ],
      ),
    );
  }
}
