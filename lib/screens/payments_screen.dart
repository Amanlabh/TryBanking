import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/sample_data.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final List<Transaction> _demoTransactions = [];
  final Random _random = Random();
  int _nextMerchantIndex = 0;

  static const _p2pActions = [
    _P2PAction(
      icon: Icons.qr_code_scanner,
      label: 'Scan & Pay',
      description: 'Scan any QR code to pay instantly.',
      type: _P2PActionType.scanPay,
      primaryActionLabel: 'Scan QR',
    ),
    _P2PAction(
      icon: Icons.send,
      label: 'Send Money',
      description: 'Transfer via UPI ID or phone number.',
      type: _P2PActionType.sendMoney,
      primaryActionLabel: 'Send',
    ),
    _P2PAction(
      icon: Icons.request_page,
      label: 'Collect',
      description: 'Share your UPI handle to receive.',
      type: _P2PActionType.collect,
      primaryActionLabel: 'Request',
    ),
    _P2PAction(
      icon: Icons.groups_2,
      label: 'Split Bill',
      description: 'Share expenses with friends in seconds.',
      type: _P2PActionType.splitBill,
      primaryActionLabel: 'Split',
    ),
  ];

  List<Transaction> get _mergedTransactions => [
        ..._demoTransactions,
        ...recentTransactions,
      ];

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleAction(_P2PAction action) async {
    Transaction? tx;
    switch (action.type) {
      case _P2PActionType.scanPay:
        tx = await _openScanAndPay();
        if (tx != null) {
          _showSnack('Paid ₹${tx.amount.toStringAsFixed(2)} to ${tx.merchant}');
        }
        break;
      case _P2PActionType.sendMoney:
        tx = await _showSendMoneyFlow();
        if (tx != null) {
          _showSnack('Sent ₹${tx.amount.toStringAsFixed(2)} to ${tx.merchant}');
        }
        break;
      case _P2PActionType.collect:
        tx = await _showCollectFlow();
        if (tx != null) {
          _showSnack('Request received: ₹${tx.amount.toStringAsFixed(2)}');
        }
        break;
      case _P2PActionType.splitBill:
        tx = await _showSplitBillFlow();
        if (tx != null) {
          _showSnack('Split created for ₹${tx.amount.toStringAsFixed(2)}');
        }
        break;
    }

    final newTx = tx;
    if (newTx != null) {
      setState(() {
        _demoTransactions.insert(0, newTx);
      });
    }
  }

  Future<Transaction?> _openScanAndPay() async {
    final suggestedAmount = double.parse(((_random.nextDouble() * 1200) + 120).toStringAsFixed(2));
    final result = await Navigator.of(context).push<_ScanPaymentResult>(
      MaterialPageRoute(
        builder: (_) => _ScanAndPayScreen(
          initialSuggestedAmount: suggestedAmount,
        ),
      ),
    );
    if (result == null) {
      return null;
    }
    return _createTransactionFromScan(result.merchant, result.amount);
  }

  Transaction _createTransactionFromScan(String merchant, double amount) {
    final template = _scanMerchants.firstWhere(
      (entry) => entry.name.toLowerCase() == merchant.toLowerCase(),
      orElse: () {
        final fallback = _scanMerchants[_nextMerchantIndex % _scanMerchants.length];
        _nextMerchantIndex++;
        return fallback;
      },
    );

    return Transaction(
      merchant: merchant,
      category: 'QR Payment',
      amount: double.parse(amount.toStringAsFixed(2)),
      isDebit: true,
      timestampLabel: _timestampLabel(context),
      icon: template.icon,
      color: template.color,
    );
  }

  Future<Transaction?> _showSendMoneyFlow() async {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    return showModalBottomSheet<Transaction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (modalContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(modalContext).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Send money',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'UPI ID or contact',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a contact or UPI ID';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '₹ ',
                  ),
                  validator: (value) {
                    final amount = double.tryParse(value ?? '');
                    if (amount == null || amount <= 0) {
                      return 'Enter a valid amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }
                    final amount = double.parse(amountController.text);
                    final merchant = nameController.text.trim();
                    final tx = Transaction(
                      merchant: merchant,
                      category: 'P2P Transfer',
                      amount: double.parse(amount.toStringAsFixed(2)),
                      isDebit: true,
                      timestampLabel: _timestampLabel(context),
                      icon: Icons.person,
                      color: Theme.of(context).colorScheme.primary,
                    );
                    Navigator.of(modalContext).pop(tx);
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Send securely'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<Transaction?> _showCollectFlow() async {
    final amountController = TextEditingController();
    final messageController = TextEditingController(text: 'Requesting a quick payment via TryBanking');

    return showModalBottomSheet<Transaction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (modalContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(modalContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Collect payment',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _UpiIdTile(upiId: 'aman@trybank'),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Requested amount',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: messageController,
                decoration: const InputDecoration(
                  labelText: 'Message',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  final amount = double.tryParse(amountController.text);
                  if (amount == null || amount <= 0) {
                    _showSnack('Enter a valid amount to request');
                    return;
                  }
                  final tx = Transaction(
                    merchant: 'UPI Collect',
                    category: 'Incoming',
                    amount: double.parse(amount.toStringAsFixed(2)),
                    isDebit: false,
                    timestampLabel: _timestampLabel(context),
                    icon: Icons.request_page,
                    color: Theme.of(context).colorScheme.tertiary,
                  );
                  Navigator.of(modalContext).pop(tx);
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text('Send request'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<Transaction?> _showSplitBillFlow() async {
    final groupController = TextEditingController();
    final amountController = TextEditingController();
    int members = 2;

    return showModalBottomSheet<Transaction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final parsedAmount = double.tryParse(amountController.text);
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(modalContext).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Split a bill',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: groupController,
                    decoration: const InputDecoration(
                      labelText: 'Bill name',
                      hintText: 'Dinner at Slice',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Total amount',
                      prefixText: '₹ ',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('People splitting'),
                      const Spacer(),
                      IconButton(
                        onPressed: members > 2
                            ? () => setSheetState(() => members--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        members.toString(),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        onPressed: () => setSheetState(() => members++),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (parsedAmount != null && parsedAmount > 0)
                    Text(
                      'Each pays ₹${(parsedAmount / members).toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () {
                      final amount = double.tryParse(amountController.text);
                      if (amount == null || amount <= 0) {
                        _showSnack('Enter a valid bill amount');
                        return;
                      }
                      final name = groupController.text.trim().isEmpty
                          ? 'Group split'
                          : groupController.text.trim();
                      final tx = Transaction(
                        merchant: 'Split · $name',
                        category: 'Shared expense',
                        amount: double.parse(amount.toStringAsFixed(2)),
                        isDebit: true,
                        timestampLabel: _timestampLabel(context),
                        icon: Icons.groups_2,
                        color: Theme.of(context).colorScheme.secondary,
                      );
                      Navigator.of(modalContext).pop(tx);
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('Create split'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _timestampLabel(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final timeOfDay = TimeOfDay.now();
    final formattedTime = localizations.formatTimeOfDay(timeOfDay);
    return 'Today · $formattedTime';
  }

  void _shareUpiId() {
    _showSnack('UPI ID copied: aman@trybank');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final topTransactions = _mergedTransactions.take(3).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withOpacity(0.18),
                    blurRadius: 22,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'UPI Balance',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹${walletSummary.balance.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.alternate_email, color: Colors.white),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your UPI ID',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'aman@trybank',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _shareUpiId,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Share'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Quick transfers',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final action in _p2pActions)
                  _P2PActionTile(
                    action: action,
                    onTap: () => _handleAction(action),
                  ),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Favourite contacts',
                  style: theme.textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () => _showSnack('Manage favourites coming soon'),
                  child: const Text('Manage'),
                ),
              ],
            ),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final contact = favouriteContacts[index];
                  return Column(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: contact.accentColor.withOpacity(0.18),
                        child: Text(
                          contact.initials,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: contact.accentColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        contact.name,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 18),
                itemCount: favouriteContacts.length,
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'Recent UPI activity',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              color: colorScheme.surface,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(
                  children: [
                    for (final tx in topTransactions) ...[
                      ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        leading: CircleAvatar(
                          radius: 22,
                          backgroundColor: tx.color.withOpacity(0.18),
                          child: Icon(tx.icon, color: tx.color),
                        ),
                        title: Text(
                          tx.merchant,
                          style: theme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          tx.timestampLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: Text(
                          '${tx.isDebit ? '-' : '+'}₹${tx.amount.toStringAsFixed(2)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: tx.isDebit
                                ? theme.colorScheme.error
                                : theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      if (tx != topTransactions.last)
                        Divider(
                          height: 1,
                          color: theme.dividerColor.withOpacity(0.3),
                        ),
                    ],
                    if (_demoTransactions.length > 3)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          '+${_demoTransactions.length - 3} demo payments today',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountSummaryTile extends StatelessWidget {
  const _AmountSummaryTile({
    required this.title,
    required this.amount,
    this.subtitle,
  });

  final String title;
  final double amount;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _UpiIdTile extends StatelessWidget {
  const _UpiIdTile({required this.upiId});

  final String upiId;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Copied $upiId')),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.alternate_email),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your UPI ID',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(upiId),
                ],
              ),
            ),
            const Icon(Icons.copy, size: 18),
          ],
        ),
      ),
    );
  }
}

class _P2PAction {
  const _P2PAction({
    required this.icon,
    required this.label,
    required this.description,
    required this.type,
    this.primaryActionLabel = 'Proceed',
  });

  final IconData icon;
  final String label;
  final String description;
  final _P2PActionType type;
  final String primaryActionLabel;
}

class _P2PActionTile extends StatelessWidget {
  const _P2PActionTile({
    required this.action,
    required this.onTap,
  });

  final _P2PAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: colorScheme.primary.withOpacity(0.12),
            child: Icon(action.icon, color: colorScheme.primary),
          ),
          const SizedBox(height: 12),
          Text(
            action.label,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            action.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onTap,
            child: Text(action.primaryActionLabel),
          ),
        ],
      ),
    );
  }
}

enum _P2PActionType { scanPay, sendMoney, collect, splitBill }

class _MerchantTemplate {
  const _MerchantTemplate({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final IconData icon;
  final Color color;
}

const _scanMerchants = <_MerchantTemplate>[
  _MerchantTemplate(
    name: 'Blue Bottle Cafe',
    icon: Icons.local_cafe,
    color: Color(0xFFF97316),
  ),
  _MerchantTemplate(
    name: 'Metro Mart',
    icon: Icons.storefront,
    color: Color(0xFF2563EB),
  ),
  _MerchantTemplate(
    name: 'Slice Arcade',
    icon: Icons.sports_esports,
    color: Color(0xFF10B981),
  ),
  _MerchantTemplate(
    name: 'Indie Bookshop',
    icon: Icons.menu_book,
    color: Color(0xFF9333EA),
  ),
  _MerchantTemplate(
    name: 'Fresh Farm Organics',
    icon: Icons.local_grocery_store,
    color: Color(0xFFEF4444),
  ),
];

class _ScanAndPayScreen extends StatefulWidget {
  const _ScanAndPayScreen({
    required this.initialSuggestedAmount,
  });

  final double initialSuggestedAmount;

  @override
  State<_ScanAndPayScreen> createState() => _ScanAndPayScreenState();
}

class _ScanAndPayScreenState extends State<_ScanAndPayScreen> {
  final MobileScannerController _controller =
      MobileScannerController(returnImage: false, facing: CameraFacing.back);
  bool _isProcessing = false;
  bool _torchEnabled = false;
  bool _usingFrontCamera = false;
  String? _statusMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcodes = capture.barcodes;
    Barcode? barcode;
    for (final code in barcodes) {
      final value = code.rawValue;
      if (value != null && value.isNotEmpty) {
        barcode = code;
        break;
      }
    }
    barcode ??= barcodes.isNotEmpty ? barcodes.first : null;
    final rawValue = barcode?.rawValue;
    if (rawValue == null || rawValue.isEmpty) {
      setState(() => _statusMessage = 'Could not read QR. Hold steady and try again.');
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Processing payment details...';
    });

    final parsed = _ScanParseResult.fromRawValue(rawValue);
    final merchant = parsed.merchant?.trim().isNotEmpty == true
        ? parsed.merchant!.trim()
        : 'QR Merchant';

    double? amount = parsed.amount;
    if (amount == null) {
      amount = await _askForAmount(merchant, widget.initialSuggestedAmount);
      if (amount == null) {
        if (mounted) {
          setState(() {
            _isProcessing = false;
            _statusMessage = 'Amount needed to continue. Please try again.';
          });
        }
        return;
      }
    }

    final confirmed = await _confirmPayment(merchant, amount);
    if (!mounted) return;

    if (confirmed) {
      Navigator.of(context).pop(
        _ScanPaymentResult(merchant: merchant, amount: amount),
      );
    } else {
      setState(() {
        _isProcessing = false;
        _statusMessage = 'Scan cancelled. Align the QR in frame to retry.';
      });
    }
  }

  Future<double?> _askForAmount(String merchant, double suggestion) async {
    final amountController =
        TextEditingController(text: suggestion.toStringAsFixed(2));
    final formKey = GlobalKey<FormState>();
    return showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (bottomContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 16,
            bottom: MediaQuery.of(bottomContext).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enter amount for $merchant',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '₹ ',
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a valid amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      final parsed = double.parse(amountController.text);
                      Navigator.of(bottomContext).pop(parsed);
                    }
                  },
                  style:
                      FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool> _confirmPayment(String merchant, double amount) async {
    return (await showModalBottomSheet<bool>(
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          merchant,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      CircleAvatar(
                        radius: 24,
                        backgroundColor:
                            Theme.of(context).colorScheme.primary.withOpacity(0.12),
                        child: Icon(Icons.qr_code, color: Theme.of(context).colorScheme.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _AmountSummaryTile(
                    title: 'Amount to pay',
                    amount: amount,
                    subtitle: 'Scan & Pay',
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => Navigator.of(bottomContext).pop(true),
                    style:
                        FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    child: const Text('Pay securely'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.of(bottomContext).pop(false),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            );
          },
        )) ??
        false;
  }

  Future<void> _enterManualPayment() async {
    final merchantController = TextEditingController();
    final amountController =
        TextEditingController(text: widget.initialSuggestedAmount.toStringAsFixed(2));
    final formKey = GlobalKey<FormState>();
    final result = await showModalBottomSheet<_ScanPaymentResult>(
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
                  'Manual payment',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: merchantController,
                  decoration: const InputDecoration(
                    labelText: 'Merchant name',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter merchant name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '₹ ',
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a valid amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.of(bottomContext).pop(
                        _ScanPaymentResult(
                          merchant: merchantController.text.trim(),
                          amount: double.parse(amountController.text),
                        ),
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Create payment'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || result == null) return;
    Navigator.of(context).pop(result);
  }

  Future<void> _toggleTorch() async {
    await _controller.toggleTorch();
    if (!mounted) return;
    setState(() => _torchEnabled = !_torchEnabled);
  }

  Future<void> _switchCamera() async {
    await _controller.switchCamera();
    if (!mounted) return;
    setState(() => _usingFrontCamera = !_usingFrontCamera);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan & Pay'),
        actions: [
          IconButton(
            tooltip: _torchEnabled ? 'Turn off torch' : 'Turn on torch',
            onPressed: _toggleTorch,
            icon: Icon(
              _torchEnabled ? Icons.flash_on : Icons.flash_off,
              color: theme.colorScheme.primary,
            ),
          ),
          IconButton(
            tooltip: 'Switch camera',
            onPressed: _switchCamera,
            icon: Icon(
              _usingFrontCamera ? Icons.camera_rear : Icons.camera_front,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _controller,
              fit: BoxFit.cover,
              onDetect: _onDetect,
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.6),
                      Colors.transparent,
                      Colors.black.withOpacity(0.6),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: theme.colorScheme.primary.withOpacity(0.9),
                  width: 3,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 48,
            left: 24,
            right: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Align QR within the frame',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _statusMessage ??
                      'We will auto-detect the UPI QR and pre-fill merchant details.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _enterManualPayment,
        icon: const Icon(Icons.edit_note),
        label: const Text('Enter manually'),
      ),
    );
  }
}

class _ScanPaymentResult {
  const _ScanPaymentResult({
    required this.merchant,
    required this.amount,
  });

  final String merchant;
  final double amount;
}

class _ScanParseResult {
  const _ScanParseResult({
    this.merchant,
    this.amount,
  });

  final String? merchant;
  final double? amount;

  factory _ScanParseResult.fromRawValue(String raw) {
    try {
      final uri = Uri.parse(raw);
      if (uri.scheme.toLowerCase() == 'upi' && uri.host.toLowerCase() == 'pay') {
        final merchant = uri.queryParameters['pn'] ?? uri.queryParameters['pa'];
        final amountParam = uri.queryParameters['am'];
        final amount = amountParam != null ? double.tryParse(amountParam) : null;
        return _ScanParseResult(merchant: merchant, amount: amount);
      }
    } catch (_) {
      // Ignore parsing errors; fall back to raw text.
    }
    return _ScanParseResult(merchant: raw);
  }
}
