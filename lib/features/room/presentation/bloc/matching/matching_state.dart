import '../../../domain/entities/ai_models.dart';

abstract class MatchingState {}

class MatchingInitial extends MatchingState {}

class MatchingLoading extends MatchingState {}

class RoommateMatchingSuccess extends MatchingState {
  final List<RoommateMatchEntity> roommates;
  RoommateMatchingSuccess(this.roommates);
}

class MatchingFailure extends MatchingState {
  final String error;
  MatchingFailure(this.error);
}
