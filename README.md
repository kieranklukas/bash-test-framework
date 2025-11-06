# bash test framework

a lightweight testing framework for bash scripts that i originally built for my c++ class

<img src="https://vhs.charm.sh/vhs-6KzhmfdistpBbJwwlB4dzX.gif" alt="Made with VHS">
<a href="https://vhs.charm.sh">
  <img src="https://stuff.charm.sh/vhs/badge.svg">
</a>

## quick start

```bash
curl -s https://raw.githubusercontent.com/kieranklukas/bash-test-framework/main/src/test-framework.sh > test-framework.sh
```

that's it! just source it in your test script and you're good to go.

## what this does

i made this so I wouldn't have to recreate all of these features each assignment but could rather just use a lib that can:

- run tests with direct input or file i/o
- check for specific output patterns
- prevent hung tests with timeouts
- test error handling with invalid inputs
- give you nice colorful output so you can actually see what failed
- track everything and spit out a summary at the end
- test build processes (for c programs and stuff)

## requirements

- bash 4.0+
- gnu coreutils (for the `timeout` command)
- any unix-like os (linux, macos, bsd, ...)

## structure

```
.
├── docs
│   ├── README.md
├── examples
│   ├── calculator
│   └── hello-world
├── src
│   └── test-framework.sh
└── tests
    └── framework-test.sh
```

## basic usage

```bash
#!/bin/bash

# download the framework first (or source it if you already have it)
source ./test-framework.sh

# configure your test settings
TEST_PROGRAM="./your_program"
TEST_TIMEOUT=2

# cleanup on exit (important!)
trap test_cleanup EXIT ERR

# make sure the program exists
check_program_exists || exit 1

# run some tests
print_section "Basic Tests"
run_test "Test Name" "input" "expected_output"

# get a summary
test_summary
exit $?
```

## examples

the repo has some working examples you can check out:

- [hello-world](examples/hello-world): basic shell script example
- [calculator](examples/calculator): c program example with compilation testing

run them all with `make examples` after cloning.

### quick example

```bash
#!/bin/bash
source ./test-framework.sh

TEST_PROGRAM="./hello"
TEST_TIMEOUT=1
trap test_cleanup EXIT ERR

check_program_exists || exit 1

print_section "Basic Tests"
run_test "Default Output" "" "Hello, World!"
run_test "Custom Name" "Alice" "Hello, Alice!"

print_section "Error Handling"
run_adversarial_test "Invalid Input" "--invalid" "Error" true

test_summary
exit $?
```

## main functions

| function               | what it does                              |
| ---------------------- | ----------------------------------------- |
| `run_test`             | basic test with input/output comparison   |
| `check_output_pattern` | check if output matches a pattern (regex) |
| `run_file_test`        | test with file-based i/o                  |
| `run_adversarial_test` | test invalid inputs and error handling    |
| `run_build_test`       | test compilation and build commands       |
| `test_summary`         | show test results and pass/fail counts    |

full api docs are in [docs/README.md](docs/README.md).

<p align="center">
    <img src="https://raw.githubusercontent.com/taciturnaxolotl/carriage/main/.github/images/line-break.svg" />
</p>

<p align="center">
    <i><code>&copy 2025-present <a href="https://github.com/taciturnaxololt">Kieran Klukas</a></code></i>
</p>

<p align="center">
    <a href="https://github.com/cu-cs1210/lab-8-kieranklukas/blob/main/LICENSE.md"><img src="https://img.shields.io/static/v1.svg?style=for-the-badge&label=License&message=MIT&logoColor=d9e0ee&colorA=363a4f&colorB=b7bdf8"/></a>
</p>
