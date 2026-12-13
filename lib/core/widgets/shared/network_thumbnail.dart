import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fluttericon/font_awesome5_icons.dart';

class NetworkThumbnail extends StatelessWidget {
  final String? url;
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const NetworkThumbnail({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        FontAwesome5.image,
        size: height * 0.35,
        color: Theme.of(context).colorScheme.outline,
      ),
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: url == null || url!.isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url!,
              width: width,
              height: height,
              fit: BoxFit.cover,
              placeholder: (_, __) => placeholder,
              errorWidget: (_, __, ___) => placeholder,
            ),
    );
  }
}
