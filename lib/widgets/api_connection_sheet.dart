import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/api_constants.dart';
import '../core/theme/app_colors.dart';
import '../providers/catalog_provider.dart';
import '../providers/playlist_provider.dart';

/// ModalBottomSheet para visualizar status da `cardoso-sound-api`,
/// diagnóstico de conexão e configurar a URL da API em tempo de execução.
class ApiConnectionSheet extends StatefulWidget {
  const ApiConnectionSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (_) => const ApiConnectionSheet(),
    );
  }

  @override
  State<ApiConnectionSheet> createState() => _ApiConnectionSheetState();
}

class _ApiConnectionSheetState extends State<ApiConnectionSheet> {
  late final TextEditingController _urlController;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: ApiConstants.baseUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _testAndSync() async {
    setState(() => _isTesting = true);
    final String input = _urlController.text.trim();
    if (input == ApiConstants.defaultBaseUrl) {
      ApiConstants.setCustomBaseUrl(null);
    } else {
      ApiConstants.setCustomBaseUrl(input);
    }

    final CatalogProvider catalog = context.read<CatalogProvider>();
    final PlaylistProvider playlists = context.read<PlaylistProvider>();
    final bool connected = await catalog.loadCatalog();
    await playlists.syncWithCatalog(catalog.songs, isFromApi: connected);

    if (!mounted) return;
    _urlController.text = ApiConstants.baseUrl;
    setState(() => _isTesting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          connected
              ? 'Conectado! ${catalog.songs.length} faixas carregadas da API.'
              : 'API indisponível — usando catálogo offline.',
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _resetToDefault() {
    ApiConstants.setCustomBaseUrl(null);
    _urlController.text = ApiConstants.baseUrl;
    _testAndSync();
  }

  @override
  Widget build(BuildContext context) {
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bool connected = catalog.isConnectedToApi;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: connected
                        ? AppColors.spotifyGreen
                        : AppColors.brandOrange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    connected
                        ? 'API Cardoso Sound conectada'
                        : 'Catálogo offline (fallback)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              connected
                  ? '${catalog.songs.length} faixas e ${catalog.artists.length} artistas carregados de ${catalog.apiBaseUrl}.'
                  : (catalog.lastConnectionError ??
                        'Configure abaixo o endereço da cardoso-sound-api e toque em Reconectar.'),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: const InputDecoration(
                labelText: 'URL base da API',
                hintText: 'http://10.0.2.2:3000 ou http://192.168.0.10:3000',
                prefixIcon: Icon(Icons.dns_rounded),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Padrão: ${ApiConstants.defaultBaseUrl} (Android Emulator usa 10.0.2.2; celular físico usa o IP da máquina na mesma Wi-Fi).',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11.5,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                if (ApiConstants.hasCustomBaseUrl)
                  TextButton(
                    onPressed: _isTesting ? null : _resetToDefault,
                    child: const Text(
                      'Restaurar padrão',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _isTesting ? null : _testAndSync,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  icon: _isTesting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.sync_rounded, size: 18),
                  label: Text(
                    _isTesting ? 'Conectando...' : 'Testar e sincronizar',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
