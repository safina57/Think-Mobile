import 'package:flutter/material.dart';
import 'package:think/ui/article_editor/article_editor_screen.dart';
import 'package:think/utils/AppColors.dart';

class AddArticleScreen extends StatefulWidget {
  static const addArticleUrl = '/addArticle';
  const AddArticleScreen({super.key});

  @override
  State<AddArticleScreen> createState() => _AddArticleScreenState();
}

class _AddArticleScreenState extends State<AddArticleScreen> {
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    // Navigate to article editor after frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasNavigated && mounted) {
        _hasNavigated = true;
        // Use root navigator to escape the tab navigator
        Navigator.of(context, rootNavigator: true).pushNamed(
          ArticleEditorScreen.newArticleUrl,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show empty container - the navigation happens so fast the user won't see this
    return const Scaffold(
      backgroundColor: AppColors.scaffold_background,
      body: SizedBox.shrink(),
    );
  }
}
