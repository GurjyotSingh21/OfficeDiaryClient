part of 'profile_setup_bloc.dart';

abstract class ProfileSetupEvent extends Equatable {
  const ProfileSetupEvent();

  @override
  List<Object?> get props => [];
}

class RequestOtpEvent extends ProfileSetupEvent {
  final String phoneNumber;
  const RequestOtpEvent({required this.phoneNumber});

  @override
  List<Object?> get props => [phoneNumber];
}

class VerifyOtpEvent extends ProfileSetupEvent {
  final String phoneNumber;
  final String otp;
  const VerifyOtpEvent({required this.phoneNumber, required this.otp});

  @override
  List<Object?> get props => [phoneNumber, otp];
}

class CompleteProfileEvent extends ProfileSetupEvent {
  final Map<String, dynamic> data;
  final File? profilePhoto;
  final File? photoId;

  const CompleteProfileEvent({
    required this.data,
    this.profilePhoto,
    this.photoId,
  });

  @override
  List<Object?> get props => [data, profilePhoto, photoId];
}
