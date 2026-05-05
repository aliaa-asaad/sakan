part of 'applicants_cubit.dart';

abstract class ApplicantsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ApplicantsInitial extends ApplicantsState {}
class ApplicantsLoading extends ApplicantsState {}

class ApplicantsLoadingMore extends ApplicantsState {
  final List<ApplicantModel> applicants;
   ApplicantsLoadingMore({required this.applicants});
  @override
  List<Object?> get props => [applicants];
}

class ApplicantsLoaded extends ApplicantsState {
  final List<ApplicantModel> applicants;
  final bool hasMore;
   ApplicantsLoaded({required this.applicants, required this.hasMore});
  @override
  List<Object?> get props => [applicants, hasMore];
}

class ApplicantsError extends ApplicantsState {
  final String message;
   ApplicantsError({required this.message});
  @override
  List<Object?> get props => [message];
}
