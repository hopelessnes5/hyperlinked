"""Registry inputs. All status and counting rules live in reconstruction.py."""
from reconstruction import METRICS, inventory, summarize

SLUG = 'hyperlinked'
NAME = 'Hyperlinked'
REPO = 'hyperlinked'
TARGETS = (('NFSC', 'docs/progress/functions.json'),)
PATHS = ('src/',) + tuple(path for _, path in TARGETS)


def records(files):
    return inventory(files, TARGETS)


def measure(files, pending=None):
    return summarize(records(files), pending)
