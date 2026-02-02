import 'package:flutter/material.dart';
import 'package:think/utils/AppColors.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String username;
  final double radius;
  final Color? backgroundColor;

  const UserAvatar({
    Key? key,
    this.imageUrl,
    required this.username,
    this.radius = 20,
    this.backgroundColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Check if image URL is valid and not empty
    final hasValidImage = imageUrl != null &&
                         imageUrl!.isNotEmpty &&
                         !imageUrl!.startsWith('http://localhost') &&
                         !imageUrl!.startsWith('http://127.0.0.1');

    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? AppColors.primary500,
      child: hasValidImage
          ? ClipOval(
              child: Image.network(
                imageUrl!,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback to letter avatar on error
                  return _buildLetterAvatar();
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: radius,
                      height: radius,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
              ),
            )
          : _buildLetterAvatar(),
    );
  }

  Widget _buildLetterAvatar() {
    return Text(
      username.isNotEmpty ? username[0].toUpperCase() : 'U',
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: radius * 0.8,
      ),
    );
  }
}
