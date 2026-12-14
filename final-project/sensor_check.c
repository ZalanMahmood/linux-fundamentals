#include <stdio.h>

int check_range(const char *name, double value, double min, double max, const char *unit)
{
    if (value >= min && value <= max) {
        printf("%s: %.2f %s PASS\n", name, value, unit);
        return 1;
    } else {
        printf("%s: %.2f %s FAIL (valid %.2f to %.2f)\n", name, value, unit, min, max);
        return 0;
    }
}

int main(void)
{
    double temperature = 24.50;   /* degrees C */
    double pressure    = 1013.25; /* hPa */
    double humidity    = 45.00;   /* percent */

    int passed = 0;
    passed += check_range("Temperature", temperature, 15.0, 35.0, "C");
    passed += check_range("Pressure", pressure, 900.0, 1050.0, "hPa");
    passed += check_range("Humidity", humidity, 0.0, 100.0, "%");

    printf("Passed: %d of 3\n", passed);

    if (passed == 3) {
        return 0;
    } else {
        return 1;
    }
}
