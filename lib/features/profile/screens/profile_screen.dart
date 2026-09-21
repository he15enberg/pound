import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Appearance', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
            ],
            selected: {Get.isDarkMode ? ThemeMode.dark : ThemeMode.light},
            onSelectionChanged: (modes) => Get.changeThemeMode(modes.first),
          ),
          const SizedBox(height: 32),
          Text('Credits & licenses', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          const _CreditTile(
            title: '3D anatomy model',
            body: 'Meshes derived from Z-Anatomy / BodyParts3D, used under CC BY-SA 4.0. '
                'Recoloured, pruned to 60 gym-relevant muscles, and rendered here.',
            url: 'https://creativecommons.org/licenses/by-sa/4.0/',
          ),
          const _CreditTile(
            title: 'Exercise data & GIFs',
            body: 'From the open-source ExerciseDB dataset, licensed AGPL-3.0. '
                'Used here for personal, non-commercial, local use.',
            url: 'https://www.gnu.org/licenses/agpl-3.0.html',
          ),
          const _CreditTile(
            title: 'Fonts',
            body: 'Inter and Space Grotesk, both SIL Open Font License.',
            url: 'https://openfontlicense.org/',
          ),
        ],
      ),
    );
  }
}

class _CreditTile extends StatelessWidget {
  final String title;
  final String body;
  final String url;

  const _CreditTile({required this.title, required this.body, required this.url});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(body),
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.open_in_new, size: 18),
        onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      ),
    );
  }
}
