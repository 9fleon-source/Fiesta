import 'package:torch_light/torch_light.dart';

import 'torch_controller_interface.dart';

PlatformTorch createPlatformTorch() => _NativeTorch();

class _NativeTorch implements PlatformTorch {
  @override
  Future<bool> checkAvailable() async {
    try {
      return await TorchLight.isTorchAvailable();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> acquire() async {
    try {
      final available = await TorchLight.isTorchAvailable();
      if (!available) return false;
      await TorchLight.enableTorch();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> setTorch(bool on) async {
    try {
      if (on) {
        await TorchLight.enableTorch();
      } else {
        await TorchLight.disableTorch();
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> release() async {
    try {
      await TorchLight.disableTorch();
    } catch (_) {
      // Ignore errors when releasing torch on dispose/stop.
    }
  }
}
