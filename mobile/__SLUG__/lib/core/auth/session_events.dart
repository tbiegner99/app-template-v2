import 'dart:async';

/// Something happened to the session that the UI layer should react to.
enum SessionEvent { rejected }

/// In-isolate broadcast of session events. Background isolates have their
/// own instance nobody listens to; they surface a rejection through the
/// persisted `auth.session_ended` marker instead.
class SessionEvents {
  SessionEvents._();

  static final StreamController<SessionEvent> _controller = StreamController<SessionEvent>.broadcast();

  static Stream<SessionEvent> get stream => _controller.stream;

  static void emitRejected() {
    if (!_controller.isClosed) _controller.add(SessionEvent.rejected);
  }
}
