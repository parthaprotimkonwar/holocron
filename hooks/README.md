# Hooks

Hook scripts that any app can use. None yet.

To add one, put the script here and list it in the harness file's
`project.hooks` map, by event:

```json
"hooks": {
  "PreToolUse": [{ "matcher": "Bash", "script": "<name>.sh" }],
  "Stop": [{ "script": "<name>.sh", "timeout": 30 }]
}
```

`bin/setup-project.sh` wires each one into the app's settings file, never the
user's. A hook that calls an app's own scripts (a verify gate, a PR gate) stays
in that app's repo.
