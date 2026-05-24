import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.model_training),
            title: Text('Модель'),
            subtitle: Text('dummy.tflite (224×224)'),
            enabled: false,
          ),
          SwitchListTile(
            title: const Text('Использовать GPU'),
            subtitle: const Text('Только для Android'),
            value: false,
            onChanged: (v) {}, // TODO: реализовать
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('О приложении'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Fruit Quality AI',
              applicationVersion: '0.1.0',
            ),
          ),
        ],
      ),
    );
  }
}