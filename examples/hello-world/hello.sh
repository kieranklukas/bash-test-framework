#!/bin/bash
# A simple "Hello World" program to demonstrate the test framework

if [ -z "$1" ]; then
  echo "Hello, World!"
else
  echo "Hello, $1!"
fi