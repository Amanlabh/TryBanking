import 'package:flutter/material.dart';

class WalletSummary {
  const WalletSummary({
    required this.balance,
    required this.availableCredit,
    required this.savings,
    required this.rewardsBalance,
  });

  final double balance;
  final double availableCredit;
  final double savings;
  final int rewardsBalance;
}

class QuickAction {
  const QuickAction({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}

class Transaction {
  const Transaction({
    required this.merchant,
    required this.category,
    required this.amount,
    required this.isDebit,
    required this.timestampLabel,
    required this.icon,
    required this.color,
  });

  final String merchant;
  final String category;
  final double amount;
  final bool isDebit;
  final String timestampLabel;
  final IconData icon;
  final Color color;
}

class Contact {
  const Contact({
    required this.name,
    required this.upiId,
    required this.initials,
    required this.accentColor,
  });

  final String name;
  final String upiId;
  final String initials;
  final Color accentColor;
}

class Bill {
  const Bill({
    required this.vendor,
    required this.reference,
    required this.amountDue,
    required this.dueLabel,
    required this.icon,
    required this.color,
  });

  final String vendor;
  final String reference;
  final double amountDue;
  final String dueLabel;
  final IconData icon;
  final Color color;
}

class BankCard {
  const BankCard({
    required this.label,
    required this.cardNumber,
    required this.type,
    required this.gradientStart,
    required this.gradientEnd,
    required this.validThru,
    required this.cardHolder,
  });

  final String label;
  final String cardNumber;
  final String type;
  final Color gradientStart;
  final Color gradientEnd;
  final String validThru;
  final String cardHolder;
}

class Reward {
  const Reward({
    required this.title,
    required this.description,
    required this.pointsRequired,
    required this.icon,
    required this.color,
  });

  final String title;
  final String description;
  final int pointsRequired;
  final IconData icon;
  final Color color;
}

const walletSummary = WalletSummary(
  balance: 48250.75,
  availableCredit: 175000,
  savings: 92500.33,
  rewardsBalance: 18450,
);

const quickActions = <QuickAction>[
  QuickAction(icon: Icons.qr_code_scanner, label: 'Scan & Pay'),
  QuickAction(icon: Icons.account_balance, label: 'Add Money'),
  QuickAction(icon: Icons.history, label: 'History'),
  QuickAction(icon: Icons.auto_graph, label: 'Insights'),
  QuickAction(icon: Icons.receipt_long, label: 'Bill Split'),
  QuickAction(icon: Icons.shield, label: 'Insurance'),
];

const recentTransactions = <Transaction>[
  Transaction(
    merchant: 'Zara',
    category: 'Shopping',
    amount: 2599.00,
    isDebit: true,
    timestampLabel: 'Today · 11:42 AM',
    icon: Icons.shopping_bag,
    color: Color(0xFF6055FF),
  ),
  Transaction(
    merchant: 'Salary',
    category: 'Credit',
    amount: 85000.00,
    isDebit: false,
    timestampLabel: 'Yesterday · 09:00 AM',
    icon: Icons.trending_up,
    color: Color(0xFF0AA14F),
  ),
  Transaction(
    merchant: 'Swiggy',
    category: 'Food',
    amount: 749.00,
    isDebit: true,
    timestampLabel: 'Yesterday · 07:36 PM',
    icon: Icons.fastfood,
    color: Color(0xFFF97316),
  ),
  Transaction(
    merchant: 'Netflix',
    category: 'Subscription',
    amount: 499.00,
    isDebit: true,
    timestampLabel: 'Nov 10 · 10:15 PM',
    icon: Icons.movie,
    color: Color(0xFFDC2626),
  ),
];

const favouriteContacts = <Contact>[
  Contact(
    name: 'Aman Kumar',
    upiId: 'aman@trybank',
    initials: 'AK',
    accentColor: Color(0xFF6055FF),
  ),
  Contact(
    name: 'Riya Patel',
    upiId: 'riya@trybank',
    initials: 'RP',
    accentColor: Color(0xFFE91E63),
  ),
  Contact(
    name: 'Mohit Singh',
    upiId: 'mohit@trybank',
    initials: 'MS',
    accentColor: Color(0xFF0AA14F),
  ),
  Contact(
    name: 'Priya Verma',
    upiId: 'priya@trybank',
    initials: 'PV',
    accentColor: Color(0xFFFB8C00),
  ),
];

const upcomingBills = <Bill>[
  Bill(
    vendor: 'Electricity',
    reference: 'DL Power - 2391023',
    amountDue: 1840.00,
    dueLabel: 'Due in 2 days',
    icon: Icons.flash_on,
    color: Color(0xFFF59E0B),
  ),
  Bill(
    vendor: 'Fiber Internet',
    reference: 'Airtel Xstream',
    amountDue: 1099.00,
    dueLabel: 'Due in 5 days',
    icon: Icons.wifi,
    color: Color(0xFF2563EB),
  ),
  Bill(
    vendor: 'Mobile Postpaid',
    reference: 'TryBank Family Plan',
    amountDue: 1299.00,
    dueLabel: 'Auto-pay on 25 Nov',
    icon: Icons.smartphone,
    color: Color(0xFF7C3AED),
  ),
];

const storedCards = <BankCard>[
  BankCard(
    label: 'TryBank Metal',
    cardNumber: '5234 56•• ••78 9012',
    type: 'Visa Infinite',
    gradientStart: Color(0xFF17153B),
    gradientEnd: Color(0xFF2E236C),
    validThru: '12/29',
    cardHolder: 'Aman Kumar',
  ),
  BankCard(
    label: 'Travel Edge',
    cardNumber: '4123 45•• ••89 1234',
    type: 'Mastercard World',
    gradientStart: Color(0xFF0F172A),
    gradientEnd: Color(0xFF1D4ED8),
    validThru: '05/28',
    cardHolder: 'Aman Kumar',
  ),
];

const availableRewards = <Reward>[
  Reward(
    title: 'Cashback Boost',
    description: 'Get 5% extra cashback on fashion for 30 days.',
    pointsRequired: 4500,
    icon: Icons.local_offer,
    color: Color(0xFF8B5CF6),
  ),
  Reward(
    title: 'Airport Lounge Access',
    description: 'Complimentary lounge visits for your next 3 trips.',
    pointsRequired: 6200,
    icon: Icons.flight_takeoff,
    color: Color(0xFF14B8A6),
  ),
  Reward(
    title: 'Foodie Pack',
    description: 'Flat ₹250 off on partner restaurants every weekend.',
    pointsRequired: 3800,
    icon: Icons.restaurant_menu,
    color: Color(0xFFF97316),
  ),
  Reward(
    title: 'Fuel Saver',
    description: 'Save 3% on fuel spends up to ₹500/month.',
    pointsRequired: 2100,
    icon: Icons.local_gas_station,
    color: Color(0xFFEF4444),
  ),
];
