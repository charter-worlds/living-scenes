# Security policy

The latest 0.1.x release is supported. Report vulnerabilities through [GitHub private security advisories](https://github.com/charter-worlds/living-scenes/security/advisories/new). Include the version, OS, minimal reproduction and impact. Omit credentials, personal paths and proprietary artwork. We aim to acknowledge within 48 hours, assess within seven days and provide mitigation for confirmed issues within 30 days.

## Trust model

Run the director with trusted scene data. Treat third-party scripts and Godot projects as executable code. The optional game adapter reads a snapshot. Share compiled packets only after reviewing their visible actions and dialogue. The stage resolves references against host-provided bindings.

The default CLI works offline, with no telemetry, daemon, shell command input or credential lookup. Use a standard user account and a fresh writable output directory. Large local files can exhaust memory or disk. Run untrusted projects in an isolated environment.
