import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CacheImage extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final bool banner;
  final bool showPlaceholder;
  
  const CacheImage({
    super.key, 
    this.imageUrl, 
    this.banner = false, 
    this.radius = 0,
    this.showPlaceholder = true,
  });

  @override
  Widget build(BuildContext context) {
    // If no image URL or invalid URL, show placeholder or empty container
    if (imageUrl == null || imageUrl!.isEmpty || !_isValidImageUrl(imageUrl!)) {
      return showPlaceholder 
          ? _buildPlaceholder()
          : const SizedBox.shrink();
    }

    return ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      child: CachedNetworkImage(
        fit: banner ? BoxFit.fill : BoxFit.cover,
        imageUrl: imageUrl!,
        errorWidget: (context, url, error) => showPlaceholder 
            ? _buildPlaceholder()
            : const SizedBox.shrink(),
        placeholder: (context, url) => Container(
          color: Colors.grey.shade200,
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey.shade300,
      child: const Icon(Icons.image_not_supported_outlined, color: Colors.grey),
    );
  }

  bool _isValidImageUrl(String url) {
    if (url.isEmpty) return false;
    
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme.isEmpty) return false;
    
    final lowerUrl = url.toLowerCase();
    if (lowerUrl.contains('placeholder') || 
        lowerUrl.contains('no+image') ||
        lowerUrl.contains('broken') ||
        lowerUrl.endsWith('.svg')) {
      return false;
    }
    
    return true;
  }
}