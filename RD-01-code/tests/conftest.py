"""
Pytest configuration for RD-01 Code Lab.
"""

import pytest

# Try to import redis, use fakeredis as fallback for CI
try:
    import redis
    REDIS_AVAILABLE = True
except ImportError:
    REDIS_AVAILABLE = False

try:
    import fakeredis
    FAKEREDIS_AVAILABLE = True
except ImportError:
    FAKEREDIS_AVAILABLE = False


@pytest.fixture
def redis_client():
    """Provide a Redis client for tests.

    Uses real Redis if available and running, otherwise falls back to fakeredis.
    """
    if REDIS_AVAILABLE:
        try:
            # Try to connect to real Redis
            client = redis.Redis(
                host='localhost',
                port=6379,
                decode_responses=True,
                socket_connect_timeout=1
            )
            client.ping()  # Test connection
            yield client
            # Cleanup: delete test keys
            for key in client.keys("balance:*"):
                client.delete(key)
            for key in client.keys("transactions:*"):
                client.delete(key)
            for key in client.keys("customer:*"):
                client.delete(key)
            return
        except (redis.ConnectionError, redis.TimeoutError):
            pass  # Fall through to fakeredis

    if FAKEREDIS_AVAILABLE:
        # Use fakeredis for testing without real Redis
        client = fakeredis.FakeRedis(decode_responses=True)
        yield client
        return

    pytest.skip("Neither Redis nor fakeredis available")


@pytest.fixture
def clean_redis(redis_client):
    """Ensure Redis is clean before each test."""
    # Clear any existing test data
    for pattern in ["balance:*", "transactions:*", "customer:*"]:
        for key in redis_client.keys(pattern):
            redis_client.delete(key)
    return redis_client
