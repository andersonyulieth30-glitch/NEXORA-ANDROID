import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Reproductor web integrado de NEXORA.
/// La prueba abre la página que el usuario indicó; no extrae ni transforma
/// enlaces de vídeo. La reproducción depende de lo que permita la propia página.
class NexoraWebViewPlayer extends StatefulWidget {
  static const String cuevanaTestUrl =
      'https://cuevana3z.one/ver/pelicula/el-corazon-de-la-bestia-sv1kkka';

  final String title;
  final String pageUrl;

  const NexoraWebViewPlayer({
    super.key,
    required this.title,
    required this.pageUrl,
  });

  /// Pantalla de prueba con la página que el usuario compartió.
  const NexoraWebViewPlayer.cuevanaTest({super.key})
      : title = 'Prueba de película',
        pageUrl = cuevanaTestUrl;

  @override
  State<NexoraWebViewPlayer> createState() => _NexoraWebViewPlayerState();
}

class _NexoraWebViewPlayerState extends State<NexoraWebViewPlayer> {
  late final WebViewController _controller;
  int _progress = 0;
  bool _pageError = false;
  bool _canGoBack = false;
  bool _canGoForward = false;
  bool _validUrl = true;

  @override
  void initState() {
    super.initState();

    final uri = Uri.tryParse(widget.pageUrl);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      _pageError = true;
      _validUrl = false;
      return;
    }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF050817))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _pageError = false;
                _progress = 0;
              });
            }
          },
          onPageFinished: (_) => _refreshNavigation(),
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() => _pageError = true);
            }
          },
        ),
      )
      ..loadRequest(uri);
  }

  Future<void> _refreshNavigation() async {
    final back = await _controller.canGoBack();
    final forward = await _controller.canGoForward();
    if (!mounted) return;
    setState(() {
      _canGoBack = back;
      _canGoForward = forward;
      _progress = 100;
    });
  }

  Future<void> _goBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      await _refreshNavigation();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _retry() {
    if (!_validUrl) return;
    setState(() {
      _pageError = false;
      _progress = 0;
    });
    _controller.loadRequest(Uri.parse(widget.pageUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050817),
      appBar: AppBar(
        backgroundColor: const Color(0xFF050817),
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        leading: IconButton(
          tooltip: 'Volver',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _goBack,
        ),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF20C8FF)),
            onPressed: _retry,
          ),
        ],
        bottom: _progress < 100 && !_pageError
            ? PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: LinearProgressIndicator(
                  value: _progress / 100,
                  minHeight: 2,
                  color: const Color(0xFF20C8FF),
                  backgroundColor: const Color(0xFF111A30),
                ),
              )
            : null,
      ),
      body: _pageError
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off_rounded,
                        color: Color(0xFF20C8FF), size: 48),
                    const SizedBox(height: 14),
                    const Text(
                      'No se pudo cargar la página.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pulsa reintentar. Si la página abre pero el vídeo no, '
                      'revisaremos el reproductor y la compatibilidad.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white60),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('REINTENTAR'),
                    ),
                  ],
                ),
              ),
            )
          : WebViewWidget(controller: _controller),
      bottomNavigationBar: !_pageError
          ? SafeArea(
              top: false,
              child: Container(
                color: const Color(0xFF111A30),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: 'Página anterior',
                      onPressed: _canGoBack ? _goBack : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    const Text(
                      'NEXORA PLAYER',
                      style: TextStyle(
                        color: Color(0xFF20C8FF),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Página siguiente',
                      onPressed: _canGoForward
                          ? () async {
                              await _controller.goForward();
                              await _refreshNavigation();
                            }
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
