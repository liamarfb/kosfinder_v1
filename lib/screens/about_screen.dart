import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang KosFinder'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 1.5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: const Padding(
            padding: EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KosFinder v0.1.0',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Aplikasi pencarian dan pengelolaan informasi kos sekitar kampus Undiksha Singaraja menggunakan Flutter, Provider, dan Supabase.',
                  style: TextStyle(height: 1.45),
                ),
                Divider(height: 24),
                Text('Pengembang (SE):', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text(
                  '2415051087 - Liam Arta Febrio',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 2),
                Text('Kelas: 4 - PTI - IKI'),
                Text('Mata Kuliah: Pemrograman Mobile (Worksheet 11b)'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
