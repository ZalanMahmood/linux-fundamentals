# Final Project: Sensor Check Test

A small Linux test project that uses C and Bash together.

- sensor_check.c simulates temperature, pressure, and humidity
  readings, checks each against a valid range, and prints PASS or
  FAIL for each. It returns exit code 0 if all checks pass, 1 if
  any check fails.
- run_test.sh builds the C program with gcc, runs it, saves the
  output to test.log, counts PASS and FAIL lines, and prints a
  final result. It exits 0 on PASS and 1 on FAIL.

## How to run

    ./run_test.sh

## Example output

    Building sensor_check.c...
    Build OK
    Running sensor_check...
    Temperature: 24.50 C PASS
    Pressure: 1013.25 hPa PASS
    Humidity: 45.00 % PASS
    Passed: 3 of 3
    ------------------------------
    PASS lines: 3
    FAIL lines: 0
    Log saved to test.log
    FINAL RESULT: PASS

The valid ranges are the same as my STM32 BME280 sensor test:
temperature 15-35 C, pressure 900-1050 hPa, humidity 0-100%.
