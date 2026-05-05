part of 'admin_dashboard_cubit.dart';

abstract class AdminDashboardState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AdminDashboardInitial extends AdminDashboardState {}

class AdminDashboardLoading extends AdminDashboardState {}

class AdminDashboardLoaded extends AdminDashboardState {
  final Map<String, int> stats;
  final Map<String, int> cityStats;

   AdminDashboardLoaded({required this.stats, required this.cityStats});

  @override
  List<Object?> get props => [stats, cityStats];
}

class AdminDashboardError extends AdminDashboardState {
  final String message;
   AdminDashboardError({required this.message});
  @override
  List<Object?> get props => [message];
}
