# Run plan: <fill: run type and name, e.g. "fine-tune, leaf expression head">

<!-- Copy this file into the run folder as INSTRUCTION.md, fill every <fill>,
and write it before the job starts. Do not edit it afterwards to match what
happened: record that in NOTES.md. Where a value is not known, write
"not recorded". docs/run-instruction.md says which sections to keep, drop and
add for this kind of run. Delete this comment and every other comment. -->

## Summary

<fill: 3 to 5 lines. What runs, on what, for what result, on which machine, for
how long and at what cost, and the one thing most likely to make it wrong.>

## Decisions to check

| Decision | Value | Where it came from |
| --- | --- | --- |
| `<fill>` | `<fill>` | `<fill: asked / default / changed from <default> / from <file>>` |

## Warnings

- <fill: each warning, its source, and what it means for the result. Or the single line "None.">

## 1. Run identity

| Field | Value |
| --- | --- |
| Run id | `<fill: the run folder name>` |
| Run type | `<fill: from scratch / fine-tune / new architecture / design / predict / data preparation>` |
| Purpose, one sentence | `<fill>` |
| Launched by | `<fill: session or person>` |
| Code | `<fill: repository and commit>` |
| Config | `<fill: path>` |
| Image or environment | `<fill: registry/repo@sha256:..., pinned by digest, or the lock file>` |
| Machine | `<fill: where it runs, and the hardware>` |
| Parent checkpoint | `<fill: path and hash, or "none, trained from scratch">` |
| Run folder | `<fill: absolute path>` |

## 2. Stages

```mermaid
flowchart LR
    prepare["prepare<br/>build the inputs"] --> train["train<br/>fit the model"]
    train --> evaluate["evaluate<br/>score on held-out rows"]
```

| Stage | Command or script | Runs on | Output |
| --- | --- | --- | --- |
| `<fill>` | `<fill>` | `<fill>` | `<fill>` |

## 3. What is trained

| Property | Value |
| --- | --- |
| Objective | `<fill>` |
| Components trained | `<fill>` |
| Components frozen | `<fill>` |
| Inputs the model sees | `<fill>` |
| Inputs it does not see | `<fill>` |
| Where these are fixed | `<fill: the file and name that set them, so nobody changes them in a run config>` |

## 4. Architecture parameters

<fill: one sentence on which checkpoints this must stay compatible with.>

| Field | Value |
| --- | --- |
| `<fill: every field of the model config>` | `<fill>` |

| Derived | Value |
| --- | --- |
| Trainable parameters | `<fill: counted by the code, not estimated>` |
| Total parameters | `<fill>` |
| Chains with | `<fill: which other run's weights this matches, or "nothing yet">` |

## 5. Data: splits and data use

| Field | Value |
| --- | --- |
| Split file | `<fill: path>` |
| Data files | `<fill: paths, with version or hash>` |
| Train rows | `<fill>` |
| Validation rows | `<fill>` |
| Test rows | `<fill>` |
| Row unit | `<fill: what one row is>` |
| Holdout rule | `<fill: how held-out rows were chosen>` |
| Leakage guard | `<fill: what stops a held-out item appearing in train>` |

**What the holdout does not guard against:** <fill: name it here, not in a footnote>

## 6. Training scheme

| Field | Value |
| --- | --- |
| Loss | `<fill: with the value of chance>` |
| Baseline to beat | `<fill: the method and its score on the same evaluation set>` |
| Max epochs | `<fill>` |
| Batch size | `<fill>` |
| Updates per epoch | `<fill: train rows / batch size>` |
| Max updates | `<fill: epochs x updates per epoch>` |
| Seed | `<fill>` |
| Device | `<fill>` |

### Early stopping

| Field | Value |
| --- | --- |
| Enabled | `<fill: yes or no, and which script implements it>` |
| Monitored quantity | `<fill>` |
| Evaluated | `<fill: how often, and on how many rows>` |
| Patience | `<fill>` |
| `min_delta` | `<fill>` |
| On stop | `<fill: restore best, or keep last>` |

## 7. Optimizer

| Field | Value |
| --- | --- |
| Optimizer | `<fill: and whether it is set in the config or fixed in the code>` |
| Learning rate | `<fill>` |
| Weight decay | `<fill>` |
| Gradient clipping | `<fill: value, or "none">` |
| Other settings | `<fill: or "library defaults, not configurable">` |

## 8. Learning rate scheduler

| Field | Value |
| --- | --- |
| Schedule | `<fill: or "constant learning rate, no scheduler">` |
| Length | `<fill: total updates>` |
| Final value | `<fill>` |
| Warmup | `<fill: steps, or "none">` |
| Stepped per | `<fill: update or epoch>` |
| Implemented in | `<fill: the file that applies it; say so plainly if the trainer does not>` |

## 9. Outputs and checks

| Field | Value |
| --- | --- |
| Checkpoint paths | `<fill>` |
| Metrics file | `<fill>` |
| Log | `<fill>` |
| How the result will be checked | `<fill: checks someone else can run, each true or false>` |
| Compared against | `<fill: which earlier run, on which identical evaluation set>` |

### What would make this run wrong

- <fill: a condition that would invalidate it, and how it would show>
- <fill>

### Cost

| Field | Value |
| --- | --- |
| Expected throughput | `<fill>` |
| Expected wall time | `<fill>` |
| Price | `<fill: per hour, and whether it is a list price>` |
| Estimated cost | `<fill: and whether it is measured, scaled from a measurement, or a guess>` |
