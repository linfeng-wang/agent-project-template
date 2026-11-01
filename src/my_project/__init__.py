"""my_project: TODO one-line package description."""

from __future__ import annotations

import argparse
from collections.abc import Sequence

__version__ = "0.1.0"


def main(argv: Sequence[str] | None = None) -> int:
    """Run the command-line entry point.

    Placeholder until the project has a real entry point. It accepts
    ``--config`` so the new-experiment skill works from day one.

    Args:
        argv: Command-line arguments. Defaults to ``sys.argv[1:]``.

    Returns:
        Process exit code.
    """
    parser = argparse.ArgumentParser(prog="my-project")
    parser.add_argument("--config", help="Path to an experiment config file.")
    args = parser.parse_args(argv)
    config_note = f" (config: {args.config})" if args.config else ""
    print(f"my-project {__version__}: nothing to run yet{config_note}")
    return 0
