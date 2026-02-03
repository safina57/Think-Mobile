import 'package:equatable/equatable.dart';

abstract class FollowState extends Equatable {}

class FollowInitialState extends FollowState {
  @override
  List<Object?> get props => [];
}


class FollowNoInternetState extends FollowState {
  @override
  List<Object?> get props => [];
}

class FollowLoadingState extends FollowState {
  @override
  List<Object?> get props => [];
}

class FollowSuccessState extends FollowState {
  final DateTime timestamp;
  FollowSuccessState() : timestamp = DateTime.now();
  @override
  List<Object?> get props => [timestamp];
}

class UnFollowSuccessState extends FollowState {
  final DateTime timestamp;
  UnFollowSuccessState() : timestamp = DateTime.now();
  @override
  List<Object?> get props => [timestamp];
}

class FollowErrorState extends FollowState {
  String msg;
  FollowErrorState({required this.msg});
  @override
  List<Object?> get props => [this.msg];
  String toString() {
    return msg;
  }
}
