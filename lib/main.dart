import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/database/isar_service.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HambroStartup());
}

class HambroStartup extends StatefulWidget {
  const HambroStartup({super.key, this.openDatabase = IsarService.init});

  final Future<IsarService> Function() openDatabase;

  @override
  State<HambroStartup> createState() => _HambroStartupState();
}

class _HambroStartupState extends State<HambroStartup> {
  late Future<IsarService> _startup = widget.openDatabase();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<IsarService>(
      future: _startup,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ProviderScope(
            overrides: [isarServiceProvider.overrideWithValue(snapshot.data!)],
            child: const HambroApp(),
          );
        }

        final error = snapshot.error;
        return MaterialApp(
          title: 'Hambro',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: Scaffold(
            appBar: AppBar(title: const Text('Hambro')),
            body: SafeArea(
              child: Center(
                child: snapshot.connectionState != ConnectionState.done
                    ? const CircularProgressIndicator(
                        semanticsLabel: 'Veritabanı hazırlanıyor',
                      )
                    : _DatabaseRecovery(
                        error: error is DatabaseStartupException ? error : null,
                        onRetry: () => setState(() {
                          _startup = widget.openDatabase();
                        }),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DatabaseRecovery extends StatelessWidget {
  const _DatabaseRecovery({required this.error, required this.onRetry});

  final DatabaseStartupException? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final description = switch (error?.stage) {
      DatabaseStartupStage.locateDirectory => 'Veri klasörüne erişilemedi.',
      DatabaseStartupStage.openDatabase => 'Yerel veritabanı açılamadı.',
      DatabaseStartupStage.prepareDatabase => 'Yerel veritabanı hazırlanamadı.',
      null => 'Uygulama başlatılamadı.',
    };
    final directory = error?.directory;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            const Text(
              'Veri dosyalarınız silinmedi. Hambro başka bir pencerede açıksa '
              'o pencereyi kapatın. Depolama erişimini ve boş alanı kontrol edip '
              'tekrar deneyin.',
            ),
            if (directory != null) ...[
              const SizedBox(height: 16),
              const Text('Veri klasörü'),
              SelectableText(directory),
              const SizedBox(height: 12),
              const Text(
                'Hata sürerse Hambro’yu kapatın. Dosyaya erişebildiğinizde '
                'hambro_db.isar dosyasının bir kopyasını ayrı yerde saklayın. '
                'Geçerli bir Isar yedeğiniz varsa uygulama kapalıyken '
                'yedek dosyayı bu klasöre hambro_db.isar adıyla geri yükleyin.',
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: const Text('Tekrar Dene')),
          ],
        ),
      ),
    );
  }
}
