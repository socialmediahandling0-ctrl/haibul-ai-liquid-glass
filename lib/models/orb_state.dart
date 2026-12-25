import 'package:material_ui/material_ui.dart';

/// Operational visual states for the HAIBUL AI centerpiece orb.
enum OrbState {
  idle,
  listening,
  thinking;

  String get label => switch (this) {
        OrbState.idle => 'Idle',
        OrbState.listening => 'Listening',
        OrbState.thinking => 'Thinking',
      };

  String get statusLine => switch (this) {
        OrbState.idle => 'Core standing by • Tap orb to shift state',
        OrbState.listening => 'Voice visual active • Mic backend not connected',
        OrbState.thinking => 'Neural cycle visual • Local preview mode',
      };

  OrbState get next => switch (this) {
        OrbState.idle => OrbState.listening,
        OrbState.listening => OrbState.thinking,
        OrbState.thinking => OrbState.idle,
      };

  IconData get icon => switch (this) {
        OrbState.idle => Icons.blur_circular_rounded,
        OrbState.listening => Icons.graphic_eq_rounded,
        OrbState.thinking => Icons.auto_awesome_rounded,
      };
}
