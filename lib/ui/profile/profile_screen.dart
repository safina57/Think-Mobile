import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:think/bloc/follow_bloc/follow_bloc.dart';
import 'package:think/bloc/follow_bloc/follow_event.dart';
import 'package:think/bloc/follow_bloc/follow_state.dart';
import 'package:think/bloc/like_article_bloc/like_article_bloc.dart';
import 'package:think/bloc/like_article_bloc/like_article_event.dart';
import 'package:think/bloc/like_article_bloc/like_article_state.dart';
import 'package:think/bloc/my_articles_bloc/my_articles_bloc.dart';
import 'package:think/bloc/my_articles_bloc/my_articles_event.dart';
import 'package:think/bloc/my_articles_bloc/my_articles_state.dart';
import 'package:think/bloc/my_favorite_article_bloc/my_favorite_article_bloc.dart';
import 'package:think/bloc/my_favorite_article_bloc/my_favorite_article_event.dart';
import 'package:think/bloc/my_favorite_article_bloc/my_favorite_article_state.dart';
import 'package:think/config/hive_store.dart';
import 'package:think/main.dart';
import 'package:think/model/all_article_model.dart';
import 'package:think/model/user_model.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:think/ui/settings/settings_screen.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/widget/profile_header.dart';
import 'package:think/widget/user_avatar.dart';

class ProfileScreen extends StatefulWidget {
  static const profileUrl = '/profile';
  final String? username; // If null, show current user's profile

  const ProfileScreen({Key? key, this.username}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late MyArticlesBloc _myArticlesBloc;
  late MyFavoriteArticlesBloc _myFavoriteArticlesBloc;
  late LikeBloc _likeBloc;
  late FollowBloc _followBloc;
  late ScrollController _articlesScrollController;
  late ScrollController _favoritesScrollController;

  String? currentUsername;
  String? displayUsername;
  String? bio;
  String? imageUrl;
  bool isCurrentUser = true;
  bool isFollowing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final repo = AllArticlesImpl();
    _myArticlesBloc = MyArticlesBloc(repo: repo);
    _myFavoriteArticlesBloc = MyFavoriteArticlesBloc(repo: repo);
    _likeBloc = LikeBloc(repo: repo);
    _followBloc = FollowBloc(repo: repo);
    _articlesScrollController = ScrollController();
    _favoritesScrollController = ScrollController();

    _loadUserData();
    _setupScrollListeners();
  }

  Future<void> _loadUserData() async {
    Box<UserAccessData>? userBox = await hiveStore.isExistUserAccessData();
    if (userBox != null && userBox.values.isNotEmpty) {
      final userData = userBox.values.first;
      setState(() {
        currentUsername = userData.userName;
      });

      if (widget.username == null || widget.username == currentUsername) {
        // Viewing own profile - use cached data
        setState(() {
          displayUsername = userData.userName;
          bio = userData.bio;
          imageUrl = userData.image;
          isCurrentUser = true;
        });
      } else {
        // Viewing another user's profile - fetch from API
        setState(() {
          displayUsername = widget.username;
          isCurrentUser = false;
        });
        await _fetchOtherUserProfile();
      }
    }
    _fetchData();
  }

  Future<void> _fetchOtherUserProfile() async {
    if (widget.username == null) return;
    try {
      final repo = AllArticlesImpl();
      final profile = await repo.getUserProfile(widget.username!);
      if (profile.user != null) {
        setState(() {
          bio = profile.user!.bio;
          imageUrl = profile.user!.image;
          isFollowing = profile.user!.following ?? false;
        });
      }
    } catch (e) {
      // Handle error silently or show a message
    }
  }

  void _fetchData() {
    final targetUsername = isCurrentUser ? null : displayUsername;
    _myArticlesBloc.add(FetchMyArticlesEvent(username: targetUsername));
    _myFavoriteArticlesBloc.add(FetchMyFavoriteArticlesEvent(username: targetUsername));
  }

  void _setupScrollListeners() {
    _articlesScrollController.addListener(() {
      if (_articlesScrollController.position.atEdge &&
          _articlesScrollController.position.pixels ==
              _articlesScrollController.position.maxScrollExtent) {
        _myArticlesBloc.add(FetchNextMyArticlesEvent());
      }
    });

    _favoritesScrollController.addListener(() {
      if (_favoritesScrollController.position.atEdge &&
          _favoritesScrollController.position.pixels ==
              _favoritesScrollController.position.maxScrollExtent) {
        _myFavoriteArticlesBloc.add(FetchNextMyFavoriteArticlesEvent());
      }
    });
  }

  void _toggleFollow() {
    if (displayUsername == null) return;
    if (isFollowing) {
      _followBloc.add(UnFollowUserEvent(username: displayUsername));
    } else {
      _followBloc.add(FollowUserEvent(username: displayUsername));
    }
  }

  void _navigateToSettings() {
    Navigator.of(context, rootNavigator: true).pushNamed(SettingsScreen.settingsUrl).then((value) {
      if (value == true) {
        _loadUserData();
      }
    });
  }

  void _navigateToArticle(String slug) {
    Navigator.of(context, rootNavigator: true).pushNamed(
      '/article/detail',
      arguments: {'slug': slug},
    );
  }

  void _toggleLike(String slug, bool currentlyFavorited) {
    if (currentlyFavorited) {
      _likeBloc.add(RemoveLikeArticleEvent(slug: slug));
    } else {
      _likeBloc.add(LikeArticleEvent(slug: slug));
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _myArticlesBloc.close();
    _myFavoriteArticlesBloc.close();
    _likeBloc.close();
    _followBloc.close();
    _articlesScrollController.dispose();
    _favoritesScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _myArticlesBloc),
        BlocProvider.value(value: _myFavoriteArticlesBloc),
        BlocProvider.value(value: _likeBloc),
        BlocProvider.value(value: _followBloc),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<LikeBloc, LikeState>(
            listener: (context, state) {
              if (state is LikeSuccessState || state is RemoveLikeSuccessState) {
                _fetchData();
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
                    content: Text('Now following $displayUsername'),
                    backgroundColor: AppColors.primary500,
                  ),
                );
              } else if (state is UnFollowSuccessState) {
                setState(() {
                  isFollowing = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Unfollowed $displayUsername'),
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
            title: Text(
              displayUsername ?? 'Profile',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontFamily: ThinkFontFamily.robotoMedium,
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: [
              if (isCurrentUser)
                IconButton(
                  icon: const Icon(Icons.settings, color: AppColors.textPrimary),
                  onPressed: _navigateToSettings,
                ),
            ],
          ),
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: ProfileHeader(
                    username: displayUsername,
                    bio: bio,
                    imageUrl: imageUrl,
                    isCurrentUser: isCurrentUser,
                    isFollowing: isFollowing,
                    onFollowTap: isCurrentUser ? null : _toggleFollow,
                    onSettingsTap: _navigateToSettings,
                  ),
                ),
                SliverPersistentHeader(
                  delegate: _SliverAppBarDelegate(
                    TabBar(
                      controller: _tabController,
                      labelColor: AppColors.primary500,
                      unselectedLabelColor: AppColors.textTertiary,
                      indicatorColor: AppColors.primary500,
                      indicatorWeight: 3,
                      tabs: const [
                        Tab(text: 'My Articles'),
                        Tab(text: 'Favorited'),
                      ],
                    ),
                  ),
                  pinned: true,
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                // My Articles Tab
                _buildMyArticlesTab(),
                // Favorited Articles Tab
                _buildFavoritedArticlesTab(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMyArticlesTab() {
    return BlocBuilder<MyArticlesBloc, MyArticlesState>(
      builder: (context, state) {
        if (state is MyArticlesLoadingState) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary500),
          );
        }

        if (state is NoMyArticlesState) {
          return _buildEmptyState(
            icon: Icons.article_outlined,
            title: 'No articles yet',
            subtitle: isCurrentUser
                ? 'Start writing your first article!'
                : 'This user hasn\'t written any articles yet',
          );
        }

        if (state is MyArticlesLoadedState) {
          return RefreshIndicator(
            onRefresh: () async {
              final targetUsername = isCurrentUser ? null : displayUsername;
              _myArticlesBloc.add(FetchMyArticlesEvent(username: targetUsername));
            },
            child: ListView.builder(
              controller: _articlesScrollController,
              padding: const EdgeInsets.all(16),
              itemCount: state.myArticleslist.length + (state.hasReachedMax ? 0 : 1),
              itemBuilder: (context, index) {
                if (index < state.myArticleslist.length) {
                  return _buildArticleCard(state.myArticleslist[index]);
                }
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary500),
                  ),
                );
              },
            ),
          );
        }

        if (state is MyArticlesNoInternateState) {
          return _buildErrorState('No internet connection', () {
            final targetUsername = isCurrentUser ? null : displayUsername;
            _myArticlesBloc.add(FetchMyArticlesEvent(username: targetUsername));
          });
        }

        if (state is MyArticlesErrorState) {
          return _buildErrorState(state.msg, () {
            final targetUsername = isCurrentUser ? null : displayUsername;
            _myArticlesBloc.add(FetchMyArticlesEvent(username: targetUsername));
          });
        }

        return const SizedBox();
      },
    );
  }

  Widget _buildFavoritedArticlesTab() {
    return BlocBuilder<MyFavoriteArticlesBloc, MyFavoriteArticlesState>(
      builder: (context, state) {
        if (state is MyFavoriteArticlesLoadingState) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary500),
          );
        }

        if (state is NoMyFavoriteArticlesState) {
          return _buildEmptyState(
            icon: Icons.favorite_border,
            title: 'No favorited articles',
            subtitle: isCurrentUser
                ? 'Articles you like will appear here'
                : 'This user hasn\'t favorited any articles yet',
          );
        }

        if (state is MyFavoriteArticlesLoadedStete) {
          return RefreshIndicator(
            onRefresh: () async {
              final targetUsername = isCurrentUser ? null : displayUsername;
              _myFavoriteArticlesBloc.add(FetchMyFavoriteArticlesEvent(username: targetUsername));
            },
            child: ListView.builder(
              controller: _favoritesScrollController,
              padding: const EdgeInsets.all(16),
              itemCount:
                  state.myFavoriteArticleslist.length + (state.hasReachedMax ? 0 : 1),
              itemBuilder: (context, index) {
                if (index < state.myFavoriteArticleslist.length) {
                  return _buildArticleCard(state.myFavoriteArticleslist[index]);
                }
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary500),
                  ),
                );
              },
            ),
          );
        }

        if (state is MyFavoriteArticlesNoInternetState) {
          return _buildErrorState('No internet connection', () {
            final targetUsername = isCurrentUser ? null : displayUsername;
            _myFavoriteArticlesBloc.add(FetchMyFavoriteArticlesEvent(username: targetUsername));
          });
        }

        if (state is MyFavoriteArticlesErrorState) {
          return _buildErrorState(state.msg, () {
            final targetUsername = isCurrentUser ? null : displayUsername;
            _myFavoriteArticlesBloc.add(FetchMyFavoriteArticlesEvent(username: targetUsername));
          });
        }

        return const SizedBox();
      },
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
              // Author info row
              Row(
                children: [
                  UserAvatar(
                    imageUrl: article.author?.image,
                    username: article.author?.username ?? 'Unknown',
                    radius: 18,
                  ),
                  const SizedBox(width: 10),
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
              const SizedBox(height: 12),

              // Title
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

              // Description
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

              // Tags and favorite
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
                                  color: AppColors.slate100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    )
                  else
                    const Spacer(),
                  GestureDetector(
                    onTap: () => _toggleLike(article.slug!, article.favorited),
                    child: Row(
                      children: [
                        Icon(
                          article.favorited
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: article.favorited
                              ? AppColors.error500
                              : AppColors.textTertiary,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${article.favoritesCount ?? 0}',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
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

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: AppColors.slate300,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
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

  Widget _buildErrorState(String message, VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.wifi_off,
            size: 64,
            color: AppColors.slate400,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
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
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Colors.white,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
