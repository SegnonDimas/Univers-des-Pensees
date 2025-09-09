import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/app_colors.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  Future<void> _launchUrl(String url, BuildContext context) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showErrorSnackBar('Impossible d\'ouvrir le lien', context);
      }
    } catch (e) {
      _showErrorSnackBar('Erreur lors de l\'ouverture du lien', context);
    }
  }

  void _showErrorSnackBar(String message, BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  Future<void> _sendEmail(BuildContext context) async {
    final emailUri = Uri(
      scheme: 'mailto',
      path: 'codeurplus10@gmail.com',
      query: 'subject=Contact depuis l\'application Pensées Inspirantes',
    );
    await _launchUrl(emailUri.toString(), context);
  }

  Future<void> _makePhoneCall(BuildContext context) async {
    await _launchUrl('tel:+2290161344639', context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Message d'introduction
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.1),
                    AppColors.primaryLight.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.contact_support,
                    color: AppColors.primary,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nous Contacter',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.getTextPrimaryColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Une question, une suggestion ou un problème ? Nous sommes là pour vous aider !',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Informations de contact
            Text(
              'Informations de Contact',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.getTextPrimaryColor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Email
            _buildContactMethod(
              context,
              title: 'Email',
              subtitle: 'codeurplus10@gmail.com',
              description: 'Pour toute question ou suggestion',
              icon: Icons.email,
              color: AppColors.info,
              onTap: () => _sendEmail(context),
            ),
            
            const SizedBox(height: 12),
            
            // Téléphone
            _buildContactMethod(
              context,
              title: 'Téléphone',
              subtitle: '+229 01 61 34 46 39',
              description: 'Du lundi au samedi, 9h-18h',
              icon: Icons.phone,
              color: AppColors.success,
              onTap: () => _makePhoneCall(context),
            ),
            
            const SizedBox(height: 12),
            
            // Adresse
            _buildContactMethod(
              context,
              title: 'Adresse',
              subtitle: 'Non loin de l\'école Bakhita Zogbadjè, Abomey-Calavi, Bénin',
              description: 'Notre bureau principal',
              icon: Icons.location_on,
              color: AppColors.warning,
              onTap: () {
                _launchUrl('https://maps.app.goo.gl/U6w2XjDwUWbtPD2f7', context);
              },
            ),
            
            const SizedBox(height: 32),
            
            // Réseaux sociaux
            Text(
              'Réseaux Sociaux',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.getTextPrimaryColor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildSocialButton(
                    context,
                    title: 'Facebook',
                    icon: Icons.facebook,
                    color: const Color(0xFF1877F2),
                    onTap: () => _launchUrl('https://www.facebook.com/blanche.alkn', context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSocialButton(
                    context,
                    title: 'Instagram',
                    icon: Icons.camera_alt,
                    color: const Color(0xFFE4405F),
                    onTap: () => _launchUrl('https://www.instagram.com/blancheofficiel27?igsh=M3Q4cG45bWh5Z29t', context),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildSocialButton(
                    context,
                    title: 'Twitter',
                    icon: Icons.alternate_email,
                    color: const Color(0xFF1DA1F2),
                    onTap: () => _launchUrl('https://twitter.com', context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSocialButton(
                    context,
                    title: 'YouTube',
                    icon: Icons.play_circle_filled,
                    color: const Color(0xFFFF0000),
                    onTap: () => _launchUrl('https://youtube.com/@penseesinspirantes', context),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Horaires
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.info.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: AppColors.info,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Horaires de Contact',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.info,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildScheduleRow('Lundi - Vendredi', '9h00 - 18h00'),
                  _buildScheduleRow('Samedi', '10h00 - 16h00'),
                  _buildScheduleRow('Dimanche', 'Fermé'),
                  const SizedBox(height: 8),
                  Text(
                    'Réponse email sous 24h en moyenne',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // FAQ
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Questions Fréquentes',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.getTextPrimaryColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildFAQItem(
                    'Comment signaler un bug ?',
                    'Envoyez-nous un email avec une description détaillée du problème.',
                  ),
                  _buildFAQItem(
                    'Puis-je suggérer du contenu ?',
                    'Absolument ! Nous adorons recevoir vos suggestions de citations.',
                  ),
                  _buildFAQItem(
                    'L\'application est-elle gratuite ?',
                    'Oui, l\'application est entièrement gratuite.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactMethod(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.1),
              color.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.getTextPrimaryColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleRow(String day, String hours) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            day,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            hours,
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• $question',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
