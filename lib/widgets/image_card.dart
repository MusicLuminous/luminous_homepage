import 'package:flutter/material.dart';

import 'web_image.dart';

class ImageCard extends StatefulWidget {
  final String imageUrl;
  final VoidCallback? onRefresh;

  const ImageCard({
    super.key,
    required this.imageUrl,
    this.onRefresh,
  });

  @override
  State<ImageCard> createState() => _ImageCardState();
}

class _ImageCardState extends State<ImageCard> {
  bool _isHovered = false;
  bool _isRefreshHovered = false;
  bool _isLoading = true;
  bool _hasError = false;
  Offset _mousePosition = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      onHover: (event) {
        final renderBox = context.findRenderObject() as RenderBox;
        final localPosition = renderBox.globalToLocal(event.position);
        final refreshRect = Rect.fromLTWH(
          renderBox.size.width - 60,
          renderBox.size.height - 60,
          44,
          44,
        );
        setState(() {
          _mousePosition = localPosition;
          _isRefreshHovered = refreshRect.contains(localPosition);
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isHovered ? 0.08 : 0.05),
              blurRadius: _isHovered ? 30 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: double.infinity,
            height: 400,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (!_hasError)
                  WebImage(
                    url: widget.imageUrl,
                    scale: _isHovered ? 1.02 : 1.0,
                    borderRadius: BorderRadius.circular(16),
                    onLoad: () {
                      if (mounted) setState(() => _isLoading = false);
                    },
                    onError: () {
                      if (mounted) {
                        setState(() {
                          _isLoading = false;
                          _hasError = true;
                        });
                      }
                    },
                  ),
                if (_isLoading)
                  Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                if (_hasError)
                  Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(
                        Icons.broken_image,
                        size: 60,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                if (_isHovered && !_isRefreshHovered && !_isLoading && !_hasError)
                  Positioned(
                    left: _mousePosition.dx - 100,
                    top: _mousePosition.dy - 100,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.6),
                            Colors.white.withValues(alpha: 0.3),
                            Colors.white.withValues(alpha: 0.1),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.3, 0.6, 1.0],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isLoading = true;
                          _hasError = false;
                        });
                        widget.onRefresh?.call();
                      },
                      borderRadius: BorderRadius.circular(22),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _isRefreshHovered
                              ? const Color(0xFF02539A)
                              : Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: AnimatedRotation(
                          turns: _isRefreshHovered ? 0.5 : 0,
                          duration: const Duration(milliseconds: 300),
                          child: Icon(
                            Icons.refresh,
                            size: 20,
                            color: _isRefreshHovered
                                ? Colors.white
                                : const Color.fromARGB(255, 85, 119, 173),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
