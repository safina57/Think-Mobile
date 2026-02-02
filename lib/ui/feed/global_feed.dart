import 'package:think/bloc/all_articles_bloc/all_articles_bloc.dart';
import 'package:think/bloc/all_articles_bloc/all_articles_event.dart';
import 'package:think/bloc/all_articles_bloc/all_articles_state.dart';
import 'package:think/bloc/like_article_bloc/like_article_bloc.dart';
import 'package:think/bloc/like_article_bloc/like_article_event.dart';
import 'package:think/bloc/like_article_bloc/like_article_state.dart';
import 'package:think/config/constant.dart';
import 'package:think/main.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/utils/theme_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GlobalFeedScreen extends StatefulWidget {
  static const globalFeedUrl = '/globalFeed';
  const GlobalFeedScreen({super.key});

  @override
  State<GlobalFeedScreen> createState() => _GlobalFeedScreenState();
}

class _GlobalFeedScreenState extends State<GlobalFeedScreen> {
  bool isNoInternet = false;
  late AllArticlesBloc allArticlesBloc;
  late LikeBloc likeBloc;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    allArticlesBloc = context.read<AllArticlesBloc>();
    likeBloc = LikeBloc(repo: AllArticlesImpl());
    allArticlesBloc.add(FetchAllArticlesEvent());

    _scrollController.addListener(() async {
      if (_scrollController.position.atEdge &&
          _scrollController.position.pixels ==
              _scrollController.position.maxScrollExtent) {
        allArticlesBloc.add(FetchNextAllArticlesEvent());
      }
    });
  }

  void onRefreshAll() {
    setState(() {
      isNoInternet = false;
      allArticlesBloc.add(FetchAllArticlesEvent());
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      SnackBar(
                        content: Text('Article liked!'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 1),
                      ),
                    );
                    // Refresh the feed to update the UI
                    allArticlesBloc.add(FetchAllArticlesEvent());
                  } else if (likeState is RemoveLikeSuccessState) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Article unliked!'),
                        backgroundColor: Colors.orange,
                        duration: Duration(seconds: 1),
                      ),
                    );
                    // Refresh the feed to update the UI
                    allArticlesBloc.add(FetchAllArticlesEvent());
                  } else if (likeState is LikeErrorState) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(likeState.msg),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: BlocConsumer<AllArticlesBloc, AllArticlesState>(
                  listener: (context, state) {
                    if (state is AllArticlesNoInternetState) {
                      setState(() {
                        isNoInternet = true;
                      });
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(NO_INTERNET)));
                    }
                  },
                  builder: (context, state) {
                    if (state is NoAllArticlesState) {
                      return Center(
                        child: Text(
                          "No articles are here... yet.",
                          style: TextStyle(
                            fontFamily: ThinkFontFamily.robotoRegular,
                            fontSize: 16,
                          ),
                        ),
                      );
                    }
                    if (state is AllArticlesLoadingState) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryColor,
                        ),
                      );
                    }
                    if (state is AllArticlesLoadedState) {
                      return RefreshIndicator(
                        onRefresh: () {
                          return Future.delayed(Duration(seconds: 1), () {
                            onRefreshAll();
                          });
                        },
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.all(15),
                          itemCount:
                              state.allArticleslist.length +
                              (state.hasReachedMax ? 0 : 1),
                          itemBuilder: (context, index) {
                            if (index < state.allArticleslist.length) {
                              final article = state.allArticleslist[index];
                              return Card(
                                margin: EdgeInsets.only(bottom: 15),
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Author info
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 20,
                                            backgroundColor:
                                                AppColors.primaryColor,
                                            child: Text(
                                              article.author?.username?[0]
                                                      .toUpperCase() ??
                                                  'A',
                                              style: TextStyle(
                                                color: AppColors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  article.author?.username ??
                                                      'Unknown',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                    fontFamily: ThinkFontFamily
                                                        .robotoBold,
                                                  ),
                                                ),
                                                Text(
                                                  article.createdAt ?? '',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 10),
                                      // Article title
                                      Text(
                                        article.title ?? '',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          fontFamily:
                                              ThinkFontFamily.robotoBold,
                                        ),
                                      ),
                                      SizedBox(height: 5),
                                      // Article description
                                      Text(
                                        article.description ?? '',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[700],
                                          fontFamily:
                                              ThinkFontFamily.robotoRegular,
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 10),
                                      // Tags and likes
                                      Row(
                                        children: [
                                          if (article.tagList != null &&
                                              article.tagList!.isNotEmpty)
                                            Expanded(
                                              child: Wrap(
                                                spacing: 5,
                                                children: article.tagList!
                                                    .take(3)
                                                    .map(
                                                      (tag) => Chip(
                                                        label: Text(
                                                          tag,
                                                          style: TextStyle(
                                                            fontSize: 10,
                                                          ),
                                                        ),
                                                        backgroundColor:
                                                            AppColors
                                                                .primaryColor
                                                                .withOpacity(
                                                                  0.1,
                                                                ),
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 5,
                                                            ),
                                                      ),
                                                    )
                                                    .toList(),
                                              ),
                                            ),
                                          GestureDetector(
                                            onTap: () {
                                              if (article.slug != null) {
                                                _toggleLike(
                                                  article.slug!,
                                                  article.favorited ?? false,
                                                );
                                              }
                                            },
                                            child: Icon(
                                              article.favorited == true
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,
                                              color: article.favorited == true
                                                  ? Colors.red
                                                  : Colors.grey,
                                              size: 20,
                                            ),
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            '${article.favoritesCount ?? 0}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            } else {
                              return Padding(
                                padding: EdgeInsets.all(20),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    }
                    if (isNoInternet) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.wifi_off, size: 80, color: Colors.grey),
                            SizedBox(height: 20),
                            Text(
                              'No Internet Connection',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: onRefreshAll,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColor,
                              ),
                              child: Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }
                    return Container();
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
