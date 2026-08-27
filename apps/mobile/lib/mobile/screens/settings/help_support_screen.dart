import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:smart_grocery_ai/mobile/app/theme.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = [
    (
      'How do I track my order?',
      'Go to Orders in the bottom navigation, tap on any active order to see its current status and timeline.'
    ),
    (
      'Can I cancel my order?',
      'Orders can be cancelled within 5 minutes of placement. After that please contact support.'
    ),
    (
      'What payment methods are accepted?',
      'We accept UPI (Google Pay, PhonePe, Paytm), Credit/Debit cards (Visa, Mastercard, RuPay), and Cash on Delivery.'
    ),
    (
      'How does AI Diet Planner work?',
      'The AI Diet Planner analyses your dietary goals, family size and budget to suggest a personalised weekly grocery bundle.'
    ),
    (
      'Is my data secure?',
      'Yes. We use industry-standard encryption. Passwords are never stored in plain text and auth tokens are stored securely on-device.'
    ),
    (
      'How do I change my delivery address?',
      'Go to Profile → Delivery Addresses to manage saved addresses or enter a new one during checkout.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF059669), Color(0xFF047857)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                const Text('🛒', style: TextStyle(fontSize: 32)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Smart Grocery AI Support',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15)),
                      const SizedBox(height: 4),
                      Text('We\'re here to help 24/7',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13)),
                    ],
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 16),

            // Quick actions
            Row(children: [
              Expanded(
                child: _ContactBtn(
                  icon: Icons.email_outlined,
                  label: 'Email Us',
                  onTap: () => _launch(
                      'mailto:support@smartgrocery.ai'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ContactBtn(
                  icon: Icons.chat_bubble_outline,
                  label: 'Live Chat',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Chat support coming soon')),
                    );
                  },
                ),
              ),
            ]),

            const SizedBox(height: 24),

            const Text('Frequently Asked Questions',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),

            ...(_faqs.map((faq) {
              final (q, a) = faq;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: ExpansionTile(
                  title: Text(q,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  iconColor: AppTheme.primary,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          16, 0, 16, 14),
                      child: Text(a,
                          style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                              height: 1.6)),
                    ),
                  ],
                ),
              );
            })),

            const SizedBox(height: 24),
            Center(
              child: Text('Version 1.0.0 · Smart Grocery AI',
                  style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12)),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }
}

class _ContactBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ContactBtn(
      {required this.icon,
      required this.label,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.primaryLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppTheme.primary.withOpacity(0.3)),
        ),
        child: Column(children: [
          Icon(icon, color: AppTheme.primary, size: 22),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13)),
        ]),
      ),
    );
  }
}
