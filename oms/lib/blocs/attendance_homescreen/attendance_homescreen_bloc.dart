import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oms/controllers/services/attendance_service.dart';

part 'attendance_homescreen_event.dart';
part 'attendance_homescreen_state.dart';

class AttendanceHomescreenBloc
    extends Bloc<AttendanceHomescreenEvent, AttendanceHomescreenState> {
  final AttendanceService attendanceService;

  AttendanceHomescreenBloc({required this.attendanceService})
    : super(AttendanceHomescreenInitial()) {
    on<FetchAttendanceHomescreenData>(_onFetchAttendanceHomescreenData);
  }

  Future<void> _onFetchAttendanceHomescreenData(
    FetchAttendanceHomescreenData event,
    Emitter<AttendanceHomescreenState> emit,
  ) async {
    emit(AttendanceHomescreenLoading());
    try {
      final clockedIn = await attendanceService.getClockedInEmployees();
      final clockedOut = await attendanceService.getClockedOutEmployees();
      final notClockedIn = await attendanceService.getNotClockedInEmployees();
      final offlineTime = await attendanceService.getOfflineEmployees(
        (event.period).toString(),
      );

      emit(
        AttendanceHomescreenLoaded(
          clockedIn: clockedIn,
          clockedOut: clockedOut,
          notClockedIn: notClockedIn,
          offlineTime: offlineTime,
        ),
      );
    } catch (e) {
      emit(AttendanceHomescreenError(e.toString()));
    }
  }
}
