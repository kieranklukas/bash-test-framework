#!/bin/bash
# Test script for hello.sh program

# Source the test framework (adjust the path to your setup)
source ../../src/test-framework.sh

# Configure test settings
TEST_PROGRAM="./hello.sh"
TEST_TIMEOUT=1
TEST_TEMP_FILE="hello.output"

# Register cleanup
trap test_cleanup EXIT ERR

# Check if program exists
check_program_exists || exit 1

# Basic tests
print_section "Basic Tests"

# Default output test
run_test "Default Output" "" "Hello, World!"

# Custom name test
run_test "Custom Name" "Alice" "Hello, Alice!"

# Test with empty input - should still produce default output
check_output_pattern "Empty Input" "" "Hello, World!"

# Display test summary and exit
test_summary
exit $?