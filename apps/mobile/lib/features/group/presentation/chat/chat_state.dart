// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

part of 'chat_bloc.dart';

/// State emitted by [ChatBloc].
@freezed
abstract class ChatState with _$ChatState {
  /// Creates a [ChatState].
  ///
  /// [errorKey] is a one-shot snack key, set only when a message really
  /// failed (`group_chat_failed`) or was rate limited
  /// (`group_chat_too_fast`). [failure] is the last load or send failure;
  /// with no [messages] it means the thread could not be loaded.
  const factory ChatState({
    @Default(<ChatMessage>[]) List<ChatMessage> messages,
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingOlder,
    @Default(true) bool hasMore,
    String? nextBefore,
    String? errorKey,
    AppFailure? failure,
  }) = _ChatState;
}
