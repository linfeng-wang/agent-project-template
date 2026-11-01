---
name: new-experiment
description: Start a new experiment from configs/template.yaml and run it in the background with nohup, logging to logs/<name>.log. Use when the user asks to start, launch or kick off a new experiment, training run or sweep member.
---

# New experiment

Creates `configs/<name>.yaml` from the template, launches the run in the
background so it survives a dropped connection, and tells the user how to
follow it. Replace `<name>` with the experiment name in every command below.

## 1. Pick a name

- Use the name the user gave. Otherwise propose `<yyyymmdd>-<short-topic>`
  (for example `20261101-lr-sweep`) and confirm it before continuing.
- The name must match `^[A-Za-z0-9._-]+$`.
- If `configs/<name>.yaml` or `logs/<name>.log` already exists, stop and ask
  for another name. Never overwrite an earlier experiment.

## 2. Create the config

```bash
mkdir -p logs
cp configs/template.yaml configs/<name>.yaml
```

Edit `configs/<name>.yaml`: set `experiment_name: <name>`, replace every other
`CHANGE_ME`, and apply any overrides the user asked for. Show the user
`diff configs/template.yaml configs/<name>.yaml`.

## 3. Launch in the background

Use the run command from the Commands section of `AGENTS.md`, pointed at the
new config:

```bash
PYTHONUNBUFFERED=1 nohup uv run my-project --config configs/<name>.yaml \
  > logs/<name>.log 2>&1 &
echo "PID: $!"
```

Don't run it in the foreground and don't wait for it to finish.

## 4. Report

After about 10 seconds, show the last 20 lines of `logs/<name>.log` so
start-up errors surface early. Then give the user the name, PID, config path
and these commands:

```bash
tail -f logs/<name>.log   # follow the log (Ctrl-C stops tailing, not the run)
ps -p <pid>               # still running?
kill <pid>                # stop the run
```
