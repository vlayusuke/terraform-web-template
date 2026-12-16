import logging
import os
from urllib.request import urlopen

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def canary_handler(event, context):
    url = os.environ["TARGET_URL"]
    with urlopen(url, timeout=30) as response:
        if not 200 <= response.status < 300:
            raise RuntimeError(f"Top page returned HTTP {response.status}")
    logger.info("Top page returned a successful HTTP response.")
