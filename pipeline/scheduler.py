import logging
import threading
import time

import sync
import transform

SYNC_INTERVAL = 5
TRANSFORM_INTERVAL = 7

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(threadName)s | %(message)s",
)

logger = logging.getLogger(__name__)


def run_sync():
    while True:
        try:
            logger.info("Running sync...")
            sync.main()
        except Exception:
            logger.exception("Sync failed")

        time.sleep(SYNC_INTERVAL)


def run_transform():
    while True:
        try:
            logger.info("Running transform...")
            transform.main()
        except Exception:
            logger.exception("Transform failed")

        time.sleep(TRANSFORM_INTERVAL)


def main():
    logger.info("Pipeline scheduler started.")

    sync_thread = threading.Thread(
        target=run_sync,
        name="SyncThread",
        daemon=True,
    )

    transform_thread = threading.Thread(
        target=run_transform,
        name="TransformThread",
        daemon=True,
    )

    sync_thread.start()
    transform_thread.start()

    sync_thread.join()
    transform_thread.join()


if __name__ == "__main__":
    main()
