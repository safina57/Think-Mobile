import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:think/bloc/feed_bloc/feed_bloc_screen.dart';
import 'package:think/bloc/feed_bloc/feed_event.dart';
import 'package:think/bloc/feed_bloc/feed_state.dart';
import 'package:think/bloc/like_article_bloc/like_article_bloc.dart';
import 'package:think/bloc/like_article_bloc/like_article_event.dart';
import 'package:think/bloc/like_article_bloc/like_article_state.dart';
import 'package:think/config/constant.dart';
import 'package:think/main.dart';
import 'package:think/model/all_article_model.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/utils/theme_container.dart';
import 'package:think/widget/user_avatar.dart';

class YourFeedScreen extends StatefulWidget {
  static const yourFeedUrl = '/yourFeed';
  const YourFeedScreen({super.key});

  @override
  State<YourFeedScreen> createState() => _YourFeedScreenState();
}

class _YourFeedScreenState extends State<YourFeedScreen> {
  bool isNoInternet = false;
  late FeedBloc feedBloc;
  late LikeBloc likeBloc;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    feedBloc = context.read<FeedBloc>();
    likeBloc = LikeBloc(repo: AllArticlesImpl());
    feedBloc.add(FetchFeedEvent());

    _scrollController.addListener(() async {
      if (_scrollController.position.atEdge &&
          _scrollController.position.pixels ==
              _scrollController.position.maxScrollExtent) {
        feedBloc.add(FetchNextFeedEvent());
      }
    });
  }

  void onRefreshAll() {
    setState(() {
      isNoInternet = false;
      feedBloc.add(FetchFeedEvent());
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    likeBloc.close();
    super.dispose();
  }

  void _toggleLike(String slug, bool currentlyFavorited) {
    if (currentlyFavorited) {
      likeBloc.add(RemoveLikeArticleEvent(slug: slug));
    } else {
      likeBloc.add(LikeArticleEvent(slug: slug));
    }
  }

  void _navigateToArticle(String slug) {
    Navigator.of(context, rootNavigator: true).pushNamed(
      '/article/detail',
      arguments: {'slug': slug},
    ).then((value) {
      if (value == true) {
        onRefreshAll();
      }
    });
  }

  void _navigateToProfile(String? username) {
    if (username == null) return;
    Navigator.of(context, rootNavigator: true).pushNamed(
      '/profile',
      arguments: {'username': username},
    );
  }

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
    return Scaffold(
      backgroundColor: AppColors.scaffold_background,
      body: WillPopScope(
        onWillPop: () async => true,
        child: ThemeContainer(
          child: SafeArea(
            child: BlocProvider<LikeBloc>(
              create: (context) => likeBloc,
              child: BlocListener<LikeBloc, LikeState>(
                listener: (context, likeState) {
                  if (likeState is LikeSuccessState) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Article liked!'),
                        backgroundColor: AppColors.primary500,
                        duration: Duration(seconds: 1),
                      ),
                    );
                    feedBloc.add(FetchFeedEvent());
                  } else if (likeState is RemoveLikeSuccessState) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Article unliked!'),
                        backgroundColor: AppColors.slate600,
                        duration: Duration(seconds: 1),
                      ),
                    );
                    feedBloc.add(FetchFeedEvent());
                  } else if (likeState is LikeErrorState) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(likeState.msg),
                        backgroundColor: AppColors.error500,
                      ),
                    );
                  }
                },
                child: Column(
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.white,
                      child: Row(
                        children: [
                          Icon(
                            Icons.people_outline,
                            color: AppColors.primary500,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Your Feed',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: ThinkFontFamily.robotoMedium,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Articles from people you follow',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Content
                    Expanded(
                      child: BlocConsumer<FeedBloc, FeedState>(
                        listener: (context, state) {
                          if (state is FeedNoInternetState) {
                            setState(() {
                              isNoInternet = true;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text(NO_INTERNET)),
                            );
                          }
                        },
                        builder: (context, state) {
                          if (state is NoFeedState) {
                            return _buildEmptyState();
                          }
                          if (state is FeedLoadingState) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary500,
                              ),
                            );
                          }
                          if (state is FeedLoadedState) {
                            return RefreshIndicator(
                              onRefresh: () {
                                return Future.delayed(
                                    const Duration(seconds: 1), () {
                                  onRefreshAll();
                                });
                              },
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.all(16),
                                itemCount: state.allArticleslist.length +
                                    (state.hasReachedMax ? 0 : 1),
                                itemBuilder: (context, index) {
                                  if (index < state.allArticleslist.length) {
                                    return _buildArticleCard(
                                        state.allArticleslist[index]);
                                  } else {
                                    return const Padding(
                                      padding: EdgeInsets.all(20),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.primary500,
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            );
                          }
                          if (isNoInternet) {
                            return _buildNoInternetState();
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildArticleCard(AllArticlesModel article) {
    return GestureDetector(
      onTap: () => _navigateToArticle(article.slug!),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Author info
              GestureDetector(
                onTap: () => _navigateToProfile(article.author?.username),
                child: Row(
                  children: [
                    UserAvatar(
                      imageUrl: article.author?.image,
                      username: article.author?.username ?? 'Unknown',
                      radius: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            article.author?.username ?? 'Unknown',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              fontFamily: ThinkFontFamily.robotoMedium,
                              color: AppColors.primary600,
                            ),
                          ),
                          Text(
                            _formatDate(article.createdAt),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Article title
              Text(
                article.title ?? '',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: ThinkFontFamily.robotoBold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              // Article description
              Text(
                article.description ?? '',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontFamily: ThinkFontFamily.robotoRegular,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Tags and likes row
              Row(
                children: [
                  if (article.tagList != null && article.tagList!.isNotEmpty)
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: article.tagList!
                            .take(3)
                            .map(
                              (tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primary700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    )
                  else
                    const Spacer(),

                  // Read more link
                  TextButton(
                    onPressed: () => _navigateToArticle(article.slug!),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Read more...',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 13,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Favorite button
                  GestureDetector(
                    onTap: () {
                      if (article.slug != null) {
                        _toggleLike(article.slug!, article.favorited);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: article.favorited
                            ? AppColors.error50
                            : AppColors.slate100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: article.favorited
                              ? AppColors.error500
                              : AppColors.slate200,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            article.favorited
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: article.favorited
                                ? AppColors.error500
                                : AppColors.textTertiary,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${article.favoritesCount ?? 0}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: article.favorited
                                  ? AppColors.error500
                                  : AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: AppColors.slate300,
            ),
            const SizedBox(height: 16),
            Text(
              'No articles yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Follow some users to see their articles here',
              style: TextStyle(
                fontFamily: ThinkFontFamily.robotoRegular,
                fontSize: 14,
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoInternetState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 80, color: AppColors.slate400),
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
            onPressed: onRefreshAll,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary500,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
