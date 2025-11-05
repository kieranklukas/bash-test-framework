#!/bin/bash
# test-framework.sh - A reusable framework for test.sh scripts
# Usage: source path/to/test-framework.sh

###########################################
# CONFIGURATION
###########################################

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default test configuration (can be overridden after sourcing)
TEST_PROGRAM=""            # Path to the program being tested
TEST_TIMEOUT=1             # Default timeout in seconds
TEST_TEMP_FILE="output.tmp" # Temporary file for program output
TEST_EXPECTED_FILE=""      # Path to file containing expected output
TEST_INPUT_FILE=""         # Path to file containing test input

# Test counters
TOTAL_TESTS=0
PASSED_TESTS=0

###########################################
# CORE FUNCTIONS
###########################################

# Function to display usage information
test_framework_usage() {
    cat << EOF
Test Framework Usage:
--------------------
1. Source this file at the top of your test script:
   source /path/to/test-framework.sh

2. Configure test settings:
   TEST_PROGRAM="./your_program"      # Program to test
   TEST_TIMEOUT=2                     # Timeout in seconds
   TEST_TEMP_FILE="your_output.tmp"   # Temp file for output
   TEST_EXPECTED_FILE="expected.txt"  # Expected output file (optional)
   TEST_INPUT_FILE="input.txt"        # Input file (optional)

3. Register cleanup with: 
   trap test_cleanup EXIT ERR

4. Use the built-in functions for testing:
   print_section "Test Section Name"
   print_result "Test Name" "PASS|FAIL" "Message"
   run_test "Test Name" "input" "expected_output"
   check_program_exists
   compare_output "actual" "expected"
   test_summary

See documentation for more advanced functions.
EOF
}

# Function to print test results with color
print_result() {
    local test_name="$1"
    local result="$2"
    local message="$3"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    
    if [ "$result" = "PASS" ]; then
        echo -e "${GREEN}[PASS]${NC} $test_name: $message"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    elif [ "$result" = "TIMEOUT" ]; then
        echo -e "${YELLOW}[TIMEOUT]${NC} $test_name: $message"
    elif [ "$result" = "SKIP" ]; then
        echo -e "${YELLOW}[SKIP]${NC} $test_name: $message"
    else
        echo -e "${RED}[FAIL]${NC} $test_name: $message"
    fi
}

# Function to print test section header
print_section() {
    echo -e "\n${BLUE}=== $1 ===${NC}"
}

# Cleanup function
test_cleanup() {
    if [ -n "$TEST_TEMP_FILE" ] && [ -f "$TEST_TEMP_FILE" ]; then
        rm -f "$TEST_TEMP_FILE"
    fi
}

# Function to check if program exists
check_program_exists() {
    if [ -z "$TEST_PROGRAM" ]; then
        print_section "Configuration Error"
        print_result "Program Configuration" "FAIL" "TEST_PROGRAM variable is not set"
        return 1
    fi
    
    if [ ! -f "$TEST_PROGRAM" ]; then
        print_section "Program Availability"
        print_result "Program Existence" "FAIL" "Program $TEST_PROGRAM not found"
        return 1
    fi
    
    print_result "Program Existence" "PASS" "Program $TEST_PROGRAM found"
    return 0
}

# Function to compare output with expected output
compare_output() {
    local actual="$1"
    local expected="$2"
    
    if [[ "$actual" = "$expected" ]]; then
        return 0
    else
        return 1
    fi
}

# Function to run a simple test
run_test() {
    local test_name="$1"
    local input="$2"
    local expected_output="$3"
    local should_fail="${4:-false}"
    
    if [ -z "$TEST_PROGRAM" ]; then
        print_result "$test_name" "FAIL" "TEST_PROGRAM variable is not set"
        return 1
    fi
    
    local output
    output=$(timeout "$TEST_TIMEOUT" bash -c "echo -e '$input' | '$TEST_PROGRAM'" 2>&1)
    local exit_code=$?
    
    if [ $exit_code -eq 124 ]; then
        print_result "$test_name" "TIMEOUT" "Program timed out after ${TEST_TIMEOUT}s"
        return 1
    fi
    
    if [ "$should_fail" = "true" ]; then
        if [ $exit_code -ne 0 ]; then
            print_result "$test_name" "PASS" "Program failed as expected"
            return 0
        else
            print_result "$test_name" "FAIL" "Program should have failed but returned success"
            return 1
        fi
    else
        if [ $exit_code -ne 0 ]; then
            print_result "$test_name" "FAIL" "Program exited with code $exit_code"
            return 1
        fi
        
        if [ -n "$expected_output" ]; then
            if [[ "$output" == *"$expected_output"* ]]; then
                print_result "$test_name" "PASS" "Expected output found"
                return 0
            else
                print_result "$test_name" "FAIL" "Expected '$expected_output' not found in output"
                echo "Actual output was: $output"
                return 1
            fi
        else
            print_result "$test_name" "PASS" "Program executed successfully"
            return 0
        fi
    fi
}

# Run test using file input/output
run_file_test() {
    local test_name="$1"
    local input_file="$2"
    local expected_file="$3"
    
    if [ -z "$TEST_PROGRAM" ]; then
        print_result "$test_name" "FAIL" "TEST_PROGRAM variable is not set"
        return 1
    fi
    
    if [ -n "$input_file" ] && [ ! -f "$input_file" ]; then
        print_result "$test_name" "FAIL" "Input file $input_file not found"
        return 1
    fi
    
    if [ -n "$expected_file" ] && [ ! -f "$expected_file" ]; then
        print_result "$test_name" "FAIL" "Expected output file $expected_file not found"
        return 1
    fi
    
    local exit_code
    local output
    
    if [ -n "$input_file" ]; then
        timeout "$TEST_TIMEOUT" "$TEST_PROGRAM" < "$input_file" > "$TEST_TEMP_FILE"
        exit_code=$?
        output=$(cat "$TEST_TEMP_FILE")
    else
        timeout "$TEST_TIMEOUT" "$TEST_PROGRAM" > "$TEST_TEMP_FILE"
        exit_code=$?
        output=$(cat "$TEST_TEMP_FILE")
    fi
    
    if [ $exit_code -eq 124 ]; then
        print_result "$test_name" "TIMEOUT" "Program timed out after ${TEST_TIMEOUT}s"
        return 1
    fi
    
    if [ $exit_code -ne 0 ]; then
        print_result "$test_name" "FAIL" "Program exited with code $exit_code"
        return 1
    fi
    
    if [ -n "$expected_file" ]; then
        local expected
        expected=$(cat "$expected_file")
        
        if compare_output "$output" "$expected"; then
            print_result "$test_name" "PASS" "Output matches expected"
            return 0
        else
            print_result "$test_name" "FAIL" "Output does not match expected"
            echo "Expected: $expected"
            echo "Actual: $output"
            return 1
        fi
    else
        print_result "$test_name" "PASS" "Program executed successfully"
        return 0
    fi
}

# Function to check for pattern in output
check_output_pattern() {
    local test_name="$1"
    local input="$2"
    local pattern="$3"
    
    if [ -z "$TEST_PROGRAM" ]; then
        print_result "$test_name" "FAIL" "TEST_PROGRAM variable is not set"
        return 1
    fi
    
    local output
    output=$(timeout "$TEST_TIMEOUT" bash -c "echo -e '$input' | '$TEST_PROGRAM'" 2>&1)
    local exit_code=$?
    
    if [ $exit_code -eq 124 ]; then
        print_result "$test_name" "TIMEOUT" "Program timed out after ${TEST_TIMEOUT}s"
        return 1
    fi
    
    if [ $exit_code -ne 0 ]; then
        print_result "$test_name" "FAIL" "Program exited with code $exit_code"
        return 1
    fi
    
    if [[ "$output" == *"$pattern"* ]]; then
        print_result "$test_name" "PASS" "Pattern '$pattern' found in output"
        return 0
    else
        print_result "$test_name" "FAIL" "Pattern '$pattern' not found in output"
        echo "Actual output was: $output"
        return 1
    fi
}

# Function to run adversarial tests (that might crash)
run_adversarial_test() {
    local test_name="$1"
    local input="$2"
    local expected_pattern="${3:-}"
    local should_crash="${4:-false}"
    
    if [ -z "$TEST_PROGRAM" ]; then
        print_result "$test_name" "FAIL" "TEST_PROGRAM variable is not set"
        return 1
    fi
    
    if [ "$should_crash" = "true" ]; then
        # Run test in subshell to catch crashes
        output=$(timeout "$TEST_TIMEOUT" bash -c "echo -e '$input' | '$TEST_PROGRAM'" 2>&1 || true)
        exit_code=$?
        
        if [ $exit_code -eq 124 ]; then
            print_result "$test_name" "FAIL" "Program hung (timeout)"
            return 1
        elif [ $exit_code -ne 0 ]; then
            print_result "$test_name" "PASS" "Program properly indicated error (exit code $exit_code)"
            return 0
        else
            print_result "$test_name" "FAIL" "Program should have failed but didn't"
            return 1
        fi
    else
        # Test for expected output patterns
        output=$(timeout "$TEST_TIMEOUT" bash -c "echo -e '$input' | '$TEST_PROGRAM'" 2>&1)
        exit_code=$?
        
        if [ $exit_code -eq 124 ]; then
            print_result "$test_name" "FAIL" "Program hung (timeout)"
            return 1
        elif [ $exit_code -ne 0 ]; then
            print_result "$test_name" "FAIL" "Program crashed (exit code $exit_code)"
            return 1
        elif [ -z "$expected_pattern" ] || [[ "$output" == *"$expected_pattern"* ]]; then
            print_result "$test_name" "PASS" "Program handled input correctly"
            return 0
        else
            print_result "$test_name" "FAIL" "Expected '$expected_pattern' not found in output"
            echo "Actual output: $output"
            return 1
        fi
    fi
}

# Function to run a build test
run_build_test() {
    local test_name="$1"
    local build_command="$2"
    
    print_section "Build Test: $test_name"
    
    eval "$build_command" > /dev/null 2>&1
    local build_result=$?
    
    if [ $build_result -ne 0 ]; then
        print_result "Build: $test_name" "FAIL" "Build command failed"
        return 1
    else
        print_result "Build: $test_name" "PASS" "Build command succeeded"
        return 0
    fi
}

# Function to print test summary
test_summary() {
    print_section "Test Summary"
    echo -e "${BLUE}Tests passed: $PASSED_TESTS/$TOTAL_TESTS${NC}"
    
    if [ $PASSED_TESTS -eq $TOTAL_TESTS ]; then
        echo -e "${GREEN}All tests passed!${NC}"
        return 0
    else
        echo -e "${RED}$((TOTAL_TESTS - PASSED_TESTS)) tests failed!${NC}"
        return 1
    fi
}

# Display help if invoked directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    test_framework_usage
    exit 0
fi