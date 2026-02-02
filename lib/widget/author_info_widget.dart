import 'package:flutter/material.dart';
import 'package:think/main.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/widget/user_avatar.dart';

class AuthorInfoWidget extends StatelessWidget {
  final String? username;
  final String? image;
  final String? createdAt;
  final bool isFollowing;
  final bool isCurrentUser;
  final VoidCallback? onFollowTap;
  final VoidCallback? onUsernameTap;

  const AuthorInfoWidget({
    Key? key,
    this.username,
    this.image,
    this.createdAt,
    this.isFollowing = false,
    this.isCurrentUser = false,
    this.onFollowTap,
    this.onUsernameTap,
  }) : super(key: key);

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      final months = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onUsernameTap,
          child: UserAvatar(
            imageUrl: image,
            username: username ?? 'Unknown',
            radius: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onUsernameTap,
                child: Text(
                  username ?? 'Unknown',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    fontFamily: ThinkFontFamily.robotoMedium,
                    color: AppColors.primary600,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _formatDate(createdAt),
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                  fontFamily: ThinkFontFamily.robotoRegular,
                ),
              ),
            ],
          ),
        ),
        if (!isCurrentUser && onFollowTap != null)
          OutlinedButton.icon(
            onPressed: onFollowTap,
            icon: Icon(
              isFollowing ? Icons.person_remove : Icons.person_add,
              size: 18,
            ),
            label: Text(isFollowing ? 'Unfollow' : 'Follow'),
            style: OutlinedButton.styleFrom(
              foregroundColor: isFollowing ? AppColors.slate600 : AppColors.primary500,
              side: BorderSide(
                color: isFollowing ? AppColors.slate300 : AppColors.primary500,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
      ],
    );
  }
}
