# Unit tests for tf-atom-db-subnet-group-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# They assert on plan-KNOWN values only (the tf-label id string, resource
# count, and input pass-throughs) — never on computed arn/id, which are
# unknown under a mock provider.
#
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose

mock_provider "aws" {}

variables {
  # tf-label context
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module-specific required inputs
  subnet_ids = ["subnet-aaaa1111", "subnet-bbbb2222"]
}

# ---------------------------------------------------------------------------
# Test: module creates the DB subnet group when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = length(aws_db_subnet_group.this) == 1
    error_message = "Expected exactly one aws_db_subnet_group when enabled."
  }

  assert {
    condition     = aws_db_subnet_group.this[0].name == "eg-test-thing"
    error_message = "DB subnet group name must equal the tf-label id 'eg-test-thing'."
  }

  assert {
    condition     = output.name == "eg-test-thing"
    error_message = "Output 'name' must equal the tf-label id 'eg-test-thing'."
  }

  assert {
    condition     = length(aws_db_subnet_group.this[0].subnet_ids) == 2
    error_message = "DB subnet group must receive the two provided subnet IDs."
  }
}

# ---------------------------------------------------------------------------
# Test: disabled module creates nothing
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_db_subnet_group.this) == 0
    error_message = "No aws_db_subnet_group should be created when enabled = false."
  }

  assert {
    condition     = output.arn == null
    error_message = "Output 'arn' must be null when the module is disabled."
  }

  assert {
    condition     = output.id == null
    error_message = "Output 'id' must be null when the module is disabled."
  }
}
