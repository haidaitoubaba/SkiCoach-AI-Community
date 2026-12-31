"""Cooperative cancellation scoped to one local analysis worker."""
from contextvars import ContextVar
import subprocess
import threading
import time


class Cancelled(Exception):
    pass


class Control:
    def __init__(self):
        self._guard = threading.Lock()
        self._sealed = False
        self.stop = threading.Event()

    def cancel(self):
        with self._guard:
            if self._sealed:
                return False
            self.stop.set()
            return True

    def seal(self):
        """Choose a single winner between stopping and publishing the report."""
        with self._guard:
            self._sealed = True
            if self.stop.is_set():
                raise Cancelled

    def __enter__(self):
        self._token = _worker.set(self)

    def __exit__(self, kind, value, traceback):
        _worker.reset(self._token)
        # A stop accepted during a failed read still owns the outcome.
        self.seal()


_worker: ContextVar[Control | None] = ContextVar('analysis', default=None)


def checkpoint():
    control = _worker.get()
    if control is not None and control.stop.is_set():
        raise Cancelled


def media(args, *, timeout=None, quiet=False, check=False):
    """Stop only the child owned by this worker, including during transcoding."""
    output = subprocess.DEVNULL if quiet else None
    if _worker.get() is None:
        return subprocess.run(args, timeout=timeout, check=check, stdout=output, stderr=output)
    checkpoint()
    limit = None if timeout is None else time.monotonic() + timeout
    with subprocess.Popen(args, stdin=subprocess.DEVNULL, stdout=output, stderr=output) as child:
        try:
            while True:
                checkpoint()
                if limit is not None and time.monotonic() >= limit:
                    raise subprocess.TimeoutExpired(args, timeout)
                try:
                    code = child.wait(timeout=.12)
                    break
                except subprocess.TimeoutExpired:
                    continue
        finally:
            if child.poll() is None:
                child.terminate()
                try:
                    child.wait(timeout=1)
                except subprocess.TimeoutExpired:
                    child.kill()
                    child.wait()
    result: subprocess.CompletedProcess[bytes] = subprocess.CompletedProcess(args, code)
    if check:
        result.check_returncode()
    return result
