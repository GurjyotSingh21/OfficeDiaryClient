import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oms/controllers/services/attendance_service.dart';

part 'attendance_event.dart';
part 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceService attendanceService;

  AttendanceBloc({required this.attendanceService})
    : super(AttendanceInitial()) {
    on<FetchAttendanceData>(_onFetchAttendanceData);
    on<FetchClockedIn>(_onFetchClockedIn);
    on<FetchClockedOut>(_onFetchClockedOut);
    on<FetchNotClockedIn>(_onFetchNotClockedIn);
    on<FetchOfflineTime>(_onFetchOfflineTime);
  }

  Future<void> _onFetchAttendanceData(
    FetchAttendanceData event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());
    try {
      final clockedIn = await attendanceService.getClockedInEmployees();
      final clockedOut = await attendanceService.getClockedOutEmployees();
      final notClockedIn = await attendanceService.getNotClockedInEmployees();
      final offlineTime = await attendanceService.getOfflineEmployees(
        (event.period).toString(),
      );

      emit(
        AttendanceLoaded(
          clockedIn: clockedIn,
          clockedOut: clockedOut,
          notClockedIn: notClockedIn,
          offlineTime: offlineTime,
        ),
      );
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  Future<void> _onFetchClockedIn(
    FetchClockedIn event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());
    try {
      final clockedIn = await attendanceService.getClockedInEmployees();
      emit(ClockedInLoaded(clockedIn));
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  Future<void> _onFetchClockedOut(
    FetchClockedOut event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());
    try {
      final clockedOut = await attendanceService.getClockedOutEmployees();
      emit(ClockedOutLoaded(clockedOut));
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  Future<void> _onFetchNotClockedIn(
    FetchNotClockedIn event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());
    try {
      final notClockedIn = await attendanceService.getNotClockedInEmployees();
      emit(NotClockedInLoaded(notClockedIn));
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  Future<void> _onFetchOfflineTime(
    FetchOfflineTime event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());
    try {
      final offlineTime = await attendanceService.getOfflineEmployees(
        event.period.toString(),
      );
      emit(OfflineTimeLoaded(offlineTime));
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }
}
