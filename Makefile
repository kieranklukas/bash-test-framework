# Makefile for test-framework

.PHONY: all examples tests help

all: help

examples: examples-hello examples-calculator

examples-hello:
	@echo "Running Hello World example..."
	@cd examples/hello-world && chmod +x ./hello.sh && ./test.sh

examples-calculator:
	@echo "Running Calculator example..."
	@cd examples/calculator && chmod +x ./test.sh && ./test.sh

tests:
	@echo "Running framework self-tests..."
	@cd tests && chmod +x ./framework-test.sh && ./framework-test.sh

install:
	@echo "Installing test framework to /usr/local/bin..."
	@mkdir -p /usr/local/share/test-framework
	@cp src/test-framework.sh /usr/local/share/test-framework/
	@echo "Installation complete. Use: source /usr/local/share/test-framework/test-framework.sh"

help:
	@echo "Test Framework - A Bash Testing Framework for Programming Assignments"
	@echo ""
	@echo "Usage:"
	@echo "  make examples        Run all example tests"
	@echo "  make examples-hello  Run hello world example" 
	@echo "  make examples-calculator  Run calculator example"
	@echo "  make tests           Run framework self-tests"
	@echo "  make install         Install framework to system (requires sudo)"
	@echo ""
	@echo "For more information, see the documentation in docs/"