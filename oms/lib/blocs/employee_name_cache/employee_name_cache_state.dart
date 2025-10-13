part of 'employee_name_cache_bloc.dart';

class EmployeeNameCacheState extends Equatable {
  final Map<int, String> names;
  final bool isLoading;

  const EmployeeNameCacheState({this.names = const {}, this.isLoading = false});

  EmployeeNameCacheState copyWith({Map<int, String>? names, bool? isLoading}) {
    return EmployeeNameCacheState(
      names: names ?? this.names,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [names, isLoading];
}
