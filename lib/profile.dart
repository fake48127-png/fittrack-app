import 'package:flutter/material.dart';
import '../ui.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
        Text('Profil', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: userName.value,
          decoration: const InputDecoration(labelText: 'Nama'),
          onChanged: (v) {
            userName.value = v.trim().isEmpty ? 'Atlet' : v.trim();
            savePrefs();
          },
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<int>(
          valueListenable: weeklyGoal,
          builder: (_, g, __) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Target olahraga: $g sesi / minggu'),
            Slider(value: g.toDouble(), min: 1, max: 14, divisions: 13, onChanged: (v) { weeklyGoal.value = v.round(); savePrefs(); }),
          ]),
        ),
        ValueListenableBuilder<ThemeMode>(
          valueListenable: themeMode,
          builder: (_, m, __) => SwitchListTile(
            title: const Text('Dark mode'),
            value: m == ThemeMode.dark,
            onChanged: (v) { themeMode.value = v ? ThemeMode.dark : ThemeMode.light; savePrefs(); },
          ),
        ),
      ]);
}
