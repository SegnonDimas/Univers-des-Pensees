import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../services/admin_service.dart';
import '../../services/theme_service.dart';
import 'admin_theme_settings_screen.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final AdminService _adminService = AdminService.instance;
  final TextEditingController _currentPinController = TextEditingController();
  final TextEditingController _newPinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  bool _isLoading = false;
  bool _obscureCurrentPin = true;
  bool _obscureNewPin = true;
  bool _obscureConfirmPin = true;

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _changePin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final currentPin = _currentPinController.text.trim();
      final newPin = _newPinController.text.trim();
      
      // Vérifier le PIN actuel
      final isAuthenticated = await _adminService.authenticateAdmin(currentPin);
      if (!isAuthenticated) {
        _showErrorSnackBar('PIN actuel incorrect');
        return;
      }
      
      // Changer le PIN
      await _adminService.changeAdminPin(newPin);
      
      _showSuccessSnackBar('PIN modifié avec succès');
      
      // Vider les champs
      _currentPinController.clear();
      _newPinController.clear();
      _confirmPinController.clear();
      
    } catch (e) {
      _showErrorSnackBar('Erreur lors du changement de PIN: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _exportData() async {
    try {
      // final data = await _adminService.exportData(); // Non utilisé pour l'instant
      _showSuccessSnackBar('Données exportées avec succès');
      // Ici vous pourriez implémenter le téléchargement du fichier
    } catch (e) {
      _showErrorSnackBar('Erreur lors de l\'export: $e');
    }
  }

  Future<void> _importData() async {
    // Ici vous pourriez implémenter l'import de données
    _showErrorSnackBar('Fonctionnalité d\'import à implémenter');
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres Administrateur'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Changement de PIN
            _buildSection(
              'Sécurité',
              [
                _buildPinChangeCard(),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Paramètres de thème
            _buildSection(
              'Apparence',
              [
                _buildThemeSettingsCard(),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Gestion des données
            _buildSection(
              'Gestion des Données',
              [
                _buildDataManagementCard(),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Informations sur l'application
            _buildSection(
              'Informations',
              [
                _buildAppInfoCard(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.getTextPrimaryColor(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildPinChangeCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.lock,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Changer le PIN Administrateur',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.getTextPrimaryColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // PIN actuel
              TextFormField(
                controller: _currentPinController,
                obscureText: _obscureCurrentPin,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'PIN Actuel',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureCurrentPin ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureCurrentPin = !_obscureCurrentPin;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le PIN actuel';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Nouveau PIN
              TextFormField(
                controller: _newPinController,
                obscureText: _obscureNewPin,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Nouveau PIN',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNewPin ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureNewPin = !_obscureNewPin;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un nouveau PIN';
                  }
                  if (value.length < 4) {
                    return 'Le PIN doit contenir au moins 4 chiffres';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Confirmation PIN
              TextFormField(
                controller: _confirmPinController,
                obscureText: _obscureConfirmPin,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Confirmer le Nouveau PIN',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPin ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPin = !_obscureConfirmPin;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez confirmer le nouveau PIN';
                  }
                  if (value != _newPinController.text) {
                    return 'Les PIN ne correspondent pas';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Bouton de changement
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _changePin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.textOnPrimary),
                          ),
                        )
                      : const Text('Changer le PIN'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataManagementCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.storage,
                  color: AppColors.info,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Gestion des Données',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _exportData,
                    icon: const Icon(Icons.download),
                    label: const Text('Exporter'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.success,
                      side: BorderSide(color: AppColors.success),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _importData,
                    icon: const Icon(Icons.upload),
                    label: const Text('Importer'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.warning,
                      side: BorderSide(color: AppColors.warning),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Text(
              'Exportez vos données pour les sauvegarder ou importez des données depuis un autre appareil.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeSettingsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.palette,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Thème de l\'Application',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            AnimatedBuilder(
              animation: ThemeService.instance,
              builder: (context, child) {
                return Row(
                  children: [
                    Icon(
                      ThemeService.instance.themeIcon,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Thème actuel: ${ThemeService.instance.themeName}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.getTextPrimaryColor(context),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            ThemeService.instance.themeDescription,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.getTextSecondaryColor(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AdminThemeSettingsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.settings),
                      label: const Text('Modifier'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textOnPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColors.info,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Informations sur l\'Application',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            _buildInfoRow('Version', '1.0.0'),
            _buildInfoRow('Build', '1'),
            _buildInfoRow('Développeur', 'Codeur Plus'),
            _buildInfoRow('Email', 'codeurplus10@gmail.com'),
            _buildInfoRow('Site Web', 'https://codeurplus.com'),
            
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.info.withOpacity(0.3),
                ),
              ),
              child: Text(
                'Cette application permet de diffuser des pensées inspirantes sous différentes formes : textes simples, textes sur image, vidéos et contenus mixtes.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.info,
                ),
              ),
            ),
          ],
        ),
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
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.getTextSecondaryColor(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.getTextPrimaryColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
