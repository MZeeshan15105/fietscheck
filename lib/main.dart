import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/// The Android app shows the live FietsCheck web app.
/// Every update that goes live on the website appears here automatically.
const String kHome = 'https://mzeeshan15105.github.io/fietscheck/';
const String kHost = 'mzeeshan15105.github.io';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FietsCheckApp());
}

class FietsCheckApp extends StatelessWidget {
  const FietsCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FietsCheck',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFFF6B2C),
        brightness: Brightness.dark,
      ),
      home: const WebShell(),
    );
  }
}

class WebShell extends StatefulWidget {
  const WebShell({super.key});

  @override
  State<WebShell> createState() => _WebShellState();
}

class _WebShellState extends State<WebShell> {
  late final WebViewController _c;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0B0F13))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (WebResourceError e) {
            if ((e.isForMainFrame ?? false) && mounted) {
              setState(() {
                _failed = true;
                _loading = false;
              });
            }
          },
          onNavigationRequest: (NavigationRequest req) {
            final Uri u = Uri.parse(req.url);
            if (u.host == kHost || u.scheme == 'about' || u.scheme == 'data' || u.scheme == 'blob') {
              return NavigationDecision.navigate;
            }
            // Maps, WhatsApp, mail and other sites open outside the app.
            launchUrl(u, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(kHome));

    final platform = _c.platform;
    if (platform is AndroidWebViewController) {
      platform.setOnShowFileSelector(_pickPhoto);
      platform.setMediaPlaybackRequiresUserGesture(false);
    }
  }

  /// Lets the "add a photo" button in the web app use the camera or gallery.
  Future<List<String>> _pickPhoto(FileSelectorParams params) async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return <String>[];
    final XFile? file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 2000,
      imageQuality: 85,
    );
    if (file == null) return <String>[];
    return <String>[Uri.file(file.path).toString()];
  }

  void _retry() {
    setState(() {
      _failed = false;
      _loading = true;
    });
    _c.loadRequest(Uri.parse(kHome));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        if (await _c.canGoBack()) {
          await _c.goBack();
        } else {
          await SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0F13),
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              WebViewWidget(controller: _c),
              if (_loading && !_failed)
                const ColoredBox(
                  color: Color(0xFF0B0F13),
                  child: Center(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Color(0xFFFF6B2C),
                      ),
                    ),
                  ),
                ),
              if (_failed)
                ColoredBox(
                  color: const Color(0xFF0B0F13),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'No internet connection',
                            style: TextStyle(
                              color: Color(0xFFEEF2F6),
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'FietsCheck needs the internet. Check your connection and try again.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF9AA7B6), fontSize: 15),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _retry,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFFF6B2C),
                              foregroundColor: const Color(0xFF12171D),
                            ),
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
