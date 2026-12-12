#pragma once

#include <stdbool.h>

typedef enum { VAL_INT, VAL_REAL } Type;

typedef struct {
  Type type;
  union {
    int integer;
    double real;
  };
} Value;

Value val_from_int(int);
Value val_from_double(double);

bool eval_binary(Value left, int op, Value right, Value *result);
