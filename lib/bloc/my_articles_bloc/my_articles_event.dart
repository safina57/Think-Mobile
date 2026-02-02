import 'package:equatable/equatable.dart';

abstract class MyArticlesEvent extends Equatable {}

class FetchMyArticlesEvent extends MyArticlesEvent {
  final String? username; // If null, fetch current user's articles
  FetchMyArticlesEvent({this.username});

  @override
  List<Object?> get props => [username];
}

class DeleteMyArticlesEvent extends MyArticlesEvent {
  String slug;
  DeleteMyArticlesEvent({required this.slug});
  @override
  List<Object?> get props => [slug];
}

class FetchNextMyArticlesEvent extends MyArticlesEvent {
  @override
  List<Object?> get props => [];
}
