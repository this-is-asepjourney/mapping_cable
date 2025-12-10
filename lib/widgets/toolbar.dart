import 'package:flutter/material.dart';

enum ToolMode {
  select,
  addCable,
  addNode,
  addClosure,
  addODP,
  addODC,
  addSplitter,
}

class Toolbar extends StatelessWidget {
  final ToolMode selectedMode;
  final Function(ToolMode) onModeChanged;
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback? onResetZoom;
  final VoidCallback? onDelete;
  final VoidCallback? onClear;

  const Toolbar({
    super.key,
    required this.selectedMode,
    required this.onModeChanged,
    this.onZoomIn,
    this.onZoomOut,
    this.onResetZoom,
    this.onDelete,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Tool buttons
          _buildToolButton(
            icon: Icons.near_me,
            label: 'Select',
            mode: ToolMode.select,
            isSelected: selectedMode == ToolMode.select,
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.show_chart,
            label: 'Cable',
            mode: ToolMode.addCable,
            isSelected: selectedMode == ToolMode.addCable,
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.radio_button_checked,
            label: 'Node',
            mode: ToolMode.addNode,
            isSelected: selectedMode == ToolMode.addNode,
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.crop_square,
            label: 'Closure',
            mode: ToolMode.addClosure,
            isSelected: selectedMode == ToolMode.addClosure,
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.hexagon,
            label: 'ODP',
            mode: ToolMode.addODP,
            isSelected: selectedMode == ToolMode.addODP,
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.rectangle,
            label: 'ODC',
            mode: ToolMode.addODC,
            isSelected: selectedMode == ToolMode.addODC,
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.circle,
            label: 'Splitter',
            mode: ToolMode.addSplitter,
            isSelected: selectedMode == ToolMode.addSplitter,
          ),
          const Spacer(),
          // Zoom controls
          IconButton(
            icon: const Icon(Icons.zoom_in),
            onPressed: onZoomIn,
            tooltip: 'Zoom In',
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out),
            onPressed: onZoomOut,
            tooltip: 'Zoom Out',
          ),
          IconButton(
            icon: const Icon(Icons.fit_screen),
            onPressed: onResetZoom,
            tooltip: 'Reset Zoom',
          ),
          const SizedBox(width: 16),
          // Delete button
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: onDelete,
            tooltip: 'Delete Selected',
            color: Colors.red,
          ),
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: onClear,
            tooltip: 'Clear All',
            color: Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required ToolMode mode,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => onModeChanged(mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? Colors.blue.shade700 : Colors.grey,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? Colors.white : Colors.black87,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

