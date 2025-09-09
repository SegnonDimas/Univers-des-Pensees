import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/app_colors.dart';

class DonationsScreen extends StatelessWidget {
  const DonationsScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soutenir l\'Application'),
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
                    Icons.favorite,
                    color: AppColors.primary,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Soutenez notre Mission',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.getTextPrimaryColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Votre soutien nous aide à continuer à créer du contenu inspirant et à améliorer l\'application pour tous.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Méthodes de don
            Text(
              'Méthodes de Don',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.getTextPrimaryColor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // PayPal
            _buildDonationMethod(
              context,
              title: 'Mobile Money',
              description: 'Don sécurisé via FedaPay',
              icon: Icons.payment,
              color: AppColors.warning,
              onTap: () => _launchUrl('https://www.fedapay.com/mobile-money/?v=ddd70bbaf5be', context),
            ),
            
            const SizedBox(height: 12),
            
            // Virement bancaire
            _buildDonationMethod(
              context,
              title: 'Virement Bancaire',
              description: 'n° compte: BJ0610101600997872000832\nCode Banque : AFIBJBJ',
              icon: Icons.account_balance,
              color: AppColors.success,
              onTap: () {
                _showBankDetails(context);
              },
            ),
            
            const SizedBox(height: 12),
            
            // Cryptomonnaie
            _buildDonationMethod(
              context,
              title: 'Cryptomonnaie',
              description: 'Bitcoin, Ethereum, etc.',
              icon: Icons.currency_bitcoin,
              color: AppColors.warning,
              onTap: () {
                _showCryptoDetails(context);
              },
            ),
            
            const SizedBox(height: 32),
            
            // Message de remerciement
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.success.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.emoji_emotions,
                    color: AppColors.success,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Merci pour votre générosité !',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Chaque don, même le plus petit, fait une différence.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.getTextSecondaryColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Informations légales
            Text(
              'Informations Légales',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.getTextPrimaryColor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              '• Les dons sont volontaires et non remboursables\n'
              '• Aucun avantage commercial n\'est accordé en échange\n'
              '• Les dons servent au développement et à l\'amélioration de l\'application\n'
              '• Pour toute question, contactez-nous via la page Contact',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonationMethod(
    BuildContext context, {
    required String title,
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
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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

  void _showBankDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Détails Virement Bancaire'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Utilisez ces informations pour effectuer un virement :'),
            const SizedBox(height: 16),
            _buildInfoRow('n° compte', 'BJ0610101600997872000832'),
            _buildInfoRow('Code Banque', 'AFRIBJBJ'),
            _buildInfoRow('Titulaire', 'SEGNON Dimas'),
            _buildInfoRow('Banque', 'Bank Of Afrika'),
            const SizedBox(height: 16),
            const Text(
              'N\'oubliez pas d\'indiquer "Don Pensées Inspirantes" dans la référence du virement.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showCryptoDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adresses Cryptomonnaie'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vous pouvez envoyer des dons à ces adresses :'),
            const SizedBox(height: 16),
            _buildInfoRow('Bitcoin', '1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa'),
            _buildInfoRow('Ethereum', '0x742d35Cc6634C0532925a3b8D4C9db96C4b4d8b6'),
            _buildInfoRow('Litecoin', 'LTC1qT3J9sfpoi3iKiQjLKqJhQpVgLLxnaX'),
            const SizedBox(height: 16),
            const Text(
              'Vérifiez toujours l\'adresse avant d\'envoyer des fonds.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }
}
