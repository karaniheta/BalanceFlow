/// Central switch for BalanceFlow Demo Mode.
///
/// Set [enabled] to `false` to restore live backend API calls and token checks
/// without modifying any screen, BLoC, or production HTTP code.
class DemoConfig {
  DemoConfig._();

  static const bool enabled = true;
}
