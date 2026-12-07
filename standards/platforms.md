# FU-PLAT-001 — Platform capability declarations

Every package, skill, and example that claims platform support must declare:
- supported platforms;
- minimum tested Flutter/Dart versions;
- platform-specific dependencies or permissions;
- features that are unavailable or degraded;
- build/test evidence.

Do not assume a plugin supports every Flutter platform. Verify the plugin's current platform declarations and test the actual integration.

A shared Dart API does not imply identical platform behavior.
