import 'dart:js_interop';

import 'torch_controller_interface.dart';

@JS('by4kTorch')
external _By4kTorchJS? get _by4kTorch;

extension type _By4kTorchJS._(JSObject _) implements JSObject {
  external JSPromise<JSBoolean> checkAvailable();
  external JSPromise<JSBoolean> acquire();
  external JSPromise<JSBoolean> set(JSBoolean on);
  external void release();
}

PlatformTorch createPlatformTorch() => _WebTorch();

class _WebTorch implements PlatformTorch {
  @override
  Future<bool> checkAvailable() async {
    final helper = _by4kTorch;
    if (helper == null) return false;
    try {
      final res = await helper.checkAvailable().toDart;
      return res.toDart;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> acquire() async {
    final helper = _by4kTorch;
    if (helper == null) return false;
    try {
      final res = await helper.acquire().toDart;
      return res.toDart;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> setTorch(bool on) async {
    final helper = _by4kTorch;
    if (helper == null) return false;
    try {
      final res = await helper.set(on.toJS).toDart;
      return res.toDart;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> release() async {
    try {
      _by4kTorch?.release();
    } catch (_) {
      // Ignore release errors.
    }
  }
}
