import 'package:meta/meta.dart';

@immutable
sealed class PassSelectionEvent {
  const PassSelectionEvent();
}

class PassCardSelected extends PassSelectionEvent {
  const PassCardSelected(this.passId);

  final int passId;
}

class AllocatePassPressed extends PassSelectionEvent {
  const AllocatePassPressed();
}
