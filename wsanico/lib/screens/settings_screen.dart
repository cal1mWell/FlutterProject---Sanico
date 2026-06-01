import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../provider/app_provider.dart';
import '../widgets/profile_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: TextStyle(
              fontSize: 28, 
              fontWeight: FontWeight.bold, 
              color: theme.colorScheme.onSurface,
            ),
          ).animate().fadeIn().slideX(begin: -0.1),
          const SizedBox(height: 32),
          
          Expanded(
            child: ListView(
              children: [
                _buildSectionHeader(context, 'Profile'),
                _buildSettingTile(
                  context,
                  Icons.person_outline,
                  'Student Profile',
                  'Manage your personal information',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => const ProfileDialog(),
                    );
                  },
                ),
                const SizedBox(height: 32),
                
                _buildSectionHeader(context, 'Preferences'),
                _buildSettingTile(
                  context,
                  Icons.dark_mode_outlined,
                  'Dark Mode',
                  'Toggle between light and dark themes',
                  trailing: Switch(
                    value: provider.isDarkMode,
                    onChanged: (v) => provider.toggleDarkMode(),
                  ),
                ),
                const SizedBox(height: 32),
                
                _buildSectionHeader(context, 'About'),
                _buildSettingTile(
                  context,
                  Icons.info_outline,
                  'Sanico Version',
                  '1.0.0 (Stable)',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14, 
          fontWeight: FontWeight.bold, 
          color: Color(0xFF6366F1), 
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, IconData icon, String title, String subtitle, {Widget? trailing, VoidCallback? onTap}) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF6366F1).withOpacity(0.1), 
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF6366F1), size: 20),
        ),
        title: Text(
          title, 
          style: TextStyle(
            fontWeight: FontWeight.bold, 
            fontSize: 16,
            color: theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          subtitle, 
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant, 
            fontSize: 13,
          ),
        ),
        trailing: trailing ?? (onTap != null ? Icon(Icons.chevron_right, color: theme.colorScheme.outline) : null),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05);
  }
}
