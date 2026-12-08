import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/nook_widgets.dart';

class LegalPage extends StatelessWidget {
  const LegalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privasi & ketentuan'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [          
            const SizedBox(height: 20),
            const SectionLabel('Kebijakan privasi'),
            const SizedBox(height: 10),
            StickerCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _LegalSection(
                    title: 'Data yang disimpan',
                    body:
                        'Nama panggilan, email, mata pelajaran, riwayat sesi fokus, tugas, dan jawaban active recall. '
                        'Data disimpan di perangkat dan, bila kamu masuk dengan akun, di Supabase.',
                  ),
                  _LegalSection(
                    title: 'Data yang tidak diambil',
                    body:
                        'Nook tidak membaca isi layar, pesan, kontak, atau riwayat penjelajahan. '
                        'Daftar aplikasi terpasang dan pilihan aplikasi yang dibatasi hanya diproses di perangkat.',
                  ),
                  _LegalSection(
                    title: 'Izin perangkat',
                    body:
                        'Aksesibilitas dipakai hanya untuk menahan aplikasi yang kamu pilih selama sesi fokus. '
                        'Notifikasi dipakai untuk memberi tahu akhir fase. Kamu bisa mencabut izin kapan saja lewat Setelan Android.',
                  ),
                  _LegalSection(
                    title: 'Penghapusan data',
                    body:
                        'Hapus data lokal lewat Setelan. Untuk menghapus akun dan data cloud, hubungi pengelola Nook. '
                        'Data cloud hanya bisa diakses oleh pemilik akun lewat Row Level Security.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionLabel('Ketentuan penggunaan'),
            const SizedBox(height: 10),
            StickerCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _LegalSection(
                    title: 'Batas layanan',
                    body:
                        'Nook adalah alat bantu fokus, bukan jaminan hasil belajar. Pembatas aplikasi bisa dihentikan '
                        'oleh sistem operasi, penghemat baterai pabrikan, atau tindakan pengguna.',
                  ),
                  _LegalSection(
                    title: 'Audio fokus',
                    body:
                        'Binaural beats dan noise diposisikan sebagai audio latar. Nook tidak mengklaim manfaat medis '
                        'atau peningkatan kognitif tertentu. Gunakan volume yang nyaman.',
                  ),
                  _LegalSection(
                    title: 'Perubahan',
                    body:
                        'Fitur dan ketentuan ini bisa berubah selama masa MVP. Perubahan penting akan ditampilkan di aplikasi '
                        'sebelum versi rilis berikutnya.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Center(
              child: Text(
                'Nook · MVP · Desember 2026',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha: 0.4),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalSection extends StatelessWidget {
  const _LegalSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(color: NookColors.terracotta, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.65),
                ),
          ),
        ],
      ),
    );
  }
}
