import 'package:flutter/material.dart';
import 'package:think/ui/article_editor/article_editor_screen.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/main.dart';

class AddArticleTab extends StatelessWidget {
  const AddArticleTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold_background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.create_outlined,
                size: 80,
                color: AppColors.primary500,
              ),
              const SizedBox(height: 24),
              Text(
                'Share Your Ideas',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  fontFamily: ThinkFontFamily.robotoBold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Create a new article and share your knowledge with the community',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontFamily: ThinkFontFamily.robotoRegular,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pushNamed(
                    ArticleEditorScreen.newArticleUrl,
                  );
                },
                icon: const Icon(Icons.add, size: 24),
                label: const Text(
                  'Create New Article',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary500,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
