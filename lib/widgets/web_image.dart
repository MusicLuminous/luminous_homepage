import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

/// 用 HTML `<img>` 加载跨域图片。
///
/// Flutter 的 `Image.network` 在 Web 端走 XHR，要求目标资源带 CORS 头；
/// 而 `<img>` 显示图片不需要 CORS，适合 uapis 这类只在 302 上带 CORS 的图源。
class WebImage extends StatefulWidget {
  final String url;
  final double scale;
  final BorderRadius borderRadius;
  final VoidCallback? onLoad;
  final VoidCallback? onError;

  const WebImage({
    super.key,
    required this.url,
    this.scale = 1.0,
    this.borderRadius = BorderRadius.zero,
    this.onLoad,
    this.onError,
  });

  @override
  State<WebImage> createState() => _WebImageState();
}

class _WebImageState extends State<WebImage> {
  static int _seq = 0;

  late final String _viewType;
  late final html.ImageElement _img;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _viewType = 'web-image-${_seq++}';
    _img = html.ImageElement()
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.objectFit = 'cover'
      ..style.display = 'block'
      ..style.borderRadius = '${widget.borderRadius.topLeft.x}px';

    _img.onLoad.listen((_) {
      if (!mounted) return;
      setState(() => _failed = false);
      widget.onLoad?.call();
    });
    _img.onError.listen((_) {
      if (!mounted) return;
      setState(() => _failed = true);
      widget.onError?.call();
    });

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (_) => _img);
    _applyUrl();
    _applyScale();
  }

  @override
  void didUpdateWidget(covariant WebImage old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) {
      _failed = false;
      _applyUrl();
    }
    if (old.scale != widget.scale) _applyScale();
    if (old.borderRadius != widget.borderRadius) {
      _img.style.borderRadius = '${widget.borderRadius.topLeft.x}px';
    }
  }

  void _applyUrl() {
    if (widget.url.isEmpty) return;
    _img.src = widget.url;
  }

  void _applyScale() {
    _img.style.transform = 'scale(${widget.scale})';
    _img.style.transition = 'transform 500ms cubic-bezier(0, 0, 0.2, 1)';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.url.isEmpty || _failed) {
      return const SizedBox.expand();
    }
    // 永远挂载平台视图；未加载完成时由外部叠 loading 层
    return HtmlElementView(viewType: _viewType);
  }
}
