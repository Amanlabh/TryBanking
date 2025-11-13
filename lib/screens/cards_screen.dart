import 'package:flutter/material.dart';

import '../data/sample_data.dart';

class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  bool _isCardFrozen = false;
  bool _internationalEnabled = false;
  double? _dailyLimit;

  void _toggleFreeze(bool value) {
    setState(() => _isCardFrozen = value);
    final message = value
        ? 'Card frozen. Tap again to unfreeze whenever needed.'
        : 'Card is active again. You can resume spending.';
    _showSnack(message);
  }

  void _toggleInternational(bool value) {
    setState(() => _internationalEnabled = value);
    final message = value
        ? 'International usage enabled for your card.'
        : 'International usage turned off for safety.';
    _showSnack(message);
  }

  Future<void> _handleSetLimit() async {
    final controller = TextEditingController(
      text: _dailyLimit?.toStringAsFixed(0) ?? '',
    );

    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Set spend limit'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Daily spend limit',
              prefixText: '₹ ',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = double.tryParse(controller.text);
                if (value == null || value <= 0) {
                  _showSnack('Enter a valid amount');
                  return;
                }
                Navigator.of(dialogContext).pop(value);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() => _dailyLimit = result);
    _showSnack('Daily limit set to ₹${result.toStringAsFixed(0)}');
  }

  Future<void> _handleViewCvv() async {
    final cvv = _generateMaskedCvv();
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Secure CVV reveal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Here's your dynamic CVV",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    cvv,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          letterSpacing: 4,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.visibility_outlined),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'CVV resets every 30 seconds for extra safety.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  String _generateMaskedCvv() {
    final now = DateTime.now();
    final seed = '${now.minute}${now.second}'.padLeft(4, '0');
    return seed.substring(seed.length - 3);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: PageController(viewportFraction: 0.85),
                itemCount: storedCards.length,
                itemBuilder: (context, index) {
                  final card = storedCards[index];
                  return Transform.translate(
                    offset: Offset(index == 0 ? 0 : 6, 0),
                    child: Container(
                      margin: const EdgeInsets.only(right: 16),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            card.gradientStart,
                            card.gradientEnd,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: card.gradientEnd.withOpacity(0.24),
                            blurRadius: 24,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                card.label,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  card.type,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            card.cardNumber,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              letterSpacing: 2,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CARD HOLDER',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.white70,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    card.cardHolder,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'VALID THRU',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.white70,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    card.validThru,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Controls & limits',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                children: [
                  _CardControlRow(
                    icon: Icons.lock_outline,
                    title: 'Freeze card',
                    subtitle: _isCardFrozen
                        ? 'Card is frozen. Toggle to resume transactions.'
                        : 'Temporarily disable all transactions.',
                    switchValue: _isCardFrozen,
                    onSwitchChanged: _toggleFreeze,
                  ),
                  const Divider(height: 24),
                  _CardControlRow(
                    icon: Icons.shield_outlined,
                    title: 'Enable international usage',
                    subtitle: _internationalEnabled
                        ? 'International payments are active.'
                        : 'Use your card abroad with one tap.',
                    switchValue: _internationalEnabled,
                    onSwitchChanged: _toggleInternational,
                  ),
                  const Divider(height: 24),
                  _CardControlRow(
                    icon: Icons.trending_up,
                    title: 'Set spend limit',
                    subtitle: _dailyLimit != null
                        ? 'Current daily limit ₹${_dailyLimit!.toStringAsFixed(0)}'
                        : 'Control daily or monthly card limits.',
                    onTap: _handleSetLimit,
                  ),
                  const Divider(height: 24),
                  _CardControlRow(
                    icon: Icons.password,
                    title: 'View CVV securely',
                    subtitle: 'Authenticate to reveal card CVV.',
                    onTap: _handleViewCvv,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Recent card usage',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Column(
              children: [
                if (_isCardFrozen)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: colorScheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Card is frozen. New transactions will be blocked until you unfreeze.',
                            style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.primary,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final tx in recentTransactions.take(4))
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: tx.color.withOpacity(0.16),
                          child: Icon(tx.icon, color: tx.color),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.merchant,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tx.timestampLabel,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${tx.isDebit ? '-' : '+'}₹${tx.amount.toStringAsFixed(2)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: tx.isDebit
                                ? colorScheme.error
                                : colorScheme.primary,
                          ),
                        ),
                      ],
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

class _CardControlRow extends StatelessWidget {
  const _CardControlRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.switchValue,
    this.onSwitchChanged,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  final VoidCallback? onTap;

  bool get _isSwitch => switchValue != null && onSwitchChanged != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final content = Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
          child: Icon(icon, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ],
    );

    if (_isSwitch) {
      return Row(
        children: [
          Expanded(child: content),
          Switch(
            value: switchValue!,
            onChanged: onSwitchChanged,
          ),
        ],
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: content,
      ),
    );
  }
}
