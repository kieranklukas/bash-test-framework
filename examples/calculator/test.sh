#!/bin/bash
# Compile and test the calculator program

# Source the test framework
source ../../src/test-framework.sh

# Configure test settings
TEST_PROGRAM="./calculator"
TEST_TIMEOUT=2
TEST_TEMP_FILE="calculator.output"

# Register cleanup
trap test_cleanup EXIT ERR

# Compile the program
print_section "Build Test"
if gcc -o calculator calculator.c; then
    print_result "Compilation" "PASS" "Program compiled successfully"
else
    print_result "Compilation" "FAIL" "Compilation failed"
    exit 1
fi

# Check if program exists after compilation
check_program_exists || exit 1

# Basic operation tests
print_section "Basic Operations"

# Addition
run_test "Addition" "5 add 3" "8.00"

# Subtraction
run_test "Subtraction" "10 subtract 4" "6.00"

# Multiplication
run_test "Multiplication" "6 multiply 7" "42.00"

# Division
run_test "Division" "15 divide 3" "5.00"

# Floating point
run_test "Floating Point" "2.5 add 3.5" "6.00"

# Error handling tests
print_section "Error Handling"

# Division by zero
run_adversarial_test "Division by Zero" "5 divide 0" "Division by zero" true

# Invalid operation
run_adversarial_test "Invalid Operation" "5 invalid 3" "Unknown operation" true

# Not enough arguments (should fail)
run_test "Missing Arguments" "" "Usage:" true

# Display test summary and exit
test_summary
exit $?