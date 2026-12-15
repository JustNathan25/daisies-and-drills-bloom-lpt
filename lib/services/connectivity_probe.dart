export 'connectivity_probe_stub.dart'
    if (dart.library.io) 'connectivity_probe_io.dart'
    if (dart.library.js_interop) 'connectivity_probe_web.dart';
