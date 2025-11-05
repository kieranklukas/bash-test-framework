#!/bin/bash
# Framework Self-Test
# Tests the test framework functionality itself

# Source the framework
source ../src/test-framework.sh

# Configure for self-testing
TEST_TIMEOUT=2
TEST_TEMP_FILE="self-test.tmp"

# Variables to track self-test results
SELF_TESTS=0
SELF_PASSES=0

# Mock function to simulate a program
mock_program() {
    local cmd="$1"
    
    if [ "$cmd" = "echo" ]; then
        shift
        echo "$@"
        return 0
    elif [ "$cmd" = "fail" ]; then
        return 1
    elif [ "$cmd" = "hang" ]; then
        sleep 10
        return 0
    else
        echo "Unknown command: $cmd"
        return 1
    fi
}

# Self-test function
self_test() {
    local name="$1"
    local expected="$2"
    local actual="$3"
    
    SELF_TESTS=$((SELF_TESTS + 1))
    
    echo -n "Self-Test: $name... "
    if [ "$actual" = "$expected" ]; then
        echo -e "${GREEN}PASS${NC}"
        SELF_PASSES=$((SELF_PASSES + 1))
    else
        echo -e "${RED}FAIL${NC}"
        echo "  Expected: $expected"
        echo "  Actual:   $actual"
    fi
}

# Test the compare_output function
test_compare_output() {
    print_section "Testing compare_output Function"
    
    # Same strings should return 0
    compare_output "hello" "hello"
    self_test "Same strings" "0" "$?"
    
    # Different strings should return 1
    compare_output "hello" "world"
    self_test "Different strings" "1" "$?"
}

# Test the print_result function
test_print_result() {
    print_section "Testing print_result Function"
    
    # Save original values
    local orig_total=$TOTAL_TESTS
    local orig_passed=$PASSED_TESTS
    
    # Reset counters
    TOTAL_TESTS=0
    PASSED_TESTS=0
    
    # Test PASS case
    print_result "Test Name" "PASS" "Message" > /dev/null
    self_test "print_result PASS total" "1" "$TOTAL_TESTS"
    self_test "print_result PASS passed" "1" "$PASSED_TESTS"
    
    # Test FAIL case
    print_result "Test Name" "FAIL" "Message" > /dev/null
    self_test "print_result FAIL total" "2" "$TOTAL_TESTS"
    self_test "print_result FAIL passed" "1" "$PASSED_TESTS"
    
    # Restore original values
    TOTAL_TESTS=$orig_total
    PASSED_TESTS=$orig_passed
}

# Run self-tests
print_section "Test Framework Self-Test"

# Test compare_output
test_compare_output

# Test print_result
test_print_result

# Print self-test summary
print_section "Self-Test Summary"
echo -e "${BLUE}Self-Tests passed: $SELF_PASSES/$SELF_TESTS${NC}"

if [ $SELF_PASSES -eq $SELF_TESTS ]; then
    echo -e "${GREEN}All self-tests passed!${NC}"
    exit 0
else
    echo -e "${RED}$((SELF_TESTS - SELF_PASSES)) self-tests failed!${NC}"
    exit 1
fi