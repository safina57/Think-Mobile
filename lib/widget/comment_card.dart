import 'package:flutter/material.dart';
import 'package:think/main.dart';
import 'package:think/model/comment_model.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/widget/user_avatar.dart';

class CommentCard extends StatelessWidget {
  final CommentModel comment;
  final bool isCurrentUserComment;
  final VoidCallback? onDelete;
  final VoidCallback? onUsernameTap;

  const CommentCard({
    Key? key,
    required this.comment,
    this.isCurrentUserComment = false,
    this.onDelete,
    this.onUsernameTap,
  }) : super(key: key);

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Comment body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              comment.body ?? '',
              style: TextStyle(
                fontSize: 14,
                fontFamily: ThinkFontFamily.robotoRegular,
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          ),
          // Comment footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.slate100,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onUsernameTap,
                  child: UserAvatar(
                    imageUrl: comment.author?.image,
                    username: comment.author?.username ?? 'Unknown',
                    radius: 14,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onUsernameTap,
                  child: Text(
                    comment.author?.username ?? 'Unknown',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                      fontFamily: ThinkFontFamily.robotoMedium,
                      color: AppColors.primary600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _formatDate(comment.createdAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    fontFamily: ThinkFontFamily.robotoRegular,
                  ),
                ),
                const Spacer(),
                if (isCurrentUserComment && onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: AppColors.error500,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Delete comment',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
