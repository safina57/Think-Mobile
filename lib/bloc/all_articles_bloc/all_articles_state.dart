import 'package:think/model/all_article_model.dart';

abstract class AllArticlesState {}

class AllArticlesInitialState extends AllArticlesState {
  List<Object?> get props => [];
}

class AllArticlesNoInternetState extends AllArticlesState {
  List<Object?> get props => [];
}

class AllArticlesLoadingState extends AllArticlesState {
  List<Object?> get props => [];
}

class NoAllArticlesState extends AllArticlesState {
  List<Object?> get props => [];
}

class AllArticlesLoadedState extends AllArticlesState {
  List<AllArticlesModel> allArticleslist;
  bool hasReachedMax;
  AllArticlesLoadedState({
    required this.allArticleslist,
    this.hasReachedMax = true,
  });
  List<Object?> get props => [allArticleslist, hasReachedMax];
}

class AllArticlesErrorState extends AllArticlesState {
  String? msg;
  AllArticlesErrorState({required this.msg});
  List<Object?> get props => [msg];
}
