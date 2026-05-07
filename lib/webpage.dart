import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? webViewController;

  double progress = 0;

  Future<void> handleBack() async {
    if (await webViewController?.canGoBack() ?? false) {
      await webViewController?.goBack();
    } else {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,

      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await handleBack();
      },

      child: Scaffold(
        appBar: MediaQuery.of(context).orientation == Orientation.landscape
            ? null
            : AppBar(
                title: const Text('Youtube Lite'),

                actions: [
                  IconButton(
                    onPressed: handleBack,
                    icon: const Icon(Icons.arrow_back),
                  ),
                ],
              ),

        body: Stack(
          children: [
            InAppWebView(
              initialUrlRequest: URLRequest(
                url: WebUri("https://m.youtube.com"),
              ),

              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                mediaPlaybackRequiresUserGesture: false,
                useShouldOverrideUrlLoading: true,

                allowsInlineMediaPlayback: true,
                iframeAllowFullscreen: true,
              ),

              onWebViewCreated: (controller) {
                webViewController = controller;
              },

              onLoadStart: (controller, url) {
                if (!mounted) return;

                setState(() {
                  progress = 0;
                });
              },

              onProgressChanged: (controller, value) {
                if (!mounted) return;

                setState(() {
                  progress = value / 100;
                });
              },

              onLoadStop: (controller, url) async {
                if (!mounted) return;

                setState(() {
                  progress = 1;
                });
              },
            ),

            if (progress < 1) LinearProgressIndicator(value: progress),
          ],
        ),
      ),
    );
  }
}
