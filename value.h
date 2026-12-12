/* SPDX-License-Identifier: GPL-2.0-or-later
 * Based on Hisashi Nakai's Compiler examples (see NOTICE.md).
 * Copyright (C) 2007 Hisashi Nakai
 * Copyright (C) 2026 Sanada Euki
 * Modified by calc_dot contributors on 2026-12-12.
 * License notices restored 2026-12-13. No warranty. See LICENSE.
 */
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
