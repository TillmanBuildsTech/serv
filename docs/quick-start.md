# Quick start

This walks through turning a program into a service, from install to a
running, supervised process. It takes about five minutes.

You need:

- serv installed. See [Installation](installation.md).
- An executable to run. This guide uses `myapp`, but any program works.
- An elevated shell: **Administrator** on Windows, or `sudo` on Linux and macOS.
  Installing services changes system configuration, so serv requires it.

## 1. Check that serv is installed

```sh
serv version
```

You should see `serv version` followed by a version number.

## 2. Install the service

Point `--exe` at your program. serv names the service after the executable
unless you pass `--name`.

**Windows (Administrator PowerShell):**

```powershell
serv install --exe C:\Apps\myapp\myapp.exe --name myapp --workdir C:\Apps\myapp
```

**Linux or macOS:**

```sh
sudo serv install --exe /opt/myapp/myapp --name myapp --workdir /opt/myapp
```

You'll see:

```
Service "myapp" installed.
```

Installing registers the service with your operating system and writes its
configuration to disk. It does not replace or edit your program. See
[Where config lives](configuration.md) for the exact location.

## 3. Start it

```sh
sudo serv start myapp          # Linux / macOS
serv start myapp               # Windows, in an Administrator shell
```

## 4. Check its status

```sh
serv status myapp
```

A healthy service looks like this:

```
Name:   myapp
State:  running
PID:    12345
Uptime: 1m30s
Exe:    /opt/myapp/myapp
Config: /etc/serv/myapp/config.yaml
```

If `State` is not `running`, see [Troubleshooting](troubleshooting.md).

## 5. See all services

```sh
serv list
```

This shows every service on the machine, not only those serv installed:

```
NAME    STATE    PID     DISPLAY NAME
myapp   running  12345   
```

## 6. Stop, restart, or remove it

```sh
serv stop myapp
serv restart myapp
serv remove myapp      # stops the service if needed, then deletes it
```

`remove` deletes the service registration and serv's stored configuration.
It does **not** delete your program or any log files you configured.

## Next: add a real configuration

The flags above are enough for a basic service. For restart policies, log
rotation, environment variables, hooks, or a specific user account, write a
YAML file and install from it:

```yaml
name: myapp
display_name: My Application
description: Example service managed by serv

executable: /opt/myapp/myapp
arguments:
  - --port
  - "8080"
working_directory: /opt/myapp

start_type: auto

stdout: /opt/myapp/logs/stdout.log
stderr: /opt/myapp/logs/stderr.log

log_rotation:
  enabled: true
  max_bytes: 10485760   # 10 MiB
  max_age: 168h         # 7 days

environment:
  APP_ENV: production
```

Install it with:

```sh
sudo serv install --config myapp.yaml
```

Every field is explained in the [Configuration reference](configuration.md).

## Adjust settings later

To change an installed service without editing its file by hand, use
`serv config` with the same flags as `install`:

```sh
sudo serv config myapp --args "--port,9090"
```

Changes apply the next time the service starts. Run `serv restart myapp` to
apply them to a running service.
