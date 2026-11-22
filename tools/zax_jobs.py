"""The jobs limit of the tools that run compiles or workers in parallel (batch RV-11): ZAX_JOBS, default 4, as reimpl/build.sh
(which also takes JOBS, the older name). Several batches share the machine.

    from zax_jobs import zax_jobs   # with tools/ on sys.path
"""
from __future__ import annotations

import os
import sys


def zax_jobs() -> int:
    """ZAX_JOBS, else 4; an exit for anything but a positive number (0 would mean unbounded to xargs)"""
    v = os.environ.get('ZAX_JOBS', '').strip() or '4'
    if not v.isdigit() or int(v) < 1:
        sys.exit(f'ZAX_JOBS must be a positive number, not {v!r}')
    return int(v)
