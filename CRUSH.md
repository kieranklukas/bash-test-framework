# CRUSH.md - Agent Guide for Test Framework Repository

## Repository Overview

This repository contains a Bash Testing Framework designed for programming assignments and exercises. The framework provides a consistent way to create test scripts that evaluate program correctness.

## Directory Structure

- `src/`: Contains the core framework code
  - `test-framework.sh`: The main framework script
- `examples/`: Example programs and test scripts
  - `hello-world/`: Simple Bash script example
  - `calculator/`: C program example with compilation and testing
- `docs/`: Documentation
  - `user-guide.md`: Comprehensive guide for using the framework
  - `api-reference.md`: Detailed documentation of all functions
- `tests/`: Framework tests (for testing the framework itself)

## Key Files

- `src/test-framework.sh`: Core framework implementation
- `Makefile`: Contains targets for running examples and installing the framework
- `README.md`: Project overview and quick start guide

## Build and Run Commands

### Running Examples

```bash
# Run all examples
make examples

# Run specific examples
make examples-hello
make examples-calculator
```

### Installation

```bash
# Install framework to system (requires sudo)
sudo make install
```

## Testing

The framework itself is tested through the example scripts:

```bash
# Test the framework through examples
make examples
```

## Code Patterns and Conventions

### 1. Function Naming

- `test_*`: Internal framework functions
- `run_*`: Functions that execute tests
- `check_*`: Functions that verify conditions
- `print_*`: Functions that output information

### 2. Error Handling

- Functions return 0 for success, 1 for failure
- Test results are tracked in `TOTAL_TESTS` and `PASSED_TESTS` variables
- Framework uses `trap` to clean up resources on exit

### 3. Output Formatting

- Uses ANSI color codes for visual formatting
- Green for passed tests, red for failed tests
- Section headers in blue, warnings in yellow

### 4. File Management

- Temporary files are used for output capture
- Cleanup is handled by the `test_cleanup` function
- Files are specified via configuration variables

## Important Variables

- `TEST_PROGRAM`: Path to the program being tested (must be set)
- `TEST_TIMEOUT`: Timeout in seconds (default: 1)
- `TEST_TEMP_FILE`: Temporary output file (default: output.tmp)
- `TOTAL_TESTS` and `PASSED_TESTS`: Test counters (managed by framework)

## Common Tasks

### 1. Creating a Test Script

Basic structure of a test script using the framework:

```bash
#!/bin/bash
source path/to/test-framework.sh

TEST_PROGRAM="./your_program"
TEST_TIMEOUT=2
trap test_cleanup EXIT ERR

check_program_exists || exit 1
print_section "Your Tests"
run_test "Test Name" "input" "expected_output"
test_summary
exit $?
```

### 2. Adding New Example

1. Create a directory under `examples/`
2. Add the program to be tested
3. Create a test script that uses the framework
4. Update the Makefile if necessary

### 3. Extending the Framework

To add new functionality:

1. Add new functions to `src/test-framework.sh`
2. Document them in `docs/api-reference.md`
3. Provide examples in `docs/user-guide.md`
4. Create example usage in `examples/`

## Gotchas and Non-Obvious Patterns

1. **Path Sensitivity**: The framework expects relative paths from the test script's location. Be careful with path references.

2. **Bash Version Dependencies**: The framework uses basic Bash features, but ensure you're using Bash 4.0+ for full compatibility.

3. **Timeout Command**: The framework uses the `timeout` command which is part of GNU coreutils. This may not be available on all systems.

4. **Exit Codes**: Always use the result of `test_summary` as the exit code of your test script for proper CI integration.

5. **Escaping in Inputs**: When providing input with special characters, remember to escape them properly for Bash.

## Command Reference

| Command | Description |
|---------|-------------|
| `make examples` | Run all examples |
| `make install` | Install framework to system |
| `./src/test-framework.sh` | Display framework usage information |

## Important Functions

| Function | Description |
|----------|-------------|
| `run_test` | Basic test with input/output |
| `check_output_pattern` | Check for pattern in output |
| `run_file_test` | Test with file I/O |
| `run_adversarial_test` | Test error handling |
| `test_summary` | Display test results |

Use this document as a guide when working with the test framework repository. For more detailed information, refer to the documentation in the `docs/` directory.