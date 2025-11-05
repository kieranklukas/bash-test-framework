# API Reference

Quick reference for the bash test framework functions and variables.

## Setup

```bash
#!/bin/bash
source ./test-framework.sh

TEST_PROGRAM="./your_program"
TEST_TIMEOUT=2
trap test_cleanup EXIT ERR

check_program_exists || exit 1
# ... run tests ...
test_summary
exit $?
```

## Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `TEST_PROGRAM` | Path to program being tested | Empty (required) |
| `TEST_TIMEOUT` | Timeout in seconds | 1 |
| `TEST_TEMP_FILE` | Temp file for output | output.tmp |

## Core Functions

### Test Functions

#### `run_test "name" "input" "expected" [should_fail]`
Basic test with input/output comparison.
```bash
run_test "Addition" "2 3" "5"
run_test "Invalid" "abc" "" true  # should exit non-zero
```

#### `check_output_pattern "name" "input" "pattern"`
Check if output contains a pattern (regex).
```bash
check_output_pattern "Error Test" "invalid" "Error:"
```

#### `run_file_test "name" "input_file" "expected_file"`
Test with file-based I/O.
```bash
run_file_test "Process Data" "data.txt" "expected.txt"
```

#### `run_adversarial_test "name" "input" "pattern" should_crash`
Test error handling with invalid inputs.
```bash
run_adversarial_test "Buffer Test" "$(printf 'A%.0s' {1..1000})" "" true
```

#### `run_build_test "name" "build_command"`
Test compilation/build commands.
```bash
run_build_test "Compile" "gcc -o prog prog.c -Wall"
```

### Utility Functions

#### `print_section "Section Name"`
Print formatted section header.
```bash
print_section "Basic Tests"
```

#### `print_result "name" "PASS|FAIL|TIMEOUT|SKIP" "message"`
Print formatted test result.
```bash
print_result "Test 1" "PASS" "Output correct"
```

#### `test_summary`
Show results summary. Returns 0 if all passed, 1 if any failed.
```bash
test_summary
exit $?
```

#### `check_program_exists`
Verify `TEST_PROGRAM` exists. Returns 0 if found, 1 if not.
```bash
check_program_exists || exit 1
```

#### `test_cleanup`
Clean up temp files. Register with trap.
```bash
trap test_cleanup EXIT ERR
```

## Colors

| Variable | Use |
|----------|-----|
| `GREEN` | Pass results |
| `RED` | Fail results |
| `YELLOW` | Warnings/timeouts |
| `BLUE` | Section headers |
| `NC` | Reset color |

## Complete Example

```bash
#!/bin/bash
source ./test-framework.sh

TEST_PROGRAM="./calculator"
TEST_TIMEOUT=2
trap test_cleanup EXIT ERR

print_section "Build"
run_build_test "Compile" "gcc -o calculator calc.c"
check_program_exists || exit 1

print_section "Basic Tests"
run_test "Add" "2 + 3" "5"
run_test "Subtract" "5 - 2" "3"

print_section "Error Handling"
run_adversarial_test "Invalid Op" "2 $ 3" "Error" true

test_summary
exit $?
```