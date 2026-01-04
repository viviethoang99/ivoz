import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart' as dom;
import 'package:ivoz/env/env.dart';
import '../providers/browser_login_provider.dart';

class BrowserLoginPage extends ConsumerStatefulWidget {
  const BrowserLoginPage({super.key});

  @override
  ConsumerState<BrowserLoginPage> createState() => _BrowserLoginPageState();
}

class _BrowserLoginPageState extends ConsumerState<BrowserLoginPage> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(browserLoginProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đăng nhập'),
        backgroundColor:
            Theme.of(context).brightness == Brightness.light ? Colors.black : null,
        foregroundColor:
            Theme.of(context).brightness == Brightness.light ? Colors.white : null,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            InAppWebView(
              initialSettings: InAppWebViewSettings(),
              initialUrlRequest: URLRequest(
                url: WebUri('${Env.baseUrl}/login/login'),
              ),
              onLoadStop: (controller, url) async {
                final html = await controller.getHtml();
                if (html == null || html.isEmpty) return;
                final doc = html_parser.parse(html);
                final loggedIn = _isLoggedIn(doc);
                if (loggedIn) {
                  final cookieString = await _collectCookies();
                  ref
                      .read(browserLoginProvider.notifier)
                      .setLoggedIn(cookieString);
                  if (!mounted) return;
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context, true);
                  }
                }
              },
              onReceivedError: (controller, request, error) {
                if (!mounted) return;
                ref
                    .read(browserLoginProvider.notifier)
                    .setError('Lỗi tải trang: ${error.description}');
              },
            ),
            if (state.isLoading)
              const Positioned.fill(
                child: ColoredBox(
                  color: Color(0x33000000),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _isLoggedIn(dom.Document doc) {
    try {
      final htmlEl = doc.getElementsByTagName('html').first;
      return htmlEl.attributes['data-logged-in'] == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<String> _collectCookies() async {
    String cookie = '';
    try {
      final cookies = await CookieManager.instance().getCookies(
        url: WebUri(Env.baseUrl),
      );
      for (final c in cookies) {
        if ((c.name == 'xf_user' ||
                c.name == 'xf_session' ||
                c.name == 'xf_tfa_trust') &&
            c.value != null) {
          cookie += '${c.name}=${c.value}; ';
        }
      }
    } catch (e) {
      // Fallback to empty cookie
    }
    return cookie.trim();
  }
}
