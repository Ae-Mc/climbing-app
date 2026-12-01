part of 'user_bloc.dart';

@freezed
sealed class UserEvent with _$UserEvent {
  const factory UserEvent.setTourist(bool isTourist) = UserEventSetTourist;
  const factory UserEvent.fetch() = UserEventFetch;
  const factory UserEvent.initialize() = UserEventInit;
  const factory UserEvent.signIn(String usernameOrEmail, String password) =
      UserEventSignIn;
  const factory UserEvent.signOut() = UserEventSignOut;
  const factory UserEvent.register(UserCreate userCreate) = UserEventRegister;
  const factory UserEvent.forgotPassword(String email) =
      UserEventForgotPassword;
  const factory UserEvent.resetPassword(String token, String password) =
      UserEventResetPassword;
  const factory UserEvent.removeAscent(String id) = UserEventRemoveAscent;
}
