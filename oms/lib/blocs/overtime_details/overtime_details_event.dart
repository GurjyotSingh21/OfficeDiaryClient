part of 'overtime_details_bloc.dart';

abstract class OvertimeDetailEvent {}

class LoadOvertimeStatus extends OvertimeDetailEvent {}

class LoadOvertimeSummary extends OvertimeDetailEvent {}

class OvertimeInRequested extends OvertimeDetailEvent {}

class OvertimeOutRequested extends OvertimeDetailEvent {}
