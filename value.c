#include "value.h"

Value val_from_int(int payload) {
  return (Value){.type = VAL_INT, .integer = payload};
}

Value val_from_double(double payload) {
  return (Value){.type = VAL_REAL, .real = payload};
}
