import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:think/bloc/article_bloc/article_bloc.dart';
import 'package:think/bloc/article_bloc/article_event.dart';
import 'package:think/bloc/article_bloc/article_state.dart';
import 'package:think/bloc/comment_bloc/comment_bloc.dart';
import 'package:think/bloc/comment_bloc/comment_event.dart';
import 'package:think/bloc/comment_bloc/comment_state.dart';
import 'package:think/bloc/add_comment_bloc/add_comment_bloc.dart';
import 'package:think/bloc/add_comment_bloc/add_comment_event.dart';
import 'package:think/bloc/add_comment_bloc/add_comment_state.dart';
import 'package:think/bloc/like_article_bloc/like_article_bloc.dart';
import 'package:think/bloc/like_article_bloc/like_article_event.dart';
import 'package:think/bloc/like_article_bloc/like_article_state.dart';
import 'package:think/bloc/follow_bloc/follow_bloc.dart';
import 'package:think/bloc/follow_bloc/follow_event.dart';
import 'package:think/bloc/follow_bloc/follow_state.dart';
import 'package:think/config/hive_store.dart';
import 'package:think/main.dart';
import 'package:think/model/comment_model.dart';
import 'package:think/model/new_article_model.dart';
import 'package:think/model/user_model.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:think/ui/article_detail/article_chat_popup.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/widget/author_info_widget.dart';
import 'package:think/widget/comment_card.dart';
import 'package:think/widget/user_avatar.dart';
import 'package:hive_flutter/adapters.dart';

class ArticleDetailScreen extends StatefulWidget {
  static const articleDetailUrl = '/article/detail';
  final String slug;

  const ArticleDetailScreen({Key? key, required this.slug}) : super(key: key);

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  late ArticleBloc articleBloc;
  late CommentBloc commentBloc;
  late AddCommentBloc addCommentBloc;
  late LikeBloc likeBloc;
  late FollowBloc followBloc;

  final TextEditingController _commentController = TextEditingController();
  String? currentUsername;
  Article? article;
  bool isFollowing = false;
  bool isFavorited = false;
  int favoritesCount = 0;

  @override
  void initState() {
    super.initState();
    _initBlocs();
    _loadCurrentUser();
    _fetchArticle();
    _fetchComments();
  }

  void _initBlocs() {
    final repo = AllArticlesImpl();
    articleBloc = ArticleBloc(repo: repo);
    commentBloc = CommentBloc(repo: repo);
    addCommentBloc = AddCommentBloc(repo: repo);
    likeBloc = LikeBloc(repo: repo);
    followBloc = FollowBloc(repo: repo);
  }

  Future<void> _loadCurrentUser() async {
    Box<UserAccessData>? userBox = await hiveStore.isExistUserAccessData();
    if (userBox != null && userBox.values.isNotEmpty) {
      setState(() {
        currentUsername = userBox.values.first.userName;
      });
    }
  }

  void _fetchArticle() {
    articleBloc.add(FetchArticleEvent(slug: widget.slug));
  }

  void _fetchComments() {
    commentBloc.add(fetchCommentEvent(slug: widget.slug));
  }

  void _toggleFavorite() {
    if (isFavorited) {
      likeBloc.add(RemoveLikeArticleEvent(slug: widget.slug));
    } else {
      likeBloc.add(LikeArticleEvent(slug: widget.slug));
    }
  }

  void _toggleFollow() {
    final username = article?.author?.username;
    if (username == null) return;

    if (isFollowing) {
      followBloc.add(UnFollowUserEvent(username: username));
    } else {
      followBloc.add(FollowUserEvent(username: username));
    }
  }

  void _submitComment() {
    final body = _commentController.text.trim();
    if (body.isEmpty) return;

    addCommentBloc.add(SubmitCommentEvent(
      addCommentModel: AddCommentModel(comment: Comment(body: body)),
      slug: widget.slug,
    ));
  }

  void _deleteComment(String commentId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Comment'),
        content: const Text('Are you sure you want to delete this comment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              commentBloc.add(deleteCommentEvent(
                commentId: commentId,
                slug: widget.slug,
              ));
            },
            child: Text(
              'Delete',
              style: TextStyle(color: AppColors.error500),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteArticle() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Article'),
        content: const Text('Are you sure you want to delete this article? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              articleBloc.add(DeleteArticleEvent(slug: widget.slug));
            },
            child: Text(
              'Delete',
              style: TextStyle(color: AppColors.error500),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToEdit() {
    Navigator.of(context, rootNavigator: true).pushNamed(
      '/article/edit',
      arguments: {'slug': widget.slug},
    );
  }

  void _navigateToProfile(String? username) {
    if (username == null) return;
    Navigator.of(context, rootNavigator: true).pushNamed(
      '/profile',
      arguments: {'username': username},
    );
  }

  @override
  void dispose() {
    articleBloc.close();
    commentBloc.close();
    addCommentBloc.close();
    likeBloc.close();
    followBloc.close();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAuthor = currentUsername != null &&
        article?.author?.username == currentUsername;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: articleBloc),
        BlocProvider.value(value: commentBloc),
        BlocProvider.value(value: addCommentBloc),
        BlocProvider.value(value: likeBloc),
        BlocProvider.value(value: followBloc),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<ArticleBloc, ArticleState>(
            listener: (context, state) {
              if (state is ArticleLoadedState && state.articleModel.isNotEmpty) {
                final loadedArticle = state.articleModel.first.article;
                setState(() {
                  article = loadedArticle;
                  isFollowing = loadedArticle?.author?.following ?? false;
                  isFavorited = loadedArticle?.favorited ?? false;
                  favoritesCount = loadedArticle?.favoritesCount ?? 0;
                });
              } else if (state is ArticleDeleteSuccessState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Article deleted successfully'),
                    backgroundColor: AppColors.primary500,
                  ),
                );
                Navigator.of(context).pop(true); // Return true to indicate refresh needed
              } else if (state is ArticleDeleteErrorState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.msg),
                    backgroundColor: AppColors.error500,
                  ),
                );
              }
            },
          ),
          BlocListener<CommentBloc, CommentState>(
            listener: (context, state) {
              // DeleteCommentSuccessState is handled by auto-refetch in bloc
              if (state is DeleteCommentErrorState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.msg),
                    backgroundColor: AppColors.error500,
                  ),
                );
              }
            },
          ),
          BlocListener<AddCommentBloc, AddCommentState>(
            listener: (context, state) {
              print('[ArticleDetail] AddCommentBloc state: $state');
              if (state is AddCommentSuccessState) {
                print('[ArticleDetail] Comment posted successfully, clearing and refreshing');
                _commentController.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Comment posted'),
                    backgroundColor: AppColors.primary500,
                  ),
                );
                print('[ArticleDetail] Calling _fetchComments()');
                _fetchComments();
              } else if (state is AddCommentErroeState) {
                print('[ArticleDetail] Comment error: ${state.msg}');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.msg),
                    backgroundColor: AppColors.error500,
                  ),
                );
              }
            },
          ),
          BlocListener<LikeBloc, LikeState>(
            listener: (context, state) {
              print('[ArticleDetail] LikeBloc state: $state');
              if (state is LikeSuccessState) {
                print('[ArticleDetail] Like success, updating UI state');
                setState(() {
                  isFavorited = true;
                  favoritesCount++;
                });
                print('[ArticleDetail] UI state updated - isFavorited: $isFavorited, count: $favoritesCount');
              } else if (state is RemoveLikeSuccessState) {
                print('[ArticleDetail] Unlike success, updating UI state');
                setState(() {
                  isFavorited = false;
                  favoritesCount = favoritesCount > 0 ? favoritesCount - 1 : 0;
                });
                print('[ArticleDetail] UI state updated - isFavorited: $isFavorited, count: $favoritesCount');
              } else if (state is LikeErrorState) {
                print('[ArticleDetail] Like error: ${state.msg}');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.msg),
                    backgroundColor: AppColors.error500,
                  ),
                );
              }
            },
          ),
          BlocListener<FollowBloc, FollowState>(
            listener: (context, state) {
              if (state is FollowSuccessState) {
                setState(() {
                  isFollowing = true;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Now following ${article?.author?.username}'),
                    backgroundColor: AppColors.primary500,
                  ),
                );
              } else if (state is UnFollowSuccessState) {
                setState(() {
                  isFollowing = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Unfollowed ${article?.author?.username}'),
                    backgroundColor: AppColors.slate600,
                  ),
                );
              } else if (state is FollowErrorState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.msg),
                    backgroundColor: AppColors.error500,
                  ),
                );
              }
            },
          ),
        ],
        child: Scaffold(
          backgroundColor: AppColors.scaffold_background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              if (isAuthor) ...[
                IconButton(
                  icon: const Icon(Icons.edit, color: AppColors.primary500),
                  onPressed: _navigateToEdit,
                  tooltip: 'Edit article',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.error500),
                  onPressed: _deleteArticle,
                  tooltip: 'Delete article',
                ),
              ],
            ],
          ),
          body: BlocBuilder<ArticleBloc, ArticleState>(
            builder: (context, state) {
              if (state is ArticleLoadingState) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary500,
                  ),
                );
              }

              if (state is ArticleNoInternetState) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off, size: 80, color: AppColors.slate400),
                      const SizedBox(height: 20),
                      const Text(
                        'No Internet Connection',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _fetchArticle,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (state is ArticleErrorState || state is NoArticleState) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 80, color: AppColors.slate400),
                      const SizedBox(height: 20),
                      Text(
                        state is ArticleErrorState
                            ? state.msg
                            : 'Article not found',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Go Back'),
                      ),
                    ],
                  ),
                );
              }

              if (article == null) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary500,
                  ),
                );
              }

              return Stack(
                children: [
                  RefreshIndicator(
                    onRefresh: () async {
                      _fetchArticle();
                      _fetchComments();
                    },
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Article Title
                          Text(
                            article?.title ?? '',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              fontFamily: ThinkFontFamily.robotoBold,
                              color: AppColors.textPrimary,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Author Info
                          AuthorInfoWidget(
                            username: article?.author?.username,
                            image: article?.author?.image,
                            createdAt: article?.createdAt,
                            isFollowing: isFollowing,
                            isCurrentUser: isAuthor,
                            onFollowTap: _toggleFollow,
                            onUsernameTap: () =>
                                _navigateToProfile(article?.author?.username),
                          ),
                          const SizedBox(height: 20),

                          // Action Buttons
                          Row(
                            children: [
                              // Favorite Button
                              OutlinedButton.icon(
                                onPressed: _toggleFavorite,
                                icon: Icon(
                                  isFavorited
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 18,
                                  color: isFavorited
                                      ? AppColors.error500
                                      : AppColors.slate600,
                                ),
                                label: Text(
                                  '$favoritesCount',
                                  style: TextStyle(
                                    color: isFavorited
                                        ? AppColors.error500
                                        : AppColors.slate600,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: isFavorited
                                        ? AppColors.error500
                                        : AppColors.slate300,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Divider
                          const Divider(color: AppColors.divider),
                          const SizedBox(height: 24),

                          // Article Body
                          Text(
                            article?.body ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: ThinkFontFamily.robotoRegular,
                              color: AppColors.textPrimary,
                              height: 1.7,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Tags
                          if (article?.tagList != null &&
                              article!.tagList!.isNotEmpty) ...[
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: article!.tagList!
                                  .map(
                                    (tag) => Chip(
                                      label: Text(
                                        tag,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      backgroundColor: AppColors.slate100,
                                      side: BorderSide.none,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 32),
                          ],

                          // Comments Section
                          const Divider(color: AppColors.divider),
                          const SizedBox(height: 24),

                          Text(
                            'Comments',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: ThinkFontFamily.robotoBold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Add Comment
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              children: [
                                TextField(
                                  controller: _commentController,
                                  maxLines: 3,
                                  decoration: InputDecoration(
                                    hintText: 'Write a comment...',
                                    hintStyle: TextStyle(
                                      color: AppColors.textTertiary,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                        color: AppColors.slate200,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                        color: AppColors.slate200,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                        color: AppColors.primary500,
                                        width: 2,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.all(12),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                BlocBuilder<AddCommentBloc, AddCommentState>(
                                  builder: (context, state) {
                                    final isLoading =
                                        state is AddCommentLoadingState;
                                    return Align(
                                      alignment: Alignment.centerRight,
                                      child: ElevatedButton(
                                        onPressed:
                                            isLoading ? null : _submitComment,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary500,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 24,
                                            vertical: 12,
                                          ),
                                        ),
                                        child: isLoading
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Text('Post Comment'),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Comments List
                          BlocBuilder<CommentBloc, CommentState>(
                            builder: (context, state) {
                              if (state is CommentLoadingState) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(20),
                                    child: CircularProgressIndicator(
                                      color: AppColors.primary500,
                                    ),
                                  ),
                                );
                              }

                              if (state is NoCommentState) {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(40),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.chat_bubble_outline,
                                          size: 48,
                                          color: AppColors.slate300,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'No comments yet',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: AppColors.textTertiary,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Be the first to share your thoughts!',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.textTertiary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              if (state is CommentSuccessState) {
                                final commentsList = state.commentModel;
                                if (commentsList.isEmpty) {
                                  return Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(40),
                                      child: Text(
                                        'No comments to display',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColors.textTertiary,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: commentsList.length,
                                  itemBuilder: (context, index) {
                                    final comment = commentsList[index];
                                    final isOwnComment = currentUsername != null &&
                                        comment.author?.username == currentUsername;

                                    return CommentCard(
                                      comment: comment,
                                      isCurrentUserComment: isOwnComment,
                                      onDelete: () => _deleteComment(comment.id!),
                                      onUsernameTap: () => _navigateToProfile(
                                        comment.author?.username,
                                      ),
                                    );
                                  },
                                );
                              }

                              if (state is CommentErrorState) {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.error_outline,
                                          size: 48,
                                          color: AppColors.error500,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'Failed to load comments',
                                          style: TextStyle(
                                            color: AppColors.error500,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        TextButton(
                                          onPressed: _fetchComments,
                                          child: const Text('Retry'),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              return const SizedBox();
                            },
                          ),
                          // Bottom padding for FAB
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                  // AI Chat Floating Button
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: ArticleChatPopup(
                      slug: widget.slug,
                      articleTitle: article?.title ?? '',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
