import 'package:flutter/material.dart';
import 'custom_numeric_keypad.dart';

class OfferInputForm extends StatelessWidget {
  final TextEditingController offerController;
  final TextEditingController milesController;
  final TextEditingController minutesController;
  final InputFieldType activeField;
  final Function(InputFieldType) onFocusField;
  final VoidCallback onCalculate;
  final VoidCallback onClear;
  final VoidCallback onSave;
  final bool hasValidInput;

  const OfferInputForm({
    super.key,
    required this.offerController,
    required this.milesController,
    required this.minutesController,
    required this.activeField,
    required this.onFocusField,
    required this.onCalculate,
    required this.onClear,
    required this.onSave,
    required this.hasValidInput,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const doorDashRed = Color(0xFFFF3008);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: doorDashRed.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.directions_run_rounded,
                    color: doorDashRed,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Trip Offer Calculator',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.2,
                  ),
                ),
                const Spacer(),
                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextButton.icon(
                    onPressed: onClear,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Reset'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.onSurfaceVariant,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Total Offer Input Field with Active Focus Highlight
            _buildInputField(
              context,
              controller: offerController,
              fieldType: InputFieldType.offer,
              label: 'Total Offer Amount',
              hint: '0.00',
              prefixIcon: Icons.attach_money_rounded,
              suffixText: 'USD',
              isBold: true,
            ),
            const SizedBox(height: 14),

            // Row for Miles and Minutes
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    context,
                    controller: milesController,
                    fieldType: InputFieldType.miles,
                    label: 'Total Miles',
                    hint: '0.0',
                    prefixIcon: Icons.add_road_rounded,
                    suffixText: 'mi',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInputField(
                    context,
                    controller: minutesController,
                    fieldType: InputFieldType.minutes,
                    label: 'Total Minutes',
                    hint: '0',
                    prefixIcon: Icons.timer_outlined,
                    suffixText: 'min',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Big Bold DoorDash-style Red CTA Button
            ElevatedButton.icon(
              onPressed: hasValidInput ? onSave : null,
              icon: const Icon(Icons.bookmark_add_rounded),
              label: const Text('SAVE OFFER TO HISTORY'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: doorDashRed,
                disabledBackgroundColor: doorDashRed.withValues(alpha: 0.3),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    BuildContext context, {
    required TextEditingController controller,
    required InputFieldType fieldType,
    required String label,
    required String hint,
    required IconData prefixIcon,
    required String suffixText,
    bool isBold = false,
  }) {
    final isFocused = activeField == fieldType;
    const doorDashRed = Color(0xFFFF3008);

    return InkWell(
      onTap: () => onFocusField(fieldType),
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: isFocused
              ? [
                  BoxShadow(
                    color: doorDashRed.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: TextFormField(
          controller: controller,
          readOnly: true, // Uses driving-friendly 10-key keypad
          showCursor: true,
          onTap: () => onFocusField(fieldType),
          onChanged: (_) => onCalculate(),
          style: TextStyle(
            fontWeight: isBold ? FontWeight.w900 : FontWeight.bold,
            fontSize: isBold ? 20 : 16,
            color: isFocused ? doorDashRed : null,
          ),
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(
              prefixIcon,
              color: isFocused ? doorDashRed : null,
            ),
            suffixText: suffixText,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: doorDashRed, width: 2.5),
            ),
            enabledBorder: isFocused
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: doorDashRed, width: 2.5),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
