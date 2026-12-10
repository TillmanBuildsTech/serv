# Troubleshooting

Start with `serv status <name>`. Its `State`, `PID`, and `Config` lines usually
point at the cause.

## Quick checks

| Symptom | Likely cause | Go to |
|---|---|---|
| `access denied — this operation requires running as Administrator` | Shell is not elevated | Permission errors |
| `service "<name>" already exists` | A service with that name is installed | Name already exists |
| `service "<name>" not found` | Name is wrong, or the service was removed | Service not found |
| `State: stopped` right after `start` | The program exits immediately | Service stops right away |
| `State: paused` | The program keeps crashing and serv is backing off | Crash loop |
| Config changes have no effect | Service was not restarted | Changes don't apply |
| Log files are empty | Output not configured or buffered | Logs are empty |
| `serv status` shows `Config: ... (error: ...)` | The stored config is invalid | Invalid stored config |

## Permission errors

Install, remove, and configure services require elevation. On Windows, open
PowerShell or Command Prompt with **Run as administrator**. On Linux and macOS,
prefix the command with `sudo`.

`start`, `stop`, and `restart` on a system service usually need the same
elevation. If one fails with an access error, run it elevated.

## Name already exists

```
service "myapp" already exists
```

Each service name must be unique on the machine. Either:

- Use a different name: `serv install --exe ... --name myapp2`
- Remove the existing service: `serv remove myapp`, then install again

Be careful with removal. It deletes the stored configuration, not your program.

## Service not found

Check the spelling with `serv list`. `start`, `stop`, and `restart` can also
control services that serv did not install. `remove` only works on services
serv installed.

## Service stops right away

If `State` goes to `stopped` shortly after `serv start`, the program itself is
exiting. Restarts follow the `restart` settings, and an `exit_actions` entry
(such as `exit` or `ignore`) for the program's exit code can stop them.

1. Run the program by hand, with the same arguments and working directory, and
   check what it prints.
2. Make sure `executable` is a real, launchable program. For scripts, point
   `executable` at the interpreter and pass the script as an argument. Don't
   use shorthand like `npm start` (see [Configuration examples](configuration.md)).
3. Check the paths. Prefer absolute paths for `executable`, `working_directory`,
   and log files, since a service doesn't run from your shell's directory.
4. Look at the log files, if you configured `stdout` and `stderr`.
5. If you have a `pre-start` hook that exits non-zero, the start is aborted on
   purpose. See [Lifecycle hooks](hooks.md).

## Crash loop (paused)

On Windows, `State: paused` means the program keeps exiting and serv is waiting
between attempts. Backoff grows up to `restart.throttle_cap` (5 minutes by
default).

To diagnose:

1. Read the log files at `stdout` and `stderr`.
2. Fix the underlying problem, such as a missing file, a bad setting, or a port
   already in use.
3. Run `serv restart <name>` to start fresh.

To stop the restarts while you investigate, run `serv stop <name>`.

## Changes don't apply

`serv config` saves the new configuration, but a running service keeps using
its old settings until it starts again. Run:

```sh
serv restart myapp
```

Changes to a service's executable or arguments always need a restart.

## Logs are empty

- **Not configured.** If `stdout` and `stderr` are unset, output is discarded.
  Set both to file paths in your configuration.
- **Permissions.** The log directory must exist, and the account the service
  runs as needs write access to it. On Windows, the default is `LocalSystem`.
  Grant it access to the directory, or use a path it can write.
- **Output buffering.** Many runtimes buffer output when it isn't a terminal.
  For Python, add `-u` and set `PYTHONUNBUFFERED=1`. See the
  [Python example](configuration.md).

## Invalid stored config

`serv status` reports `Config: <path> (error: ...)` when the stored file can't be
read or parsed. Reinstall the service from a known-good YAML file:

```sh
serv remove myapp
serv install --config myapp.yaml
```

Or fix the file and run `serv restart myapp`.

## Stop or restart seems to hang

serv waits for each shutdown stage's timeout before escalating. A program that
ignores Ctrl+C or SIGTERM is forced to exit once those timeouts pass. The
timeouts are set in `stop_method`.

If shutdown takes much longer than expected:

- Make sure your program handles the shutdown signal and exits promptly.
- Tune `stop_method` timeouts if your program needs more time to flush data.
- Check that `kill_process_tree` is `true` if the program starts helpers that
  might survive.

## Services run as the wrong user

On Windows, the default account is `LocalSystem`. Set `account` to choose a
different one. See [Platform notes](platforms.md).

On macOS, a LaunchDaemon runs as root and a LaunchAgent runs as the user who
installed it. See [Platform notes](platforms.md).

## Getting more help

- Search the [Changelog](https://github.com/TillmanBuildsTech/serv/blob/main/CHANGELOG.md)
  to see whether a fix shipped in a newer version. Run `serv version` to check
  yours.
- Open an issue on [GitHub](https://github.com/TillmanBuildsTech/serv/issues)
  with the output of `serv status <name>`, your OS, your configuration with
  secrets removed, and the relevant log lines.
