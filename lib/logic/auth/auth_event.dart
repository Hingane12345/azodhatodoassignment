abstract class AuthEvent {}
class AuthStarted extends AuthEvent {}
class AuthSubmitted extends AuthEvent { final String email; final String password; AuthSubmitted(this.email,this.password); }
class AuthLoggedOut extends AuthEvent {}
