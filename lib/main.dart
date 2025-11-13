import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import 'screens/bills_screen.dart';
import 'screens/cards_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/payments_screen.dart';
import 'screens/rewards_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TryBankingApp());
}

class TryBankingApp extends StatelessWidget {
  const TryBankingApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF4C3BCF),
      brightness: Brightness.light,
    );
    const scaffoldBackground = Color(0xFFF5F6FA);
    final colorScheme = baseScheme.copyWith(
      surface: Colors.white,
    );

    return MaterialApp(
      title: 'TryBanking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: scaffoldBackground,
        appBarTheme: AppBarTheme(
          backgroundColor: scaffoldBackground,
          foregroundColor: colorScheme.onSurface,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(fontWeight: FontWeight.w700),
          titleLarge: TextStyle(fontWeight: FontWeight.w700),
          titleMedium: TextStyle(fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(fontWeight: FontWeight.w500),
        ),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: colorScheme.primary.withOpacity(0.12),
          backgroundColor: scaffoldBackground,
          elevation: 0,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w600
                  : FontWeight.w500,
            ),
          ),
        ),
        cardTheme: CardTheme(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  static const String _defaultPin = '4269';

  final LocalAuthentication _localAuth = LocalAuthentication();
  final TextEditingController _pinController = TextEditingController();

  bool _authenticated = false;
  bool _biometricAvailable = false;
  bool _checkingBiometric = true;
  String? _statusMessage;
  String _storedPin = _defaultPin;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    bool available = false;
    try {
      available = await _localAuth.canCheckBiometrics;
      if (!available) {
        available = await _localAuth.isDeviceSupported();
      }
    } on PlatformException {
      available = false;
    }
    if (!mounted) return;
    setState(() {
      _biometricAvailable = available;
      _checkingBiometric = false;
    });
  }

  Future<void> _authenticateBiometric() async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Use Face ID or fingerprint to unlock TryBanking',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (!mounted) return;
      if (authenticated) {
        setState(() {
          _authenticated = true;
          _statusMessage = null;
        });
      } else {
        setState(() {
          _statusMessage = 'Biometric authentication cancelled.';
        });
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = e.message ?? 'Biometric authentication unavailable.';
      });
    }
  }

  void _unlockWithPin() {
    final entered = _pinController.text.trim();
    if (entered.isEmpty) {
      setState(() {
        _statusMessage = 'Enter your TryBank PIN to continue.';
      });
      return;
    }
    if (entered == _storedPin) {
      setState(() {
        _authenticated = true;
        _statusMessage = null;
      });
      _pinController.clear();
    } else {
      setState(() {
        _statusMessage = 'Incorrect TryBank PIN. Please try again.';
      });
    }
  }

  Future<void> _setPin() async {
    final newPinController = TextEditingController(text: _storedPin);
    final confirmPinController = TextEditingController(text: _storedPin);
    final formKey = GlobalKey<FormState>();

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (bottomContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(bottomContext).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Set TryBank PIN',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: newPinController,
                  decoration: const InputDecoration(
                    labelText: 'New PIN (4-6 digits)',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a PIN';
                    }
                    if (!RegExp(r'^\d{4,6}$').hasMatch(value)) {
                      return 'Use 4-6 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: confirmPinController,
                  decoration: const InputDecoration(
                    labelText: 'Confirm PIN',
                    prefixIcon: Icon(Icons.lock_reset_outlined),
                  ),
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value != newPinController.text) {
                      return 'PINs do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.of(bottomContext).pop(newPinController.text.trim());
                    }
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Save PIN'),
                ),
              ],
            ),
          ),
        );
      },
    );

    newPinController.dispose();
    confirmPinController.dispose();

    if (!mounted) return;
    if (result != null && result.isNotEmpty) {
      setState(() {
        _storedPin = result;
        _statusMessage = 'TryBank PIN updated successfully.';
      });
    }
  }

  void _lockApp() {
    setState(() {
      _authenticated = false;
      _statusMessage = null;
    });
    _pinController.clear();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_authenticated) {
      return HomeShell(onRequestLock: _lockApp);
    }

    final theme = Theme.of(context);
    final hintText = _storedPin == _defaultPin
        ? 'Default TryBank PIN: $_defaultPin'
        : 'Custom TryBank PIN active. Tap below to update.';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Text(
                'Welcome back',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Unlock TryBanking',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Enter your TryBank PIN or authenticate with biometrics to access your account overview.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                hintText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _pinController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                obscureText: true,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'TryBank PIN',
                  prefixIcon: Icon(Icons.lock_outline),
                  counterText: '',
                ),
                onSubmitted: (_) => _unlockWithPin(),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _unlockWithPin,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text('Unlock with PIN'),
              ),
              const SizedBox(height: 12),
              if (_checkingBiometric)
                OutlinedButton.icon(
                  onPressed: null,
                  icon: const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  ),
                  label: const Text('Checking biometrics...'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                )
              else if (_biometricAvailable)
                OutlinedButton.icon(
                  onPressed: _authenticateBiometric,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Use fingerprint / Face ID'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                )
              else
                OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.phonelink_lock),
                  label: const Text('Biometric unlock unavailable'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _setPin,
                child: const Text('Set or change TryBank PIN'),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _statusMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 48),
              Text(
                'Tip: Update your PIN on a trusted device and keep it confidential.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.onRequestLock,
  });

  final VoidCallback onRequestLock;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  bool _notificationsEnabled = true;
  bool _weeklyInsights = true;
  bool _privacyLock = false;

  static const _titles = [
    'Overview',
    'Payments',
    'Bills & Recharges',
    'Cards',
    'Rewards Hub',
  ];

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.send_outlined),
      selectedIcon: Icon(Icons.send),
      label: 'Payments',
    ),
    NavigationDestination(
      icon: Icon(Icons.receipt_long_outlined),
      selectedIcon: Icon(Icons.receipt_long),
      label: 'Bills',
    ),
    NavigationDestination(
      icon: Icon(Icons.credit_card_outlined),
      selectedIcon: Icon(Icons.credit_card),
      label: 'Cards',
    ),
    NavigationDestination(
      icon: Icon(Icons.emoji_events_outlined),
      selectedIcon: Icon(Icons.emoji_events),
      label: 'Rewards',
    ),
  ];

  final _screens = const [
    DashboardScreen(),
    PaymentsScreen(),
    BillsScreen(),
    CardsScreen(),
    RewardsScreen(),
  ];

  void _showGlobalSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openProfileSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colorScheme = theme.colorScheme;
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 12,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colorScheme.primary.withOpacity(0.12),
                    child: Text(
                      'AK',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Aman Kumar',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'aman.kumar@trybanking',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _showGlobalSnack('Edit profile coming soon');
                    },
                    child: const Text('Edit'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Preferences',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                value: _notificationsEnabled,
                title: const Text('Account alerts'),
                subtitle: const Text('Get notified for spends, dues & rewards'),
                onChanged: (value) {
                  setState(() => _notificationsEnabled = value);
                  _showGlobalSnack(
                    value ? 'Notifications enabled' : 'Notifications muted',
                  );
                },
              ),
              SwitchListTile.adaptive(
                value: _weeklyInsights,
                title: const Text('Weekly insights digest'),
                subtitle: const Text('Email a bite-sized summary every Monday'),
                onChanged: (value) {
                  setState(() => _weeklyInsights = value);
                  _showGlobalSnack(
                    value ? 'Weekly digest on the way' : 'Digest paused',
                  );
                },
              ),
              SwitchListTile.adaptive(
                value: _privacyLock,
                title: const Text('Quick app lock'),
                subtitle: const Text('Require Face ID when reopening the app'),
                onChanged: (value) {
                  setState(() => _privacyLock = value);
                  _showGlobalSnack(
                    value ? 'Face ID enabled for TryBanking' : 'Face ID turned off',
                  );
                  if (value) {
                    Navigator.of(sheetContext).pop();
                    widget.onRequestLock();
                  }
                },
              ),
              const SizedBox(height: 16),
              Text(
                'More settings',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _ProfileActionTile(
                icon: Icons.person_outline,
                title: 'Personal details',
                subtitle: 'PAN, communication address, nominees',
                onTap: () => _showGlobalSnack('Personal details screen coming soon'),
              ),
              _ProfileActionTile(
                icon: Icons.credit_card,
                title: 'Cards & limits',
                subtitle: 'Manage spending controls, set limits, freeze cards',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  setState(() => _currentIndex = 3);
                },
              ),
              _ProfileActionTile(
                icon: Icons.safety_check_outlined,
                title: 'Security & privacy',
                subtitle: 'UPI PIN, devices, biometric login',
                onTap: () => _showGlobalSnack('Security center launching soon'),
              ),
              _ProfileActionTile(
                icon: Icons.help_center_outlined,
                title: 'Get help',
                subtitle: 'Raise a ticket or chat with support',
                onTap: () => _showGlobalSnack('Support chat is coming soon'),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _showGlobalSnack('Switch profile feature on roadmap'),
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Switch to business profile'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  widget.onRequestLock();
                },
                icon: const Icon(Icons.lock_person_outlined),
                label: const Text('Lock TryBanking now'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            onPressed: () => _showGlobalSnack('You are all caught up!'),
            icon: Icon(
              Icons.notifications_outlined,
              color: theme.colorScheme.primary,
            ),
            tooltip: 'Notifications',
          ),
          IconButton(
            onPressed: _openProfileSheet,
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
              child: const Text(
                'AK',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            tooltip: 'Profile',
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: _destinations,
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  const _ProfileActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
        child: Icon(icon, color: theme.colorScheme.primary),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleMedium,
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      onTap: onTap,
    );
  }
}
