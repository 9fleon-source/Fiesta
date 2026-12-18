import 'package:flutter/foundation.dart';

import 'torch_controller_interface.dart';
import 'torch_controller_native.dart'
    if (dart.library.js_interop) 'torch_controller_web.dart';

/// Serialized controller for the device's physical flashlight (Android & Web PWA)
/// with automatic failure detection for falling back to screen strobe.
class TorchController {
  final PlatformTorch _platform = createPlatformTorch();

  bool _isAcquired = false;
  bool _busy = false;
  bool? _pendingState;
  int _consecutiveFailures = 0;

  bool get isActive => _isAcquired;

  Future<bool> checkInitialAvailability() => _platform.checkAvailable();

  Future<bool> acquireAndTurnOn() async {
    _pendingState = null;
    _consecutiveFailures = 0;
    final ok = await _platform.acquire();
    _isAcquired = ok;
    return ok;
  }

  void setTorchState(bool on, {VoidCallback? onHardwareLost}) {
    if (!_isAcquired) return;
    _pendingState = on;
    if (_busy) return;
    _drainQueue(onHardwareLost: onHardwareLost);
  }

  Future<void> _drainQueue({VoidCallback? onHardwareLost}) async {
    _busy = true;
    try {
      while (_pendingState != null && _isAcquired) {
        final target = _pendingState!;
        _pendingState = null;
        final ok = await _platform.setTorch(target);
        if (!ok && _isAcquired) {
          _consecutiveFailures++;
          if (_consecutiveFailures >= 3) {
            _isAcquired = false;
            _pendingState = null;
            await _platform.release();
            onHardwareLost?.call();
            break;
          }
        } else {
          _consecutiveFailures = 0;
        }
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> release() async {
    _isAcquired = false;
    _pendingState = null;
    _consecutiveFailures = 0;
    await _platform.release();
  }
}
