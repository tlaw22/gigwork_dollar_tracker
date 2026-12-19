import 'dart:async';
import 'package:flutter/material.dart';

class SessionTrackerCard extends StatefulWidget {
  final double totalEarnings;
  final double totalMiles;
  final double dailyEarnings;
  final double dailyMiles;
  final int dailyTripsCount;

  const SessionTrackerCard({
    super.key,
    required this.totalEarnings,
    required this.totalMiles,
    this.dailyEarnings = 0.0,
    this.dailyMiles = 0.0,
    this.dailyTripsCount = 0,
  });

  @override
  State<SessionTrackerCard> createState() => SessionTrackerCardState();
}

class SessionTrackerCardState extends State<SessionTrackerCard> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _isRunning = false;

  bool get isRunning => _isRunning;

  bool startSessionIfNotRunning() {
    if (!_isRunning) {
      _startTimer();
      return true;
    }
    return false;
  }

  final TextEditingController _hoursController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();

  static const doorDashRed = Color(0xFFFF3008);
  static const doorDashTeal = Color(0xFF00875A);

  @override
  void dispose() {
    _timer?.cancel();
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsed += const Duration(seconds: 1);
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _elapsed = Duration.zero;
    });
  }

  void _showAdjustTimeDialog() {
    _hoursController.text = _elapsed.inHours.toString();
    _minutesController.text = (_elapsed.inMinutes % 60).toString();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Driving Session Time'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter the total time driving during this session:',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _hoursController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Hours',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _minutesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final hrs = int.tryParse(_hoursController.text.trim()) ?? 0;
              final mins = int.tryParse(_minutesController.text.trim()) ?? 0;
              setState(() {
                _elapsed = Duration(hours: hrs, minutes: mins);
              });
              Navigator.pop(ctx);
            },
            child: const Text('Set Time'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  double get _sessionHours => _elapsed.inSeconds / 3600.0;

  double get _sessionPayPerHour =>
      _sessionHours > 0 ? widget.totalEarnings / _sessionHours : 0.0;

  double get _sessionPayPerMile =>
      widget.totalMiles > 0 ? widget.totalEarnings / widget.totalMiles : 0.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title Header & Active Badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: doorDashTeal.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.access_time_filled_rounded,
                    color: doorDashTeal,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Current Driving Session',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.2,
                  ),
                ),
                const Spacer(),
                if (_isRunning)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: doorDashTeal.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, color: doorDashTeal, size: 8),
                        SizedBox(width: 6),
                        Text(
                          'ACTIVE SHIFT',
                          style: TextStyle(
                            color: doorDashTeal,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Main Session Timer Counter Display
            Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2A2A2A)
                    : const Color(0xFFF7F7F7),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF3A3A3A)
                      : const Color(0xFFE8E8E8),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'SESSION DRIVING TIME',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _formatDuration(_elapsed),
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.edit_note_rounded,
                          size: 24,
                          color: doorDashTeal,
                        ),
                        tooltip: 'Edit Session Duration',
                        onPressed: _showAdjustTimeDialog,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Controls: Start/Pause & Reset
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRunning ? _pauseTimer : _startTimer,
                    icon: Icon(_isRunning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded),
                    label: Text(_isRunning ? 'PAUSE SESSION' : 'START SESSION'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: _isRunning
                          ? const Color(0xFFE53935)
                          : doorDashTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: _resetTimer,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Reset'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    side: const BorderSide(color: Color(0xFFCCCCCC)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 14),

            // Outputs: Session $/Mile and Session $/Hour
            Text(
              'Session Performance Output',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _buildSessionMetricTile(
                    context,
                    title: 'Session \$/Mile',
                    value: '\$${_sessionPayPerMile.toStringAsFixed(2)}',
                    subtitle:
                        '\$${widget.totalEarnings.toStringAsFixed(2)} / ${widget.totalMiles.toStringAsFixed(1)} mi',
                    icon: Icons.alt_route_rounded,
                    color: doorDashTeal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSessionMetricTile(
                    context,
                    title: 'Session \$/Hour',
                    value: '\$${_sessionPayPerHour.toStringAsFixed(2)}',
                    subtitle:
                        '\$${widget.totalEarnings.toStringAsFixed(2)} / ${_sessionHours.toStringAsFixed(2)} hrs',
                    icon: Icons.access_time_filled_rounded,
                    color: doorDashRed,
                  ),
                ),
              ],
            ),

            // Daily Totals Section
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Today's Daily Totals",
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: doorDashRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'TODAY',
                    style: TextStyle(
                      color: doorDashRed,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF262626) : const Color(0xFFFFF7F5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: doorDashRed.withValues(alpha: 0.25),
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildDailyStatItem(
                    context,
                    label: 'Money Earned Today',
                    value: '\$${widget.dailyEarnings.toStringAsFixed(2)}',
                    icon: Icons.payments_rounded,
                    color: doorDashRed,
                  ),
                  _buildDailyStatItem(
                    context,
                    label: 'Miles Today',
                    value: '${widget.dailyMiles.toStringAsFixed(1)} mi',
                    icon: Icons.alt_route_rounded,
                    color: doorDashTeal,
                  ),
                  _buildDailyStatItem(
                    context,
                    label: 'Trips Today',
                    value: '${widget.dailyTripsCount}',
                    icon: Icons.local_shipping_rounded,
                    color: Colors.amber.shade800,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyStatItem(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 11,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w900,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildSessionMetricTile(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF262626) : const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              Icon(icon, color: color, size: 16),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
