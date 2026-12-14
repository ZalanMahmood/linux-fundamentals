#!/bin/bash

# Build the C program, run it, save a log, and report PASS or FAIL.

LOG_FILE="test.log"

echo "Building sensor_check.c..."
if ! gcc -Wall -o sensor_check sensor_check.c; then
    echo "BUILD FAILED"
    exit 1
fi
echo "Build OK"

echo "Running sensor_check..."
./sensor_check | tee "$LOG_FILE"
RESULT=${PIPESTATUS[0]}

PASS_COUNT=$(grep -c "PASS" "$LOG_FILE")
FAIL_COUNT=$(grep -c "FAIL" "$LOG_FILE")

echo "------------------------------"
echo "PASS lines: $PASS_COUNT"
echo "FAIL lines: $FAIL_COUNT"
echo "Log saved to $LOG_FILE"

if [ "$RESULT" -eq 0 ] && [ "$FAIL_COUNT" -eq 0 ]; then
    echo "FINAL RESULT: PASS"
    exit 0
else
    echo "FINAL RESULT: FAIL"
    exit 1
fi
