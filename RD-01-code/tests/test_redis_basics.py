"""
Tests for RD-01: Introducción a Redis - Funciones Básicas

These tests validate your implementation of redis_basics.py.
Run with: pytest tests/test_redis_basics.py -v
"""

import pytest
import sys
from pathlib import Path

# Add src to path for imports
sys.path.insert(0, str(Path(__file__).parent.parent / "src"))

from redis_basics import (
    store_balance,
    get_balance,
    add_transaction,
    get_recent_transactions,
    store_customer_profile,
    get_customer_profile,
)


class TestStoreBalance:
    """Tests for store_balance function."""

    def test_store_balance_creates_key(self, clean_redis):
        """store_balance should create a key with the correct format."""
        store_balance(clean_redis, "ACC-001", 5000.0)
        assert clean_redis.exists("balance:ACC-001")

    def test_store_balance_stores_correct_value(self, clean_redis):
        """store_balance should store the balance as a string."""
        store_balance(clean_redis, "ACC-002", 1234.56)
        stored = clean_redis.get("balance:ACC-002")
        assert float(stored) == 1234.56

    def test_store_balance_overwrites_existing(self, clean_redis):
        """store_balance should overwrite existing balance."""
        store_balance(clean_redis, "ACC-003", 100.0)
        store_balance(clean_redis, "ACC-003", 200.0)
        stored = clean_redis.get("balance:ACC-003")
        assert float(stored) == 200.0


class TestGetBalance:
    """Tests for get_balance function."""

    def test_get_balance_returns_stored_value(self, clean_redis):
        """get_balance should return the stored balance."""
        clean_redis.set("balance:ACC-001", "5000.50")
        result = get_balance(clean_redis, "ACC-001")
        assert result == 5000.50

    def test_get_balance_returns_zero_for_missing(self, clean_redis):
        """get_balance should return 0.0 for non-existent accounts."""
        result = get_balance(clean_redis, "DOES-NOT-EXIST")
        assert result == 0.0

    def test_get_balance_returns_float(self, clean_redis):
        """get_balance should always return a float."""
        clean_redis.set("balance:ACC-002", "100")
        result = get_balance(clean_redis, "ACC-002")
        assert isinstance(result, float)


class TestAddTransaction:
    """Tests for add_transaction function."""

    def test_add_transaction_creates_list(self, clean_redis):
        """add_transaction should create a list key."""
        add_transaction(clean_redis, "ACC-001", "Depósito $100")
        assert clean_redis.type("transactions:ACC-001") == "list"

    def test_add_transaction_returns_count(self, clean_redis):
        """add_transaction should return the total count."""
        count1 = add_transaction(clean_redis, "ACC-001", "T1")
        count2 = add_transaction(clean_redis, "ACC-001", "T2")
        count3 = add_transaction(clean_redis, "ACC-001", "T3")
        assert count1 == 1
        assert count2 == 2
        assert count3 == 3

    def test_add_transaction_appends_to_end(self, clean_redis):
        """add_transaction should append to the end of the list."""
        add_transaction(clean_redis, "ACC-001", "First")
        add_transaction(clean_redis, "ACC-001", "Second")
        add_transaction(clean_redis, "ACC-001", "Third")

        all_transactions = clean_redis.lrange("transactions:ACC-001", 0, -1)
        assert all_transactions == ["First", "Second", "Third"]


class TestGetRecentTransactions:
    """Tests for get_recent_transactions function."""

    def test_get_recent_returns_latest_first(self, clean_redis):
        """get_recent_transactions should return most recent first."""
        clean_redis.rpush("transactions:ACC-001", "T1", "T2", "T3", "T4", "T5")

        result = get_recent_transactions(clean_redis, "ACC-001", 3)

        # Should be reversed: most recent (T5) first
        assert result == ["T5", "T4", "T3"]

    def test_get_recent_default_count(self, clean_redis):
        """get_recent_transactions should default to 5 transactions."""
        clean_redis.rpush("transactions:ACC-001", "T1", "T2", "T3", "T4", "T5", "T6", "T7")

        result = get_recent_transactions(clean_redis, "ACC-001")

        assert len(result) == 5
        assert result[0] == "T7"  # Most recent

    def test_get_recent_returns_empty_for_missing(self, clean_redis):
        """get_recent_transactions should return empty list if no transactions."""
        result = get_recent_transactions(clean_redis, "NO-TRANSACTIONS")
        assert result == []

    def test_get_recent_handles_fewer_than_requested(self, clean_redis):
        """get_recent_transactions should handle fewer transactions than requested."""
        clean_redis.rpush("transactions:ACC-001", "T1", "T2")

        result = get_recent_transactions(clean_redis, "ACC-001", 10)

        assert result == ["T2", "T1"]


class TestStoreCustomerProfile:
    """Tests for store_customer_profile function."""

    def test_store_profile_creates_hash(self, clean_redis):
        """store_customer_profile should create a hash key."""
        profile = {"name": "Juan", "email": "juan@email.com"}
        store_customer_profile(clean_redis, "CUST-001", profile)
        assert clean_redis.type("customer:CUST-001") == "hash"

    def test_store_profile_stores_all_fields(self, clean_redis):
        """store_customer_profile should store all profile fields."""
        profile = {
            "name": "María García",
            "email": "maria@email.com",
            "tier": "Gold",
            "phone": "555-1234"
        }
        store_customer_profile(clean_redis, "CUST-002", profile)

        stored = clean_redis.hgetall("customer:CUST-002")
        assert stored == profile


class TestGetCustomerProfile:
    """Tests for get_customer_profile function."""

    def test_get_profile_returns_stored_data(self, clean_redis):
        """get_customer_profile should return the stored profile."""
        clean_redis.hset("customer:CUST-001", mapping={
            "name": "Juan Pérez",
            "email": "juan@banco.com"
        })

        result = get_customer_profile(clean_redis, "CUST-001")

        assert result == {"name": "Juan Pérez", "email": "juan@banco.com"}

    def test_get_profile_returns_empty_for_missing(self, clean_redis):
        """get_customer_profile should return {} for non-existent customers."""
        result = get_customer_profile(clean_redis, "NO-EXISTE")
        assert result == {}

    def test_get_profile_returns_dict(self, clean_redis):
        """get_customer_profile should always return a dict."""
        result = get_customer_profile(clean_redis, "ANY")
        assert isinstance(result, dict)


class TestIntegration:
    """Integration tests combining multiple functions."""

    def test_full_account_workflow(self, clean_redis):
        """Test a complete account workflow."""
        account = "ACC-FULL-001"

        # Store initial balance
        store_balance(clean_redis, account, 1000.0)
        assert get_balance(clean_redis, account) == 1000.0

        # Add some transactions
        add_transaction(clean_redis, account, "Opening deposit: $1000")
        add_transaction(clean_redis, account, "Purchase: -$50")
        add_transaction(clean_redis, account, "ATM withdrawal: -$100")

        # Check recent transactions
        recent = get_recent_transactions(clean_redis, account, 2)
        assert len(recent) == 2
        assert "ATM withdrawal" in recent[0]

    def test_full_customer_workflow(self, clean_redis):
        """Test a complete customer profile workflow."""
        customer = "CUST-FULL-001"

        # Store profile
        profile = {
            "name": "Test User",
            "email": "test@email.com",
            "tier": "Silver"
        }
        store_customer_profile(clean_redis, customer, profile)

        # Retrieve profile
        stored = get_customer_profile(clean_redis, customer)
        assert stored == profile
