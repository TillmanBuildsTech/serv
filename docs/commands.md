# Commands

serv is a single command, `serv`, with a subcommand for each task. Every
subcommand accepts `--help` for a summary of its flags.

```sh
serv --help
serv install --help
```

## Global flags

| Flag | Description |
|---|---|
| `-q`, `--quiet` | Suppress non-essential output, such as the star-this-project message shown by `serv status`. |
| `--help`, `-h` | Show help for a command. |

## Command summary

| Command | Purpose | Needs elevation? |
|---|---|---|
| `install` | Register a new service | Yes |
| `config` | Change an installed service's settings | Yes |
| `start` | Start a service | Usually |
| `stop` | Stop a service | Usually |
| `restart` | Stop, then start a service | Usually |
| `status` | Show a service's state | No |
| `list` | List services on the machine | No |
| `remove` | Unregister a service | Yes |
| `version` | Print serv's version | No |

"Usually" means system-wide services need elevation to control. If you get an
access-denied error, run the command from an elevated shell.

---

## serv install

Registers a new service.

```sh
serv install --exe <path> [flags]
serv install --config <file.yaml>
```

| Flag | Description |
|---|---|
| `--exe <path>` | Program to run as a service. Required unless `--config` provides `executable`. |
| `--name <name>` | Service name. Defaults to the executable's base name. |
| `--args <list>` | Arguments for the program, separated by commas. |
| `--workdir <path>` | Working directory for the program. |
| `--display-name <text>` | Friendly name shown in `services.msc`, `systemctl`, and similar tools. |
| `--description <text>` | Longer description of the service. |
| `--start-type <type>` | `auto`, `manual`, or `delayed`. |
| `--config <file>` | Install from a YAML file. Flags given alongside it override the matching fields. |

**Examples**

```sh
# Minimal
serv install --exe /opt/myapp/myapp --name myapp

# With arguments, a working directory, and manual start
serv install --exe /usr/bin/python3 --name worker \
  --args "-u,/opt/worker/main.py" --workdir /opt/worker --start-type manual

# From a file, overriding the name
serv install --config worker.yaml --name worker-staging
```

**Arguments with commas.** `--args` splits on commas. If an argument
must contain a comma, put it in a YAML file instead, where `arguments` is a
list.

**Output:** `Service "<name>" installed.`

**Errors:**

- `service "<name>" already exists`: a service with that name is already
  installed. Run `serv remove <name>` first, or pick another name.
- `access denied — this operation requires running as Administrator`: run the
  command from an elevated shell.

---

## serv config

Updates an installed service. It takes the same flags as `install`, except
`--config`, and only changes the fields you pass.

```sh
serv config <name> [flags]
```

```sh
serv config myapp --start-type manual
serv config myapp --args "--port,9090"
serv config myapp --display-name "My App (staging)"
```

Changes are saved immediately and take effect the next time the service
starts. Run `serv restart <name>` to apply them to a running service.

Settings that have no flag, such as `environment`, `hooks`, `log_rotation`,
`stop_method`, and `restart`, can only be changed by editing the stored
configuration file or reinstalling with `--config`. See
[Where config lives](configuration.md).

---

## serv start, stop, restart

Control a service that is already installed.

```sh
serv start <name>
serv stop <name>
serv restart <name>
```

`stop` runs the [shutdown sequence](concepts.md). It reports success only
after the service has actually stopped.

`restart` stops the service, waits for it to finish stopping, and starts it
again. Use it after changing configuration.

---

## serv status

Shows one service's state, PID, uptime, and configuration location.

```sh
serv status <name>
```

```
Name:   myapp
State:  running
PID:    12345
Uptime: 1m30s
Exe:    /opt/myapp/myapp
Config: /etc/serv/myapp/config.yaml
```

| Field | Meaning |
|---|---|
| `State` | The service's current state, as reported by the platform. Common values are `running` and `stopped`. |
| `PID` | Process ID of the running child, or `0` if not running. |
| `Uptime` | How long the child has been running. `-` when there is no running process. |
| `Exe` | The configured executable. Shown when serv has a configuration for the service. |
| `Config` | Path to the configuration serv stores for the service. |

On Windows, the platform adds further detail lines. When the state is
`paused`, serv adds a note: the process keeps exiting, and serv is restarting
it with backoff between attempts.

Use `--quiet` to hide the star-this-project line at the bottom.

---

## serv list

Lists every service on the machine.

```sh
serv list
```

```
NAME    STATE    PID     DISPLAY NAME
myapp   running  12345   My Application
worker  stopped  0       worker
```

Prints `No services found.` when the machine has none.

---

## serv remove

Unregisters a service and deletes serv's stored configuration for it.

```sh
serv remove <name>
```

Removal stops the service first if it is running. It does **not** delete your
program, its data, or the log files it wrote.

**Output:** `Service "<name>" removed.`

---

## serv version

```sh
serv version
```

Prints `serv version` followed by the version number.

---

## Service names

Names are checked before any command runs:

- `install`, `config`, `remove`: a name must start with a letter or digit and
  contain only letters, digits, `.`, `_`, and `-`, up to 256 characters.
- `start`, `stop`, `restart`, `status`: names are checked to block dangerous
  values such as `..`, path separators, and a leading `-`. These commands still
  work with services serv did not install.

---

## Internal command

serv also has a `run` command that the operating system's service manager uses
to launch a service. You don't run it yourself. Use `serv start` instead.
