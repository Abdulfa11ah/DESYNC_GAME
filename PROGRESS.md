# DESYNC engineering progress

The original brief is preserved in DESYNC-Codex-Starter.txt. The sections below are chronological. Later test results supersede early smoke checks.

## Phase 1 — Foundation

- Verified the local Linux editor archive against the official release and extracted Godot 4.7.2 stable in self-contained mode. No system installation.
- Started the template download. There was no existing Godot project or asset inbox.
- Use a persistent application root, a session object, editor-owned area geometry, 60 physics ticks per second and one simulation coordinator.
- Remaining work covers movement, asset verification, the Camp, three mechanics, progression, regression testing and Web delivery.

Headless import passed after allowing local editor sockets. InputMap and physics checks passed (2/2), and the graphical launch used Intel UHD with OpenGL Compatibility. Web smoke test pending the matching template archive.
