import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/auth_repository.dart';
import '../../../core/app_config.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repo;

  AuthCubit(this._repo) : super(AuthInitial());

  Future<void> signIn(String email, String password) async {
    emit(AuthLoading());
    try {
      final role = await _repo.signIn(email, password);
      emit(AuthSuccess(role: role));
    } catch (e) {
      emit(AuthError(message: _mapError(e.toString())));
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    emit(AuthInitial());
  }

  String _mapError(String error) {
    if (error.contains('user-not-found') || error.contains('wrong-password')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
    }
    if (error.contains('too-many-requests')) {
      return 'تم تجاوز عدد المحاولات، يرجى الانتظار';
    }
    return 'حدث خطأ، يرجى المحاولة مرة أخرى';
  }
}
