# Platform notes

serv presents the same commands and the same YAML file on every platform. Under
the hood it uses each operating system's own service manager, so some details
differ. This page lists those differences.

## At a glance

| | Windows | Linux | macOS |
|---|---|---|---|
| Service manager | Service Control Manager (SCM) | systemd | launchd |
| Installed as | Windows service | `/etc/systemd/system/*.service` unit | LaunchDaemon (system) or LaunchAgent (user) |
| Install and remove need | Administrator | root (`sudo`) | root (`sudo`), except user-level services |
| Config stored in | `%PROGRAMDATA%\serv\<name>\config.yaml` | `/etc/serv/<name>/config.yaml` | `~/Library/Application Support/serv/<name>/config.yaml` |
| `account` setting | Windows account the service runs as | `type: user` sets the run-as user (`User=`) | `type: user` installs a LaunchAgent for the invoking user |
| Stop sequence | Console Ctrl+C → close → thread quit → terminate | SIGTERM → SIGKILL | SIGTERM → SIGKILL |
| `start_type: delayed` | Delayed auto-start | Same as `auto` | Same as `auto` |
| `recovery` (SCM failure actions) | Supported | Not applicable | Not applicable |
| Process-tree kill | Supported | Supported | Supported |

## Windows

### Running as Administrator

Install, remove, and configure services from an **Administrator** PowerShell or
Command Prompt. Without elevation, serv reports:

```
access denied — this operation requires running as Administrator
```

### Choosing the account

By default, the service runs as **LocalSystem**, the most privileged built-in
account. Use the `account` setting to run it under a less privileged identity:

```yaml
account:
  type: local_service        # or network_service, or user
```

To use a specific user, set `type: user` with a username and password. serv
grants that account the **Log on as a service** right automatically. A virtual
service account needs no password:

```yaml
account:
  type: user
  username: 'NT SERVICE\myapp'
```

The virtual account is useful when your program needs to read or write files
without a password stored in configuration.

### Delayed start

`start_type: delayed` starts the service shortly after boot, once the other
automatic services have started. On Linux and macOS, `delayed` behaves like
`auto`.

### Failure recovery

The [`recovery`](configuration.md) block configures the Windows SCM's own
recovery actions for the serv process. These are visible in `services.msc` on
the service's Recovery tab. They are separate from `restart`, which restarts
your program inside serv.

### Viewing the service

The service appears in `services.msc` under its display name (or its name if
you didn't set one). `sc query <name>` also works.

## Linux

### Installation and privileges

`serv install` writes a systemd unit named `serv-<name>.service` to
`/etc/systemd/system/` and reloads systemd. Run install, config, and remove
with `sudo`.

```sh
sudo serv install --config myapp.yaml
sudo systemctl status serv-myapp.service
```

The unit starts serv, which starts your program. Restart behavior for your
program is handled by serv's own [restart settings](configuration.md), not by
systemd.

### Running as another user

Set `account.type: user` and a `username` to run the service as that user. serv
writes the username into the unit as `User=`:

```yaml
account:
  type: user
  username: myapp
```

### Logs

Use `stdout` and `stderr` in your configuration to write your program's output
to files. serv captures that output itself, so it does not appear in the
systemd journal unless you configure it to.

## macOS

### Daemons and agents

serv installs a **LaunchDaemon** by default. It runs at boot, system-wide, as
root, and needs `sudo` to install.

Setting `account.type: user` installs a **LaunchAgent** instead. It is written to
the installing user's `~/Library/LaunchAgents` and runs in that user's session,
so it only runs while that user is logged in. No `sudo` is needed for
user-level services.

```yaml
account:
  type: user
```

### Locating config

Config is stored under the home directory of the user running `serv install`:

```
~/Library/Application Support/serv/<name>/config.yaml
```

If you install with `sudo`, that home directory is often `/var/root`. Commands
run later as your normal user will then look in a different place and may
report `not found`. Set `SERV_CONFIG_DIR` to a shared directory, or run serv
commands with the same user that installed the service. See
[Where config lives](configuration.md).

### Restart

`serv restart` uses `launchctl kickstart -k`, which restarts the job cleanly
in one step.

## Process trees on every platform

With `kill_process_tree: true` (the default), stopping or restarting a service
kills the whole descendant process tree. This matters most for programs that
start helpers:

- Node.js apps run through `npm` or `npm.cmd`
- Shell scripts that launch other programs
- Java or .NET launchers that spawn child processes

For these, the default setting avoids orphaned processes. See
[Concepts](concepts.md).
