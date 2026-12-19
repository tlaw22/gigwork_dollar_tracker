import 'package:flutter/material.dart';
import '../models/trip_offer.dart';
import '../services/app_launcher_service.dart';
import '../widgets/custom_numeric_keypad.dart';
import '../widgets/metric_card.dart';
import '../widgets/offer_input_form.dart';
import '../widgets/pwa_install_dialog.dart';
import '../widgets/session_tracker_card.dart';
import '../widgets/trip_history_card.dart';
import 'about_screen.dart';
import 'offer_log_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final TextEditingController _offerController = TextEditingController();
  final TextEditingController _milesController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();

  InputFieldType _activeField = InputFieldType.offer;
  bool _isKeypadOpen = false;

  final GlobalKey<SessionTrackerCardState> _sessionTrackerKey =
      GlobalKey<SessionTrackerCardState>();

  TripOffer? _currentOffer;
  final List<TripOffer> _history = [];

  static const doorDashRed = Color(0xFFFF3008);

  @override
  void initState() {
    super.initState();
    // Default initial text field values
    _offerController.text = '10.00';
    _milesController.text = '9';
    _minutesController.text = '20';
    _calculateMetrics();

    // Prompt user to install PWA on web launch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        PwaInstallDialog.showIfWeb(context);
      }
    });
  }

  @override
  void dispose() {
    _offerController.dispose();
    _milesController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  TextEditingController get _activeController {
    switch (_activeField) {
      case InputFieldType.offer:
        return _offerController;
      case InputFieldType.miles:
        return _milesController;
      case InputFieldType.minutes:
        return _minutesController;
    }
  }

  void _handleKeyPressed(String key) {
    setState(() {
      final text = _activeController.text;
      if (key == '.') {
        if (!text.contains('.')) {
          _activeController.text = text.isEmpty ? '0.' : '$text.';
        }
      } else {
        _activeController.text = text + key;
      }
      _calculateMetrics();
    });
  }

  void _handleDeletePressed() {
    setState(() {
      final text = _activeController.text;
      if (text.isNotEmpty) {
        _activeController.text = text.substring(0, text.length - 1);
        _calculateMetrics();
      }
    });
  }

  void _handleClearPressed() {
    setState(() {
      _activeController.clear();
      _calculateMetrics();
    });
  }

  void _openKeypadBottomSheet(InputFieldType field) {
    setState(() {
      _activeField = field;
    });

    if (_isKeypadOpen) return; // Bottom sheet is already active

    _isKeypadOpen = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.2),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (ctx, setBottomSheetState) {
            return CustomNumericKeypad(
              activeField: _activeField,
              onSelectField: (type) {
                setState(() {
                  _activeField = type;
                });
                setBottomSheetState(() {});
              },
              onKeyPressed: (key) {
                _handleKeyPressed(key);
                setBottomSheetState(() {});
              },
              onDeletePressed: () {
                _handleDeletePressed();
                setBottomSheetState(() {});
              },
              onClearPressed: () {
                _handleClearPressed();
                setBottomSheetState(() {});
              },
              onDonePressed: () {
                if (_activeField == InputFieldType.offer) {
                  setState(() {
                    _activeField = InputFieldType.miles;
                  });
                  setBottomSheetState(() {});
                } else if (_activeField == InputFieldType.miles) {
                  setState(() {
                    _activeField = InputFieldType.minutes;
                  });
                  setBottomSheetState(() {});
                } else {
                  Navigator.pop(bottomSheetContext);
                }
              },
              onHideKeyboard: () {
                Navigator.pop(bottomSheetContext);
              },
            );
          },
        );
      },
    ).whenComplete(() {
      setState(() {
        _isKeypadOpen = false;
      });
    });
  }

  void _calculateMetrics() {
    final offer = double.tryParse(_offerController.text.trim()) ?? 0.0;
    final miles = double.tryParse(_milesController.text.trim()) ?? 0.0;
    final minutes = double.tryParse(_minutesController.text.trim()) ?? 0.0;

    if (offer > 0 && miles > 0 && minutes > 0) {
      setState(() {
        _currentOffer = TripOffer(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          offerAmount: offer,
          totalMiles: miles,
          totalMinutes: minutes,
        );
      });
    } else {
      setState(() {
        _currentOffer = null;
      });
    }
  }

  void _clearInputs() {
    _offerController.clear();
    _milesController.clear();
    _minutesController.clear();
    setState(() {
      _currentOffer = null;
      _activeField = InputFieldType.offer;
    });
  }

  void _saveCurrentOffer() {
    if (_currentOffer != null) {
      final isFirstOfferToday = _dailyTripsCount == 0;

      setState(() {
        _history.insert(0, _currentOffer!);
      });

      // Auto-start driving session if not currently running on first offer of the day!
      _sessionTrackerKey.currentState?.startSessionIfNotRunning();

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFirstOfferToday
                ? 'Saved offer \$${_currentOffer!.offerAmount.toStringAsFixed(2)} & Auto-Started Driving Session!'
                : 'Saved offer \$${_currentOffer!.offerAmount.toStringAsFixed(2)} to log',
          ),
          backgroundColor: doorDashRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'VIEW LOG',
            textColor: Colors.white,
            onPressed: () {
              setState(() {
                _currentIndex = 1; // Switch to Log tab
              });
            },
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _deleteHistoryItem(TripOffer offer) {
    setState(() {
      _history.removeWhere((item) => item.id == offer.id);
    });
  }

  void _updateHistoryItem(TripOffer updatedOffer) {
    setState(() {
      final index = _history.indexWhere((item) => item.id == updatedOffer.id);
      if (index != -1) {
        _history[index] = updatedOffer;
      }
    });
  }

  void _restoreHistoryItem(TripOffer offer, int index) {
    setState(() {
      if (index >= 0 && index <= _history.length) {
        _history.insert(index, offer);
      } else {
        _history.add(offer);
      }
    });
  }

  void _clearAllHistory() {
    setState(() {
      _history.clear();
    });
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  double get _totalEarned =>
      _history.fold(0.0, (sum, item) => sum + item.offerAmount);
  double get _totalMilesLogged =>
      _history.fold(0.0, (sum, item) => sum + item.totalMiles);
  double get _totalMinutesLogged =>
      _history.fold(0.0, (sum, item) => sum + item.totalMinutes);

  double get _dailyEarned => _history
      .where((item) => _isToday(item.timestamp))
      .fold(0.0, (sum, item) => sum + item.offerAmount);
  double get _dailyMilesLogged => _history
      .where((item) => _isToday(item.timestamp))
      .fold(0.0, (sum, item) => sum + item.totalMiles);
  int get _dailyTripsCount =>
      _history.where((item) => _isToday(item.timestamp)).length;

  double get _avgPayPerMile =>
      _totalMilesLogged > 0 ? _totalEarned / _totalMilesLogged : 0.0;
  double get _avgPayPerHour =>
      _totalMinutesLogged > 0 ? (_totalEarned / _totalMinutesLogged) * 60 : 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildCalculatorTab(context),
          OfferLogScreen(
            history: _history,
            onDeleteOffer: _deleteHistoryItem,
            onRestoreOffer: _restoreHistoryItem,
            onUpdateOffer: _updateHistoryItem,
            onClearAll: _clearAllHistory,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate_rounded, color: doorDashRed),
            label: 'Calculator',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${_history.length}'),
              isLabelVisible: _history.isNotEmpty,
              backgroundColor: doorDashRed,
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge(
              label: Text('${_history.length}'),
              isLabelVisible: _history.isNotEmpty,
              backgroundColor: doorDashRed,
              child: const Icon(Icons.receipt_long_rounded, color: doorDashRed),
            ),
            label: 'Offers Log',
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatorTab(BuildContext context) {
    final theme = Theme.of(context);
    final rating = _currentOffer?.rating;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(
                color: doorDashRed,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.directions_car_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'GigWork Tracker',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          // Quick Switcher Button: Uber Driver App
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_taxi_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
            tooltip: 'Switch to Uber Driver App',
            onPressed: () => AppLauncherService.launchUberDriver(),
          ),
          // Quick Switcher Button: DoorDash App
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: doorDashRed,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.takeout_dining_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
            tooltip: 'Switch to DoorDash App',
            onPressed: () => AppLauncherService.launchDoorDash(),
          ),
          IconButton(
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            tooltip: widget.isDarkMode ? 'Light Mode' : 'Dark Mode',
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            tooltip: 'About & User Guide',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (ctx) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Offer Input Form with Active Focus & Bottom Sheet Trigger
              OfferInputForm(
                offerController: _offerController,
                milesController: _milesController,
                minutesController: _minutesController,
                activeField: _activeField,
                onFocusField: (type) {
                  _openKeypadBottomSheet(type);
                },
                onCalculate: _calculateMetrics,
                onClear: _clearInputs,
                onSave: _saveCurrentOffer,
                hasValidInput: _currentOffer != null,
              ),
              const SizedBox(height: 16),

              // Driving Session Tracker Card with Key for Auto-Start
              SessionTrackerCard(
                key: _sessionTrackerKey,
                totalEarnings: _totalEarned,
                totalMiles: _totalMilesLogged,
                dailyEarnings: _dailyEarned,
                dailyMiles: _dailyMilesLogged,
                dailyTripsCount: _dailyTripsCount,
              ),
              const SizedBox(height: 16),

              // Offer Rating Banner (if valid input)
              if (_currentOffer != null && rating != null) ...[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: rating.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: rating.color.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: rating.color.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(rating.icon, color: rating.color, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rating.label.toUpperCase(),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: rating.color,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _getRatingDescription(rating),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Metrics Grid Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Calculated Trip Metrics',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (_currentOffer == null)
                    Text(
                      'Enter data above',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: theme.colorScheme.outline,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // 2x2 Grid of Metrics Cards
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.45,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  MetricCard(
                    title: 'Pay / Mile',
                    value: _currentOffer != null
                        ? '\$${_currentOffer!.payPerMile.toStringAsFixed(2)}'
                        : '--',
                    unit: '/ mi',
                    icon: Icons.alt_route_rounded,
                    accentColor: const Color(0xFF00875A), // DoorDash Teal
                  ),
                  MetricCard(
                    title: 'Pay / Hour',
                    value: _currentOffer != null
                        ? '\$${_currentOffer!.payPerHour.toStringAsFixed(2)}'
                        : '--',
                    unit: '/ hr',
                    icon: Icons.access_time_filled_rounded,
                    accentColor: doorDashRed,
                  ),
                  MetricCard(
                    title: 'Pay / Minute',
                    value: _currentOffer != null
                        ? '\$${_currentOffer!.payPerMinute.toStringAsFixed(2)}'
                        : '--',
                    unit: '/ min',
                    icon: Icons.speed_rounded,
                    accentColor: const Color(0xFF8E24AA),
                  ),
                  MetricCard(
                    title: 'Est. Trip Speed',
                    value: _currentOffer != null
                        ? _currentOffer!.milesPerHour.toStringAsFixed(1)
                        : '--',
                    unit: 'mph',
                    icon: Icons.directions_car_filled_rounded,
                    accentColor: const Color(0xFFF57C00),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Saved Trips & Recent Activity Snippet
              if (_history.isNotEmpty) ...[
                Card(
                  color: widget.isDarkMode
                      ? const Color(0xFF242424)
                      : const Color(0xFFFFF0ED),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: doorDashRed.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.analytics_rounded,
                                  color: doorDashRed,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'SHIFT SUMMARY (${_history.length} TRIPS)',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: doorDashRed,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _currentIndex = 1;
                                });
                              },
                              child: const Text(
                                'View Full Log →',
                                style: TextStyle(
                                  color: doorDashRed,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildSummaryTile(
                              context,
                              'Total Pay',
                              '\$${_totalEarned.toStringAsFixed(2)}',
                            ),
                            _buildSummaryTile(
                              context,
                              'Total Miles',
                              '${_totalMilesLogged.toStringAsFixed(1)} mi',
                            ),
                            _buildSummaryTile(
                              context,
                              'Avg Pay/Mi',
                              '\$${_avgPayPerMile.toStringAsFixed(2)}',
                            ),
                            _buildSummaryTile(
                              context,
                              'Avg Pay/Hr',
                              '\$${_avgPayPerHour.toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Logged Offers',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _currentIndex = 1;
                        });
                      },
                      child: const Text('See All in Log',
                          style: TextStyle(color: doorDashRed)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _history.length > 3 ? 3 : _history.length,
                  itemBuilder: (ctx, index) {
                    final item = _history[index];
                    return Dismissible(
                      key: Key(item.id),
                      direction: DismissDirection.horizontal,
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: doorDashRed,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.delete_forever_rounded,
                            color: Colors.white),
                      ),
                      secondaryBackground: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: doorDashRed,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.delete_forever_rounded,
                            color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        _deleteHistoryItem(item);
                      },
                      child: TripHistoryCard(
                        offer: item,
                        onDelete: () => _deleteHistoryItem(item),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryTile(BuildContext context, String title, String value) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          title,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  String _getRatingDescription(OfferRating rating) {
    switch (rating) {
      case OfferRating.excellent:
        return 'Amazing offer! Exceeds \$1.20/mi.';
      case OfferRating.good:
        return 'Good offer! At least \$1.00/mi.';
      case OfferRating.fair:
        return 'Fair offer. Between \$0.80 - \$1.00/mi.';
      case OfferRating.poor:
        return 'Poor offer! Below \$0.80/mi (< 80% of \$1.00/mi).';
    }
  }
}
