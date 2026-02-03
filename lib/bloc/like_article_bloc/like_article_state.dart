import 'package:equatable/equatable.dart';

abstract class LikeState extends Equatable {}

class LikeInitialState extends LikeState {
  @override
  List<Object?> get props => [];
}

class LikeNoInternetState extends LikeState {
  @override
  List<Object?> get props => [];
}

class LikeLoadingState extends LikeState {
  @override
  List<Object?> get props => [];
}

class LikeSuccessState extends LikeState {
  final String msg;
  final DateTime timestamp;
  LikeSuccessState({required this.msg}) : timestamp = DateTime.now();
  @override
  List<Object?> get props => [msg, timestamp];
}

class RemoveLikeSuccessState extends LikeState {
  final String msg;
  final DateTime timestamp;
  RemoveLikeSuccessState({required this.msg}) : timestamp = DateTime.now();
  @override
  List<Object?> get props => [msg, timestamp];
  @override
  String toString() {
    return msg;
  }
}

class LikeErrorState extends LikeState {
  final String msg;
  LikeErrorState({required this.msg});
  @override
  List<Object?> get props => [msg];
  @override
  String toString() {
    return msg;
  }
}
