import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:think/bloc/article_editor_bloc/article_editor_bloc.dart';
import 'package:think/bloc/article_editor_bloc/article_editor_event.dart';
import 'package:think/bloc/article_editor_bloc/article_editor_state.dart';
import 'package:think/main.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:think/utils/AppColors.dart';

class ArticleEditorScreen extends StatefulWidget {
  static const newArticleUrl = '/article/new';
  static const editArticleUrl = '/article/edit';

  final String? slug; // null for new article, non-null for edit

  const ArticleEditorScreen({Key? key, this.slug}) : super(key: key);

  @override
  State<ArticleEditorScreen> createState() => _ArticleEditorScreenState();
}

class _ArticleEditorScreenState extends State<ArticleEditorScreen> {
  late ArticleEditorBloc _editorBloc;
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _bodyController = TextEditingController();
  final _tagController = TextEditingController();
  List<String> _tags = [];

  bool get isEditMode => widget.slug != null;

  @override
  void initState() {
    super.initState();
    _editorBloc = ArticleEditorBloc(repo: AllArticlesImpl());
    if (isEditMode) {
      _editorBloc.add(LoadArticleForEditEvent(slug: widget.slug!));
    } else {
      _editorBloc.add(ResetEditorEvent());
    }
  }

  @override
  void dispose() {
    _editorBloc.close();
    _titleController.dispose();
    _descriptionController.dispose();
    _bodyController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _addTag() {
    final tag = _tagController.text.trim().toLowerCase();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  void _submitArticle() {
    if (_formKey.currentState!.validate()) {
      _editorBloc.add(SubmitArticleEditorEvent(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        body: _bodyController.text.trim(),
        tagList: _tags,
        slug: widget.slug,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _editorBloc,
      child: BlocConsumer<ArticleEditorBloc, ArticleEditorState>(
        listener: (context, state) {
          if (state is ArticleEditorLoadedState && isEditMode) {
            // Populate form when editing
            _titleController.text = state.title;
            _descriptionController.text = state.description;
            _bodyController.text = state.body;
            setState(() {
              _tags = List.from(state.tagList);
            });
          } else if (state is ArticleEditorSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.primary500,
              ),
            );

            // If there's a navigator to pop (edit mode), pop it
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop(true);
            } else if (state.newSlug != null) {
              // If created new article in tab mode, navigate to article detail
              Navigator.of(context, rootNavigator: true).pushReplacementNamed(
                '/article/detail',
                arguments: {'slug': state.newSlug},
              );
            }
          } else if (state is ArticleEditorErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
              ),
            );
          } else if (state is ArticleEditorNoInternetState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No internet connection'),
                backgroundColor: AppColors.error500,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is ArticleEditorLoadingState;
          final isSubmitting = state is ArticleEditorSubmittingState;

          return Scaffold(
            backgroundColor: AppColors.scaffold_background,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close, color: AppColors.textPrimary),
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: Text(
                isEditMode ? 'Edit Article' : 'New Article',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontFamily: ThinkFontFamily.robotoMedium,
                  fontWeight: FontWeight.w600,
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextButton(
                    onPressed: isSubmitting ? null : _submitArticle,
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary500,
                            ),
                          )
                        : Text(
                            'Publish',
                            style: TextStyle(
                              color: AppColors.primary500,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ],
            ),
            body: isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary500,
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title Field
                          _buildSectionLabel('Article Title'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _titleController,
                            decoration: _inputDecoration(
                              hintText: 'Enter article title',
                            ),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: ThinkFontFamily.robotoMedium,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Title is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Description Field
                          _buildSectionLabel('Description'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _descriptionController,
                            decoration: _inputDecoration(
                              hintText: "What's this article about?",
                            ),
                            maxLines: 2,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Description is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Body Field
                          _buildSectionLabel('Content'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _bodyController,
                            decoration: _inputDecoration(
                              hintText: 'Write your article (supports markdown)',
                            ),
                            maxLines: 12,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Content is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Tags Section
                          _buildSectionLabel('Tags'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _tagController,
                                  decoration: _inputDecoration(
                                    hintText: 'Enter a tag',
                                  ),
                                  onSubmitted: (_) => _addTag(),
                                ),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                onPressed: _addTag,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary500,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                ),
                                child: const Icon(Icons.add),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Tags List
                          if (_tags.isNotEmpty)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _tags.map((tag) {
                                return Chip(
                                  label: Text(
                                    tag,
                                    style: TextStyle(
                                      color: AppColors.primary700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  backgroundColor: AppColors.primary100,
                                  deleteIconColor: AppColors.primary600,
                                  onDeleted: () => _removeTag(tag),
                                  side: BorderSide.none,
                                );
                              }).toList(),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.slate200,
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.local_offer_outlined,
                                    color: AppColors.textTertiary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'No tags added yet',
                                    style: TextStyle(
                                      color: AppColors.textTertiary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 32),

                          // Submit Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: isSubmitting ? null : _submitArticle,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary500,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: isSubmitting
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      isEditMode
                                          ? 'Update Article'
                                          : 'Publish Article',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: ThinkFontFamily.robotoMedium,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        fontFamily: ThinkFontFamily.robotoMedium,
      ),
    );
  }

  InputDecoration _inputDecoration({required String hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: AppColors.textTertiary),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.slate200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.slate200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.primary500, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.error500),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.error500, width: 2),
      ),
      contentPadding: const EdgeInsets.all(16),
    );
  }
}
