import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

part 'create_employee_event.dart';
part 'create_employee_state.dart';

class CreateEmployeeBloc
    extends Bloc<CreateEmployeeEvent, CreateEmployeeState> {
  final FlutterSecureStorage storage;

  CreateEmployeeBloc({required this.storage}) : super(CreateEmployeeInitial()) {
    on<CreateEmployeeRequested>(_onCreateEmployeeRequested);
  }

  Future<void> _onCreateEmployeeRequested(
    CreateEmployeeRequested event,
    Emitter<CreateEmployeeState> emit,
  ) async {
    emit(CreateEmployeeLoading());

    try {
      final token = await storage.read(key: 'jwt_token');
      final response = await http.post(
        Uri.parse(
          'https://oms-shopcardd-server.onrender.com/api/auth/admin/create-user',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "name": event.name,
          "email": event.email,
          "role": event.role,
        }),
      );
      print(
        "Create Emoloyee Response: ${response.statusCode} \n Create Employee Message: ${response.body}",
      );

      if (response.statusCode == 201) {
        final body = jsonDecode(response.body);
        emit(
          CreateEmployeeSuccess(
            email: event.email,
            generatedPassword: body["generated_password"],
          ),
        );
      } else {
        emit(CreateEmployeeFailure("Failed: ${response.body}"));
      }
    } catch (e) {
      emit(CreateEmployeeFailure("Something went wrong: $e"));
    }
  }
}
