# hermes-runner

A sidecar image for running [Hermes Agent](https://github.com/NousResearch/hermes-agent)
tool commands in their own container. It is the Hermes image plus `sshd`. The
gateway reaches it through Hermes's SSH terminal backend over `127.0.0.1`, so a
runaway command hits this container's memory limit and the gateway keeps running.

## What the entrypoint does

- Creates one login per Hermes profile, all with the same uid (default 1000):
  - `hermes-default` has home `$HERMES_DATA/home`
  - `hermes-<profile>` has home `$HERMES_DATA/profiles/<profile>/home`

  Separate homes keep Hermes's `~/.hermes` file sync apart per profile.

- Forwards this container's environment to SSH sessions with `SetEnv` and
  `/etc/profile.d`, and sets `HERMES_HOME` for each profile.
- Runs `sshd` with key-only login on `$RUNNER_LISTEN:$RUNNER_PORT`.
  `AcceptEnv` defaults to `*` so that Hermes `env_passthrough` values reach
  the session.

Profiles are read once at start. Restart the container after adding a profile.

## Mounts and settings

| Path / variable                                       | Purpose                                                    |
| ----------------------------------------------------- | ---------------------------------------------------------- |
| `/etc/hermes-runner/ssh_host_ed25519_key`             | Host key (keep it stable: Hermes uses `accept-new`)        |
| `/etc/hermes-runner/authorized_keys`                  | The gateway's public key                                   |
| `/opt/data`                                           | The Hermes data volume, at the same path as in the gateway |
| `HERMES_DATA` (`/opt/data`)                           | Data root                                                  |
| `RUNNER_KEY_DIR` (`/etc/hermes-runner`)               | Where the keys are mounted                                 |
| `RUNNER_LISTEN` (`127.0.0.1`), `RUNNER_PORT` (`2222`) | sshd address                                               |
| `RUNNER_UID` / `RUNNER_GID` (`1000`)                  | uid/gid of the profile logins                              |
| `RUNNER_ACCEPT_ENV` (`*`)                             | sshd `AcceptEnv` patterns                                  |

The container must start as root, because sshd switches to the profile user.

## Hermes profile config

```yaml
terminal:
  backend: ssh
  ssh_host: 127.0.0.1
  ssh_port: 2222
  ssh_user: hermes-<profile>
  ssh_key: /etc/hermes-runner-client/id_ed25519
```

## Releases

Pushing a `vX.Y.Z` tag builds and pushes `ghcr.io/jonmast/hermes-runner`.
