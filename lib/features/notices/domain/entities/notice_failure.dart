/// Why a notice request failed, in words the UI can turn into friendly copy.
enum NoticeFailureKind { offline, server, unknown }

/// The only error type that leaves the notice repository. The data layer
/// translates transport errors (Dio, JSON) into this so screens never see
/// raw exceptions.
class NoticeFailure implements Exception {
  const NoticeFailure(this.kind, [this.cause]);

  final NoticeFailureKind kind;

  /// Original error, kept for logs only. Never shown to the user.
  final Object? cause;

  @override
  String toString() => 'NoticeFailure($kind, $cause)';
}
