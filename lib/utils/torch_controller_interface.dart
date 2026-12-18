/// Platform interface for controlling the device hardware flashlight (torch).
abstract class PlatformTorch {
  /// Passively checks whether a hardware torch may be available.
  Future<bool> checkAvailable();

  /// Acquires the hardware torch and turns it ON.
  /// Returns `true` if the physical flashlight is active, `false` otherwise.
  Future<bool> acquire();

  /// Sets the hardware torch state to [on]. Returns `true` on success.
  Future<bool> setTorch(bool on);

  /// Turns off and releases the hardware torch resources.
  Future<void> release();
}
