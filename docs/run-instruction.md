# How to write a run's INSTRUCTION.md

`INSTRUCTION.md` states what a run will do, before it does it. A run that fails
loudly needs no such file. This file is for the run that finishes, reports
success, and produces numbers that mean nothing: the wrong split, a checkpoint
that does not match the architecture, a scheduler the code never applies.

Start from [INSTRUCTION.template.md](INSTRUCTION.template.md). The template is a
starting point, not a form: this page says which sections to keep, drop and add.

## The rules that do not change

- **Write it before the run starts**, in the run's folder, beside `NOTES.md`.
- **Never edit it to match what happened.** What happened goes in `NOTES.md`.
  A run whose two files disagree is telling you something true.
- **A changed plan is a new file.** Write `INSTRUCTION_2.md` beside the first.
  Say which file it replaces and what changed. Leave the first as it was.
- **Every value is the resolved one**: read from the config, the code or the
  data, never a default quoted from memory. Give paths, hashes and counts.
- **Unknown is written `not recorded`.** Never leave a blank, and never guess.
  A plausible guess reads as a record.
- **Say what the code does, not what the config suggests.** If the trainer has
  no scheduler, write "constant learning rate, no scheduler", and name the file
  that shows it. If a wrapper script adds a feature, name the script.
- **Say what you expect to go wrong**, and the measurement behind that. The run
  then confirms it or surprises you, and both are results.
- A probe that runs for under a minute needs no file.

## The layout

```mermaid
flowchart TD
    S["Summary<br/>3 to 5 lines, with cost and the main risk"] --> D["Decisions to check<br/>what a reader approves"]
    D --> W["Warnings<br/>or the line None."]
    W --> R["The record<br/>numbered sections, chosen by run type"]
    R --> O["Outputs and checks<br/>what would make it wrong, cost"]
```

The top three parts are for the reader who reads one screen. The record is for
the reader who must reproduce the run.

- **Summary.** What runs, on what, for what result, on which machine, for how
  long, and the one thing most likely to make it wrong. Never "see below".
- **Decisions to check.** One row per choice that changes the result. The third
  column says where the value came from: `asked`, `default`,
  `changed from <default>`, or `from <file>`. A value that differs from its
  default always gets a row.
- **Warnings.** Each thing that does not stop the run but that the reader
  should weigh, with what it means for the result. Write `None.` when nothing
  applies: a missing section reads as "not checked".

## Which sections the record needs

Keep a section when it changes what the result means. Drop it when the run has
nothing of that kind, and do not leave an empty heading behind. Renumber what
remains.

| Section | From scratch | Fine-tune | New architecture | Design or search | Predict, score, evaluate | Data preparation |
| --- | --- | --- | --- | --- | --- | --- |
| Run identity | keep | keep | keep | keep | keep | keep |
| Stages, with the flowchart | keep | keep | keep | keep | keep | keep |
| What is trained | keep | keep | keep | drop | drop | drop |
| Architecture parameters | keep | only what differs from the parent | keep, in full | drop | drop | drop |
| Data: splits and data use | keep | keep | keep | the inputs searched over | the rows scored | the sources read |
| Training scheme | keep | keep | keep | drop | drop | drop |
| Optimizer | keep | keep | keep | drop | drop | drop |
| Learning rate scheduler | keep | keep | keep | drop | drop | drop |
| Outputs and checks | keep | keep | keep | keep | keep | keep |

Add the sections the run type needs and the template does not have:

| Run type | Sections to add |
| --- | --- |
| Fine-tune | **Parent checkpoint**: path, hash, step, what it was trained on, its validation policy. **What transfers**: which weights load, which are frozen, which start fresh, and how many are trainable. |
| New architecture | **What changed and why**: each changed component against the previous design. **Compatibility**: which existing checkpoints still load. **Sanity checks before the full run**: overfit one batch, parameter count, one forward pass with shapes. |
| Design or search | **Objective, exactly**: what is driven and what is held, in the model's units and in the units the user thinks in. **Whether the target is reachable**, and the score of doing nothing. **Search space and budget**: what may change, the limits, evaluations per item. **Run count**: items x settings x trials, multiplied out. |
| Predict, score, evaluate | **Model identity**: path, hash, what it was trained on, and whether these rows were in its training set. **What is computed**: scores, embeddings or gradients. **The request, exactly**: the arguments as passed, not prose about them. |
| Data preparation | **Sources**: each with path, version and row count. **Transformations, in order**, with the row count after each. **Validation of the output**: schema, counts, duplicates, overlap between splits. |
| A sweep or comparison | **The arms**: one row per arm, with the one thing that differs. **What is held equal**: data, budget, seed. **Which comparison answers the question**, and which arms are only context. |

Invent a section when a run has a risk that none of these covers. Give it a
plain name and put it in the record.

## Section notes

- **Stages.** A Mermaid `flowchart`, one node per stage, an arrow meaning
  "needs the output of". Use the stage names that the jobs, logs and scripts
  use. A run with one stage still gets a diagram.
- **Architecture parameters.** List every field, not the ones you remember.
  Say which other checkpoints this one must stay compatible with.
- **Data.** State the row unit, the holdout rule and the leakage guard. Then
  state what the holdout does **not** guard against, in the section itself.
- **Training scheme.** Give the baseline to beat and the value of chance.
  Multiply out updates per epoch and total updates.
- **Outputs and checks.** Say what the result is compared against, on which
  identical evaluation set. List what would make the run wrong before it
  starts. Label the cost as measured, scaled from a measurement, or a guess.
