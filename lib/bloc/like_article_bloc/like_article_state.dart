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
  LikeSuccessState({required this.msg});
  @override
  List<Object?> get props => [msg];
}

class RemoveLikeSuccessState extends LikeState {
  final String msg;
  RemoveLikeSuccessState({required this.msg});
  @override
  List<Object?> get props => [msg];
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
