import 'dart:async';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/services/profile_service.dart';

part 'profile_setup_event.dart';
part 'profile_setup_state.dart';

class ProfileSetupBloc extends Bloc<ProfileSetupEvent, ProfileSetupState> {
  final ProfileService profileService;

  ProfileSetupBloc({required AuthBloc authBloc})
    : profileService = ProfileService(authBloc: authBloc),
      super(ProfileSetupInitial()) {
    on<RequestOtpEvent>(_onRequestOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<CompleteProfileEvent>(_onCompleteProfile);
  }

  Future<void> _onRequestOtp(
    RequestOtpEvent event,
    Emitter<ProfileSetupState> emit,
  ) async {
    emit(ProfileSetupLoading());
    try {
      await ProfileService.sendOtp(event.phoneNumber);
      emit(OtpSent());
    } catch (e) {
      emit(ProfileSetupFailure(e.toString()));
    }
  }

  Future<void> _onVerifyOtp(
    VerifyOtpEvent event,
    Emitter<ProfileSetupState> emit,
  ) async {
    emit(ProfileSetupLoading());
    try {
      await ProfileService.verifyOtp(event.phoneNumber, event.otp);
      emit(OtpVerified());
    } catch (e) {
      emit(ProfileSetupFailure(e.toString()));
    }
  }

  Future<void> _onCompleteProfile(
    CompleteProfileEvent event,
    Emitter<ProfileSetupState> emit,
  ) async {
    emit(ProfileSetupLoading());
    try {
      // Upload profile photo if provided
      if (event.profilePhoto != null) {
        final uploadedPic = await ProfileService.uploadProfilePic(
          event.profilePhoto!,
        );
        event.data["profilepic"] = uploadedPic["profilepic"] ?? "";
      }

      // Upload photo ID if provided
      if (event.photoId != null) {
        final uploadedId = await ProfileService.uploadPhotoId(event.photoId!);
        event.data["photoidurl"] = uploadedId["photoidurl"] ?? "";
      }
      debugPrint("User Profile Data: ${event.data}");
      await profileService.completeProfile(event.data);
      emit(ProfileSetupSuccess());
    } catch (e) {
      emit(ProfileSetupFailure(e.toString()));
    }
  }
}
