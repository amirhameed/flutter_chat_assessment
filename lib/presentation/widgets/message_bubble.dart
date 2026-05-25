import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final isOut = message.isOutgoing;
    final align = isOut ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final accent = AppTheme.senderAccent(message.senderId);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isOut ? 56 : 12,
        4,
        isOut ? 12 : 56,
        4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isOut ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isOut) ...[
            _Avatar(url: message.senderAvatarUrl),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: align,
              children: [
                if (!isOut)
                  Padding(
                    padding: const EdgeInsets.only(left: 6, bottom: 4),
                    child: Text(
                      message.senderName,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: accent,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                _BubbleShell(
                  isOutgoing: isOut,
                  hasImage: message.hasImage,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message.hasImage) _MessageImage(message: message),
                      if (message.text.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            12,
                            message.hasImage ? 8 : 10,
                            12,
                            6,
                          ),
                          child: Text(
                            message.text,
                            style: TextStyle(
                              color: isOut
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                              fontSize: 14.5,
                              height: 1.35,
                            ),
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          12,
                          message.text.isEmpty && message.hasImage ? 8 : 0,
                          12,
                          8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              DateFormat.jm().format(message.createdAt),
                              style: TextStyle(
                                fontSize: 10.5,
                                color: isOut
                                    ? Colors.white.withValues(alpha: 0.8)
                                    : AppTheme.textSecondary,
                              ),
                            ),
                            if (isOut) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.done_all_rounded,
                                size: 14,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleShell extends StatelessWidget {
  const _BubbleShell({
    required this.isOutgoing,
    required this.hasImage,
    required this.child,
  });

  final bool isOutgoing;
  final bool hasImage;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isOutgoing ? 18 : 4),
      bottomRight: Radius.circular(isOutgoing ? 4 : 18),
    );

    return Container(
      decoration: BoxDecoration(
        gradient: isOutgoing ? AppTheme.brandGradient : null,
        color: isOutgoing ? null : Colors.white,
        borderRadius: radius,
        border: isOutgoing
            ? null
            : Border.all(color: AppTheme.outline.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: isOutgoing ? 0.08 : 0.04,
            ),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: child,
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: 16,
        backgroundColor: AppTheme.background,
        backgroundImage: NetworkImage(url),
      ),
    );
  }
}

class _MessageImage extends StatelessWidget {
  const _MessageImage({required this.message});
  final Message message;

  @override
  Widget build(BuildContext context) {
    final path = message.imagePath;
    final url = message.imageUrl;
    Widget image;
    if (path != null && File(path).existsSync()) {
      image = Image.file(File(path), fit: BoxFit.cover);
    } else if (url != null) {
      image = Image.network(
        url,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            color: AppTheme.background,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (_, __, ___) => Container(
          color: AppTheme.background,
          alignment: Alignment.center,
          child: const Icon(
            Icons.broken_image_outlined,
            color: AppTheme.textSecondary,
          ),
        ),
      );
    } else {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: 240,
      child: AspectRatio(aspectRatio: 4 / 3, child: image),
    );
  }
}
