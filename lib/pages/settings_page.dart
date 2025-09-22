import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.lime,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "General Settings",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          _settingsCard([
            _settingsTile(
              Icons.notifications,
              "Notifications",
              "Manage notifications",
                  () {
                // TODO: Add notifications settings
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Notification settings tapped")),
                );
              },
            ),
            _settingsTile(
              Icons.info,
              "About App",
              "Version info, app details",
                  () {
                // TODO: Add about app details
                showAboutDialog(
                  context: context,
                  applicationName: "Calorie Tracker",
                  applicationVersion: "1.0.0",
                  applicationLegalese: "© 2025 Your Company",
                  children: const [
                    Text(
                      "This app helps track your daily calorie intake and macros.",
                    ),
                  ],
                );
              },
            ),
          ]),
        ],
      ),
    );
  }

  /// Card wrapper for grouped settings
  Widget _settingsCard(List<Widget> tiles) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 3,
      child: Column(children: tiles),
    );
  }

  /// Individual settings tile
  Widget _settingsTile(
      IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.lime,
        child: Icon(icon, color: Colors.white),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.black54, fontSize: 13),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
