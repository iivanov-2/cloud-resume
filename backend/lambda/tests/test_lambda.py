import json
import os
import sys
from pathlib import Path
from unittest.mock import MagicMock, patch

import pytest


# Locate the Lambda application source code
LAMBDA_SRC = Path(__file__).resolve().parents[1] / "src"
sys.path.insert(0, str(LAMBDA_SRC))


# Mock boto3 before importing the Lambda module.
# The Lambda creates its DynamoDB client during module import.
with patch("boto3.client") as mock_boto3_client:
    import lambda_function


@pytest.fixture
def mock_dynamodb(monkeypatch):
    """
    Provide a mocked DynamoDB client for each test.
    No real AWS requests are performed.
    """

    mock_client = MagicMock()

    monkeypatch.setattr(lambda_function, "client", mock_client)
    monkeypatch.setenv("DB_NAME", "test-visitor-count")

    return mock_client


def test_successful_counter_increment(mock_dynamodb):
    """
    Verify that Lambda requests a counter increment of 1.
    """

    mock_dynamodb.update_item.return_value = {
        "Attributes": {
            "CountNumber": {
                "N": "42"
            }
        }
    }

    lambda_function.lambda_handler({}, None)

    mock_dynamodb.update_item.assert_called_once()

    call_arguments = mock_dynamodb.update_item.call_args.kwargs

    assert call_arguments["UpdateExpression"] == "ADD CountNumber :inc"

    assert call_arguments["ExpressionAttributeValues"] == {
        ":inc": {"N": "1"}
    }

    assert call_arguments["ReturnValues"] == "UPDATED_NEW"


def test_correct_dynamodb_table(mock_dynamodb):
    """
    Verify that Lambda uses the configured DynamoDB table.
    """

    mock_dynamodb.update_item.return_value = {
        "Attributes": {
            "CountNumber": {
                "N": "42"
            }
        }
    }

    lambda_function.lambda_handler({}, None)

    call_arguments = mock_dynamodb.update_item.call_args.kwargs

    assert call_arguments["TableName"] == "test-visitor-count"

    assert call_arguments["Key"] == {
        "id": {"N": "1"}
    }


def test_correct_lambda_response(mock_dynamodb):
    """
    Verify the HTTP response and returned visitor count.
    """

    mock_dynamodb.update_item.return_value = {
        "Attributes": {
            "CountNumber": {
                "N": "42"
            }
        }
    }

    response = lambda_function.lambda_handler({}, None)

    assert response["statusCode"] == 201

    assert json.loads(response["body"]) == "42"


def test_dynamodb_failure(mock_dynamodb):
    """
    Verify that DynamoDB errors propagate from the handler.

    The current Lambda implementation does not catch
    DynamoDB exceptions.
    """

    mock_dynamodb.update_item.side_effect = RuntimeError(
        "Simulated DynamoDB failure"
    )

    with pytest.raises(
        RuntimeError,
        match="Simulated DynamoDB failure"
    ):
        lambda_function.lambda_handler({}, None)