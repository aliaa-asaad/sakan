import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../applicants/data/applicant_model.dart';
import '../../applicants/data/applicant_repository.dart';

part 'applicants_state.dart';

class ApplicantsCubit extends Cubit<ApplicantsState> {
  final ApplicantRepository _repo;

  ApplicantsCubit(this._repo) : super(ApplicantsInitial());

  final List<ApplicantModel> _allApplicants = [];
  DocumentSnapshot? _lastDoc;
  bool _hasMore = true;
  String? _gender;
  String? _status;
  String? _search;

  bool get hasMore => _hasMore;

  void setFilters({String? gender, String? status, String? search}) {
    _gender = gender;
    _status = status;
    _search = search;
    _allApplicants.clear();
    _lastDoc = null;
    _hasMore = true;
    loadMore();
  }

  Future<void> loadMore() async {
    if (!_hasMore) return;
    if (state is ApplicantsLoadingMore) return;

    final isFirst = _allApplicants.isEmpty;
    if (isFirst) {
      emit(ApplicantsLoading());
    } else {
      emit(ApplicantsLoadingMore(applicants: List.from(_allApplicants)));
    }

    try {
      final (items, lastDoc) = await _repo.getApplicants(
        startAfter: _lastDoc,
        gender: _gender,
        status: _status,
        search: _search,
      );

      _allApplicants.addAll(items);
      _lastDoc = lastDoc;
      _hasMore = items.length >= 20;

      emit(ApplicantsLoaded(
        applicants: List.from(_allApplicants),
        hasMore: _hasMore,
      ));
    } catch (e) {
      emit(ApplicantsError(message: e.toString()));
    }
  }

  Future<void> updateStatus(String id, String status, {String? notes}) async {
    await _repo.updateApplicant(id, {
      'status': status,
      if (notes != null) 'adminNotes': notes,
    });
    final idx = _allApplicants.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _allApplicants[idx] = _allApplicants[idx].copyWith(
        status: status,
        adminNotes: notes,
      );
      emit(ApplicantsLoaded(
        applicants: List.from(_allApplicants),
        hasMore: _hasMore,
      ));
    }
  }

  Future<void> deleteApplicant(String id) async {
    await _repo.deleteApplicant(id);
    _allApplicants.removeWhere((a) => a.id == id);
    emit(ApplicantsLoaded(
      applicants: List.from(_allApplicants),
      hasMore: _hasMore,
    ));
  }
}
