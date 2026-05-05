import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../applicants/data/applicant_repository.dart';

part 'admin_dashboard_state.dart';

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  final ApplicantRepository _repo;

  AdminDashboardCubit(this._repo) : super(AdminDashboardInitial());

  Future<void> loadDashboard() async {
    emit(AdminDashboardLoading());
    try {
      final stats = await _repo.getDashboardStats();
      final cityStats = await _repo.getStatsByCity();
      emit(AdminDashboardLoaded(stats: stats, cityStats: cityStats));
    } catch (e) {
      emit(AdminDashboardError(message: e.toString()));
    }
  }
}
