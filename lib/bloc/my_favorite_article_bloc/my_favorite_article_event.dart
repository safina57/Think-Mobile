import 'package:equatable/equatable.dart';

abstract class MyFavoriteArticlesEvent extends Equatable {}

class FetchMyFavoriteArticlesEvent extends MyFavoriteArticlesEvent {
  final String? username; // If null, fetch current user's favorited articles
  FetchMyFavoriteArticlesEvent({this.username});

  @override
  List<Object?> get props => [username];
}

class FetchNextMyFavoriteArticlesEvent extends MyFavoriteArticlesEvent {
  @override
  List<Object?> get props => [];
}
