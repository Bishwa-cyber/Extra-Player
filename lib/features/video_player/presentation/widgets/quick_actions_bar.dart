import 'package:flutter/material.dart';
class QuickActionsBar extends StatefulWidget {
  final VoidCallback onRotate;
  final VoidCallback onSpeed;
  final VoidCallback onPip;
  final VoidCallback onBackground;
  final VoidCallback onEqualizer;
  final VoidCallback onLoop;
  final VoidCallback onCapture;
  final VoidCallback onCast;
  const QuickActionsBar({
    super.key,
    required this.onRotate,
    required this.onSpeed,
    required this.onPip,
    required this.onBackground,
    required this.onEqualizer,
    required this.onLoop,
    required this.onCapture,
    required this.onCast,
  });
  @override
  State<QuickActionsBar> createState() => _QuickActionsBarState();
}
class _QuickActionsBarState extends State<QuickActionsBar> {
  bool _isExpanded = false;
  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }
  @override
  Widget build(BuildContext context) {
    final allItems = [
      _ActionItem(icon: Icons.camera_alt, label: "Capture", onTap: widget.onCapture),
      _ActionItem(icon: Icons.cast, label: "Cast", onTap: widget.onCast),
      _ActionItem(icon: Icons.screen_rotation, label: "Rotation", onTap: widget.onRotate),
      _ActionItem(icon: Icons.speed, label: "Speed", onTap: widget.onSpeed),
      _ActionItem(icon: Icons.picture_in_picture_alt, label: "PIP", onTap: widget.onPip),
      _ActionItem(icon: Icons.headset, label: "Background", onTap: widget.onBackground),
      _ActionItem(icon: Icons.graphic_eq, label: "Equalizer", onTap: widget.onEqualizer),
      _ActionItem(icon: Icons.repeat, label: "Loop", onTap: widget.onLoop),
    ];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.zero,
        border: Border.all(color: Colors.white10),
      ),
      child: _isExpanded
          ? _buildExpandedList(allItems)
          : _buildCollapsedRow(allItems),
    );
  }
  Widget _buildCollapsedRow(List<_ActionItem> items) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIcon(items[0]),
        const SizedBox(width: 20),
        _buildIcon(items[1]),
        const SizedBox(width: 20),
        IconButton(
          onPressed: _toggleExpand,
          icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
          tooltip: "Show More",
        ),
      ],
    );
  }
  Widget _buildExpandedList(List<_ActionItem> items) {
    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        IconButton(
          onPressed: _toggleExpand,
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
          tooltip: "Show Less",
        ),
        const SizedBox(width: 10),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(right: 24.0),
          child: _buildIcon(item),
        )),
      ],
    );
  }
  Widget _buildIcon(_ActionItem item) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, color: Colors.white, size: 24),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
class _ActionItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  _ActionItem({required this.icon, required this.label, required this.onTap});
}