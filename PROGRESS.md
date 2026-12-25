# DESYNC engineering progress

The original brief is preserved in DESYNC-Codex-Starter.txt. The sections below are chronological. Later test results supersede early smoke checks.

## Phase 1 — Foundation

- Verified the local Linux editor archive against the official release and extracted Godot 4.7.2 stable in self-contained mode. No system installation.
- Started the template download. There was no existing Godot project or asset inbox.
- Use a persistent application root, a session object, editor-owned area geometry, 60 physics ticks per second and one simulation coordinator.
- Remaining work covers movement, asset verification, the Camp, three mechanics, progression, regression testing and Web delivery.

Headless import passed after allowing local editor sockets. InputMap and physics checks passed (2/2), and the graphical launch used Intel UHD with OpenGL Compatibility. Web smoke test pending the matching template archive.

## Phase 2 — Player controller

- Implemented configurable run, variable jumps, coyote and buffer windows, wall slide and push, and a fractional final dash step. All three advanced moves have separate toggles.
- Godot retained floor contact at vertical walls in the collision fixture. Disabled floor snap and floor blocking on walls for this rectangle-only project, added ground dash support probes and stopped residual velocity into walls.
- 17 checks passed after reproducing and fixing the contact failures. Observed apex about 50.74 px and dash travel 33 px. Region geometry and full movement bypass checks remain for integration.
