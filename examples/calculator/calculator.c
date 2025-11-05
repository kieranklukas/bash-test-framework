#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/**
 * Simple calculator program that performs basic arithmetic operations
 * Supports: add, subtract, multiply, divide
 */

int main(int argc, char *argv[]) {
    if (argc != 4) {
        printf("Usage: %s <number> <operation> <number>\n", argv[0]);
        printf("Operations: add, subtract, multiply, divide\n");
        return 1;
    }
    
    double a = atof(argv[1]);
    char *operation = argv[2];
    double b = atof(argv[3]);
    double result = 0;
    
    if (strcmp(operation, "add") == 0) {
        result = a + b;
    } else if (strcmp(operation, "subtract") == 0) {
        result = a - b;
    } else if (strcmp(operation, "multiply") == 0) {
        result = a * b;
    } else if (strcmp(operation, "divide") == 0) {
        if (b == 0) {
            printf("Error: Division by zero\n");
            return 1;
        }
        result = a / b;
    } else {
        printf("Error: Unknown operation '%s'\n", operation);
        printf("Supported operations: add, subtract, multiply, divide\n");
        return 1;
    }
    
    printf("%.2f\n", result);
    return 0;
}