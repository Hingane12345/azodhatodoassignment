abstract class AuthState {}
class AuthLoading extends AuthState {}
class Authenticated extends AuthState { final String email; Authenticated(this.email); }
class Unauthenticated extends AuthState { final String? error; Unauthenticated({this.error}); }
