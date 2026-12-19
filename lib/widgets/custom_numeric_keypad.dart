import 'package:flutter/material.dart';

enum InputFieldType { offer, miles, minutes }

class CustomNumericKeypad extends StatelessWidget {
  final InputFieldType activeField;
  final Function(InputFieldType) onSelectField;
  final Function(String) onKeyPressed;
  final VoidCallback onDeletePressed;
  final VoidCallback onClearPressed;
  final VoidCallback onDonePressed;
  final VoidCallback onHideKeyboard;

  static const doorDashRed = Color(0xFFFF3008);

  const CustomNumericKeypad({
    super.key,
    required this.activeField,
    required this.onSelectField,
    required this.onKeyPressed,
    required this.onDeletePressed,
    required this.onClearPressed,
    required this.onDonePressed,
    required this.onHideKeyboard,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Field Selector Segment Tabs (Offer / Miles / Minutes)
              Row(
                children: [
                  Expanded(
                    child: _buildFieldTab(
                      context,
                      type: InputFieldType.offer,
                      label: '\$ Offer',
                      icon: Icons.attach_money_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFieldTab(
                      context,
                      type: InputFieldType.miles,
                      label: 'Miles',
                      icon: Icons.add_road_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFieldTab(
                      context,
                      type: InputFieldType.minutes,
                      label: 'Minutes',
                      icon: Icons.timer_outlined,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.keyboard_hide_rounded,
                        color: Colors.grey),
                    tooltip: 'Hide Keyboard',
                    onPressed: onHideKeyboard,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 10-Key Numeric Grid (Large Touch Targets for Driving)
              Row(
                children: [
                  Expanded(child: _buildKey('1')),
                  const SizedBox(width: 10),
                  Expanded(child: _buildKey('2')),
                  const SizedBox(width: 10),
                  Expanded(child: _buildKey('3')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildKey('4')),
                  const SizedBox(width: 10),
                  Expanded(child: _buildKey('5')),
                  const SizedBox(width: 10),
                  Expanded(child: _buildKey('6')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildKey('7')),
                  const SizedBox(width: 10),
                  Expanded(child: _buildKey('8')),
                  const SizedBox(width: 10),
                  Expanded(child: _buildKey('9')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildActionKey(
                      text: '.',
                      onTap: () => onKeyPressed('.'),
                      context: context,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _buildKey('0')),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildActionKey(
                      icon: Icons.backspace_outlined,
                      onTap: onDeletePressed,
                      context: context,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Big Action Bar: Clear & Next / Done
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: onClearPressed,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        side: const BorderSide(color: Colors.grey),
                      ),
                      child: const Text('Clear Field',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: onDonePressed,
                      icon: Icon(_getNextOrDoneIcon()),
                      label: Text(_getNextOrDoneLabel()),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: doorDashRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldTab(
    BuildContext context, {
    required InputFieldType type,
    required String label,
    required IconData icon,
  }) {
    final isSelected = activeField == type;
    final theme = Theme.of(context);

    return InkWell(
      onTap: () => onSelectField(type),
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? doorDashRed
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? Colors.white
                  : theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? Colors.white
                    : theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKey(String number) {
    return _KeypadButton(
      label: number,
      onTap: () => onKeyPressed(number),
    );
  }

  Widget _buildActionKey({
    String? text,
    IconData? icon,
    required VoidCallback onTap,
    required BuildContext context,
    Color? color,
  }) {
    return _KeypadButton(
      label: text,
      icon: icon,
      color: color,
      onTap: onTap,
    );
  }

  IconData _getNextOrDoneIcon() {
    switch (activeField) {
      case InputFieldType.offer:
      case InputFieldType.miles:
        return Icons.arrow_forward_rounded;
      case InputFieldType.minutes:
        return Icons.check_circle_rounded;
    }
  }

  String _getNextOrDoneLabel() {
    switch (activeField) {
      case InputFieldType.offer:
        return 'NEXT: MILES';
      case InputFieldType.miles:
        return 'NEXT: MINUTES';
      case InputFieldType.minutes:
        return 'DONE';
    }
  }
}

class _KeypadButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final Color? color;
  final VoidCallback onTap;

  const _KeypadButton({
    this.label,
    this.icon,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF4F4F4),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: const Color(0xFFFF3008).withValues(alpha: 0.2),
        child: Container(
          height: 56, // Extra large touch target for driving
          alignment: Alignment.center,
          child: icon != null
              ? Icon(icon, size: 26, color: color ?? theme.colorScheme.onSurface)
              : Text(
                  label ?? '',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: color ?? theme.colorScheme.onSurface,
                  ),
                ),
        ),
      ),
    );
  }
}
