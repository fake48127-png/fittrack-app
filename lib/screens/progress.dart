import 'package:flutter/material.dart';
import '../db.dart';
import '../ui.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  int range = 7;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: Db.tick,
        builder: (_, __, ___) => FutureBuilder<List<Map<String, dynamic>>>(
          future: Db.q('logs', order: 'id DESC'),
          builder: (ctx, snap) {
            final all = snap.data ?? [];
            final now = DateTime.now();
            final from = ds(now.subtract(Duration(days: range - 1)));
            final logs = all.where((l) => (l['date'] as String).compareTo(from) >= 0).toList();
            final perDay = [for (var k = range - 1; k >= 0; k--) logs.where((l) => l['date'] == ds(now.subtract(Duration(days: k)))).length];
            final secs = logs.fold<int>(0, (a, l) => a + (l['seconds'] as int));
            final km = logs.fold<double>(0, (a, l) => a + (l['km'] as num));
            return ListView(padding: const EdgeInsets.all(20), children: [
              Text('Progress', style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 12),
              SegmentedButton<int>(
                segments: const [ButtonSegment(value: 7, label: Text('Mingguan')), ButtonSegment(value: 30, label: Text('Bulanan'))],
                selected: {range},
                onSelectionChanged: (v) => setState(() => range = v.first),
              ),
              const SizedBox(height: 16),
              Card(child: Padding(padding: const EdgeInsets.all(16), child: bars(perDay, h: 120))),
              Row(children: [
                for (final e in [('Sesi', '${logs.length}'), ('Menit', '${secs ~/ 60}'), ('Km', km.toStringAsFixed(1))])
                  Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [Text(e.$2, style: Theme.of(ctx).textTheme.titleLarge), Text(e.$1)])))),
              ]),
              Text('Total sepanjang waktu: ${all.length} aktivitas', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 12),
              Text('Riwayat', style: Theme.of(ctx).textTheme.titleMedium),
              for (final l in all.take(50))
                ListTile(
                  title: Text(l['type']),
                  subtitle: Text('${l['date']} · ${l['reps']} reps · ${mmss(l['seconds'])}${l['km'] > 0 ? ' · ${l['km']} km' : ''}'),
                ),
            ]);
          },
        ),
      );
}
