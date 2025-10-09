part of 'break_bloc.dart';

abstract class BreakState {}

class BreakInitial extends BreakState {}

class BreakLoading extends BreakState {}

class BreakLoaded extends BreakState {
  final List<Map<String, dynamic>> breaks;
  BreakLoaded(this.breaks);
}

class BreakError extends BreakState {
  final String message;
  BreakError(this.message);
}
