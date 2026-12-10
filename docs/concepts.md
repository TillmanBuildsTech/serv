# Concepts

This page explains what serv does behind the scenes. You don't need it to
get started, but it helps when you're deciding how to configure a service or
why it behaved a certain way.

## Services and supervision

A **serv service** wraps one **child process**: the program you want to run.
serv is the supervisor. The operating system's service manager starts serv,
serv starts your program, and serv watches it for as long as the service
runs.

```
Service manager (SCM / systemd / launchd)
  └── serv  (supervisor)
        └── your program  (the child process)
```

Because the service manager only ever starts serv, the restart, shutdown, and
logging behavior you configure applies to your program no matter how it was
started.

## Starting

When a service starts, serv:

1. Runs any `pre-start` [hook](hooks.md). If that hook fails, the child is
   **not** launched and serv retries according to the restart policy.
2. Launches the child with the configured `executable`, `arguments`,
   `working_directory`, and `environment`.
3. Redirects the child's stdout and stderr to the log files you configured.
4. Runs any `post-start` hook.

## Restarting after a crash

When the child exits on its own, serv decides what to do based on the exit
code:

- Codes listed in [`exit_actions`](configuration.md) get the
  action you set: `restart`, `ignore`, `exit`, or `crash`.
- Any other code restarts the child, unless restarts are disabled.

Restarts use **exponential backoff**. The first restart waits `restart.delay`
(1 second by default). Each consecutive failure doubles the wait, up to
`restart.throttle_cap` (5 minutes by default).

The backoff resets once the child stays up for at least `throttle_cap`. So a
program that runs for hours and then crashes gets a quick restart, while one
that crashes immediately over and over backs off.

A stop request interrupts a pending backoff wait immediately.

## Stopping

Stopping is a sequence of escalating steps. serv asks politely first and
forces the process only if it doesn't exit in time.

| Platform | Sequence |
|---|---|
| Windows | Console Ctrl+C → window close → thread quit → terminate |
| Linux and macOS | SIGTERM → SIGKILL |

Each step waits for its own timeout (`stop_method.*_timeout`) before the next
step runs. Well-behaved programs usually exit at the first step, which means
they can flush data and close connections cleanly.

Before stopping, serv runs the `pre-stop` hook. Stopping proceeds even if
that hook fails.

## Process trees

Many programs start helpers: a `npm run` script starts `node`, a shell script
starts other binaries. By default (`kill_process_tree: true`), a stop or
restart kills the whole descendant tree, not just the direct child. This
prevents orphaned helper processes from holding ports or files open.

## Logs

If you set `stdout` and `stderr`, serv captures the child's output into those
files. Set both to the same path to interleave them into one file.

With [`log_rotation`](configuration.md) enabled, a log file
is rotated when it passes `max_bytes` or has been open for `max_age`. The old
file is renamed to a timestamped name next to the active file, such as
`stdout-20260101T120000.log`. Rotation always happens between lines, so a
line is never split across files.

If you don't set `stdout` or `stderr`, the output is discarded.

## Configuration is stored by serv

When you run `serv install`, serv writes the resulting configuration to a
per-OS directory, keyed by the service name. You can change it later with
`serv config`. See [Where config lives](configuration.md).

## Names

A service name must start with a letter or digit and may contain only letters,
digits, `.`, `_`, and `-`, up to 256 characters. The name is used as the
identifier in the service manager, so it must be unique on the machine.
