import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Reproductor integrado de YouTube para fuentes oficiales verificadas.
class NexoraWebViewPlayer extends StatefulWidget {
  final String title;
  final String? youtubeVideoId;
  final String? pageUrl;

  const NexoraWebViewPlayer({
    super.key,
    required this.title,
    this.youtubeVideoId,
    this.pageUrl,
  });

  @override
  State<NexoraWebViewPlayer> createState() => _NexoraWebViewPlayerState();
}

class _NexoraWebViewPlayerState extends State<NexoraWebViewPlayer> {
  WebViewController? _controller;
  int _progress = 0;
  bool _pageError = false;
  bool _validSource = false;

  String _escapeHtml(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');

  @override
  void initState() {
    super.initState();
    final id = (widget.youtubeVideoId ?? '').trim();
    final validId = RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id);
    final pageUri = Uri.tryParse(widget.pageUrl ?? '');
    final validPage = pageUri != null &&
        pageUri.scheme == 'https' &&
        pageUri.host.isNotEmpty;

    if (!validId && !validPage) {
      _pageError = true;
      return;
    }

    _validSource = true;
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
          onPageFinished: (_) {
            if (mounted) setState(() => _progress = 100);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() => _pageError = true);
            }
          },
        ),
      );

    if (validId) {
      final safeTitle = _escapeHtml(widget.title);
      final html = '''
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0">
<style>
html,body{margin:0;padding:0;width:100%;height:100%;background:#050817;overflow:hidden}
.player{position:absolute;inset:0;display:flex;align-items:center;justify-content:center}
iframe{width:100%;height:100%;border:0}
</style>
<title>$safeTitle - NEXORA</title>
</head>
<body>
<div class="player">
<iframe
 src="https://www.youtube-nocookie.com/embed/$id?autoplay=1&playsinline=1&rel=0&modestbranding=1"
 title="$safeTitle"
 allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
 referrerpolicy="strict-origin-when-cross-origin"
 allowfullscreen>
</iframe>
</div>
</body>
</html>
''';
      _controller!.loadHtmlString(
        html,
        baseUrl: 'https://www.youtube-nocookie.com',
      );
    } else {
      _controller!.loadRequest(pageUri!);
    }
  }

  Future<void> _retry() async {
    if (!_validSource || _controller == null) return;
    setState(() {
      _pageError = false;
      _progress = 0;
    });
    final id = (widget.youtubeVideoId ?? '').trim();
    if (RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id)) {
      await _controller!.reload();
    } else {
      final uri = Uri.tryParse(widget.pageUrl ?? '');
      if (uri != null) await _controller!.loadRequest(uri);
    }
  }

  Future<void> _goBack() async {
    final controller = _controller;
    if (controller != null && await controller.canGoBack()) {
      await controller.goBack();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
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
      body: _pageError || controller == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.play_circle_outline_rounded,
                      color: Color(0xFF20C8FF),
                      size: 52,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'No se pudo cargar la reproducción.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'La fuente puede no permitir reproducción integrada o '
                      'no estar disponible en tu región.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white60, height: 1.45),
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
          : WebViewWidget(controller: controller),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: const Color(0xFF111A30),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: const Center(
            child: Text(
              'NEXORA PLAYER - YOUTUBE OFICIAL',
              style: TextStyle(
                color: Color(0xFF20C8FF),
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
