# serv documentation

![serv](images/serv-icon-128.png)

**serv runs any long-running program as a background service** — a native
Windows service, a systemd unit on Linux, or a launchd job on macOS — and
keeps it running. You describe the service once, in a small YAML file or a
few command-line flags, and serv does the rest.

It is the modern successor to NSSM, which has not been developed since 2017.

## What serv does for you

- **Installs any executable as a service.** Web servers, bots, workers, Node.js
  apps, Python scripts, Java jars — anything you can run from a terminal.
- **Keeps it running.** If the program crashes or exits, serv restarts it with
  exponential backoff so a crash loop does not hammer the machine.
- **Stops it cleanly.** Shutdown escalates through gentler signals before
  forcing the process to exit, and kills the whole process tree so no orphaned
  children are left behind.
- **Captures logs.** stdout and stderr go to files you choose, with size- and
  age-based rotation.
- **Runs your scripts at key moments.** Lifecycle hooks can run before start,
  after start, before stop, and after exit. A `pre-start` hook can block a start.
- **Works the same everywhere.** One YAML file describes the service on Windows,
  Linux, and macOS. Keep it in version control and reuse it.

## Where to start

| If you want to… | Read |
|---|---|
| Get a service running in a few minutes | [Quick start](quick-start.md) |
| Install serv on your machine | [Installation](installation.md) |
| Understand how serv supervises a process | [Concepts](concepts.md) |
| Look up a command or flag | [Commands](commands.md) |
| Fine-tune restarts, logs, shutdown, or accounts | [Configuration](configuration.md) |
| Run scripts at lifecycle events | [Lifecycle hooks](hooks.md) |
| Understand OS-specific behavior | [Platform notes](platforms.md) |
| Fix a problem | [Troubleshooting](troubleshooting.md) |

## Supported platforms

| Platform | Service manager | Installed as |
|---|---|---|
| Windows | Service Control Manager (SCM) | A Windows service, visible in `services.msc` |
| Linux | systemd | A unit file in `/etc/systemd/system` |
| macOS | launchd | A LaunchDaemon (system-wide) or LaunchAgent (per user) |

## Conventions used in these docs

- Commands are shown for a shell. On Windows, run them from an
  **Administrator** PowerShell or Command Prompt. On Linux and macOS, use
  `sudo` where shown.
- Paths in examples use Windows (`C:\Apps\...`) or Unix (`/opt/...`) style.
  Use whichever matches your system.
- A **service name** is the identifier you pass to commands such as
  `serv start myapp`. It is not the same as the display name shown in
  `services.msc`.
