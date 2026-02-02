import 'package:flutter/material.dart';
import 'package:think/main.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/widget/user_avatar.dart';

class ProfileHeader extends StatelessWidget {
  final String? username;
  final String? bio;
  final String? imageUrl;
  final bool isFollowing;
  final bool isCurrentUser;
  final VoidCallback? onFollowTap;
  final VoidCallback? onSettingsTap;
  final int articlesCount;
  final int favoritesCount;

  const ProfileHeader({
    Key? key,
    this.username,
    this.bio,
    this.imageUrl,
    this.isFollowing = false,
    this.isCurrentUser = false,
    this.onFollowTap,
    this.onSettingsTap,
    this.articlesCount = 0,
    this.favoritesCount = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar
          UserAvatar(
            imageUrl: imageUrl,
            username: username ?? 'Unknown',
            radius: 50,
          ),
          const SizedBox(height: 16),

          // Username
          Text(
            username ?? 'Unknown',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily: ThinkFontFamily.robotoBold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          // Bio
          if (bio != null && bio!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                bio!,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: ThinkFontFamily.robotoRegular,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          const SizedBox(height: 20),

          // Action Buttons
          if (isCurrentUser)
            OutlinedButton.icon(
              onPressed: onSettingsTap,
              icon: const Icon(Icons.settings, size: 18),
              label: const Text('Edit Profile'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.slate600,
                side: const BorderSide(color: AppColors.slate300),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            )
          else if (onFollowTap != null)
            ElevatedButton.icon(
              onPressed: onFollowTap,
              icon: Icon(
                isFollowing ? Icons.person_remove : Icons.person_add,
                size: 18,
              ),
              label: Text(isFollowing ? 'Unfollow' : 'Follow'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isFollowing ? AppColors.slate600 : AppColors.primary500,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
