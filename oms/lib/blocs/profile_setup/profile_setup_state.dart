part of 'profile_setup_bloc.dart';

abstract class ProfileSetupState extends Equatable {
  const ProfileSetupState();

  @override
  List<Object?> get props => [];
}

class ProfileSetupInitial extends ProfileSetupState {}

class ProfileSetupLoading extends ProfileSetupState {}

class OtpSent extends ProfileSetupState {}

class OtpVerified extends ProfileSetupState {}

class ProfileSetupSuccess extends ProfileSetupState {}

class ProfileSetupFailure extends ProfileSetupState {
  final String message;
  const ProfileSetupFailure(this.message);

  @override
  List<Object?> get props => [message];
}
