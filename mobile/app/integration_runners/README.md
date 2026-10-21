# Integration runners

On-device Flutter integration suites for `mobile/app`.

| File | Role |
|---|---|
| `run_suites.sh` | Entry point: list / check / run suites |
| `suites.list` | Suite name → `integration_test/*.dart` or `suites/*.sh` |
| `integration_lib.sh` | Shared helpers (device, adb/simctl, marker wait) |
| `suites/` | Host-assisted suite scripts |

```bash
# from mobile/app
integration_runners/run_suites.sh --list
integration_runners/run_suites.sh <device-id>              # all
integration_runners/run_suites.sh <device-id> deep_link_warm
```

Related (not in this folder):

- Linux goldens (any package): `mobile/scripts/linux_goldens.sh`
- Self-hosted Android Actions listener: `scripts/external_android_runner.zsh`

Docs: [Android integration](../../../docs/github-android-integration.md), [External runner](../../../docs/github-external-runner.md).
