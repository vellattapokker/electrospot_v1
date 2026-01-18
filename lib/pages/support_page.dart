import 'package:flutter/material.dart';
import '../config/theme.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Contact Options
          _buildContactCard(
            icon: Icons.phone,
            title: 'Call Us',
            subtitle: '+1 (800) 123-4567',
            color: Colors.blue,
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildContactCard(
            icon: Icons.email,
            title: 'Email Us',
            subtitle: 'support@electrospot.com',
            color: Colors.orange,
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildContactCard(
            icon: Icons.chat,
            title: 'Live Chat',
            subtitle: 'Chat with our support team',
            color: Colors.green,
            onTap: () {},
          ),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Frequently Asked Questions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          // FAQ Items
          _buildFaqItem(
            question: 'How do I start a charging session?',
            answer:
                'Simply select a charging station from the map, ensure it\'s available, and tap "Start Charging". You can also use your RFID card to start charging.',
          ),
          _buildFaqItem(
            question: 'What payment methods are accepted?',
            answer:
                'We accept all major credit cards, debit cards, and mobile payment methods like Apple Pay and Google Pay.',
          ),
          _buildFaqItem(
            question: 'How do I report a faulty charging station?',
            answer:
                'You can report issues by tapping the "Report Issue" button on the station details page or by contacting our support team directly.',
          ),
          _buildFaqItem(
            question: 'Can I reserve a charging station?',
            answer:
                'Yes! You can reserve a charging station up to 24 hours in advance through the app.',
          ),
          _buildFaqItem(
            question: 'What if I have an emergency during charging?',
            answer:
                'For emergencies, please call our 24/7 emergency hotline at +1 (800) 123-4567 or use the emergency button in the app.',
          ),
          const SizedBox(height: 24),
          // Help Center Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.help_center),
              label: const Text('Visit Help Center'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqItem({required String question, required String answer}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              answer,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
