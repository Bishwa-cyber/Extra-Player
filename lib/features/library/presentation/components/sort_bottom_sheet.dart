import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
enum SortOption {
  dateNewest,
  dateOldest,
  sizeLargest,
  sizeSmallest,
  nameAZ,
  nameZA,
}
class SortBottomSheet extends StatelessWidget {
  final VoidCallback onSelectAll;
  final Function(SortOption) onSortSelected;
  final SortOption currentSort;
  const SortBottomSheet({
    super.key,
    required this.onSelectAll,
    required this.onSortSelected,
    required this.currentSort,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = theme.scaffoldBackgroundColor;
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            _buildDragHandle(),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                "Options",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ),
            _buildMenuItem(
              context,
              icon: Symbols.select_all,
              label: "Select All Items",
              onTap: () {
                Navigator.pop(context);
                onSelectAll();
              },
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(height: 1),
            ),
            _buildMenuItem(
              context,
              icon: Symbols.sort,
              label: "Sort By...",
              trailing: Icon(Icons.chevron_right, color: theme.hintColor),
              onTap: () {
                Navigator.pop(context);
                _showSortOptions(context);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
  void _showSortOptions(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              _buildDragHandle(),
              const SizedBox(height: 15),
              Text(
                "Sort By",
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildSortOption(context, "Newest Date First", SortOption.dateNewest),
                    _buildSortOption(context, "Oldest Date First", SortOption.dateOldest),
                    const Divider(indent: 20, endIndent: 20),
                    _buildSortOption(context, "Name (A - Z)", SortOption.nameAZ),
                    _buildSortOption(context, "Name (Z - A)", SortOption.nameZA),
                    const Divider(indent: 20, endIndent: 20),
                    _buildSortOption(context, "Largest Size", SortOption.sizeLargest),
                    _buildSortOption(context, "Smallest Size", SortOption.sizeSmallest),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildDragHandle() {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.4),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
  Widget _buildMenuItem(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap, Widget? trailing}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Theme.of(context).primaryColor, size: 22),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    );
  }
  Widget _buildSortOption(BuildContext context, String label, SortOption value) {
    final isSelected = currentSort == value;
    final theme = Theme.of(context);
    final activeColor = theme.primaryColor;
    return ListTile(
      onTap: () {
        onSortSelected(value);
        Navigator.pop(context);
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? activeColor : null,
        ),
      ),
      trailing: isSelected
          ? Icon(Symbols.check, color: activeColor, weight: 600)
          : null,
      tileColor: isSelected ? activeColor.withOpacity(0.08) : null,
    );
  }
}