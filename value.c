/* SPDX-License-Identifier: GPL-2.0-or-later
 * Based on Hisashi Nakai's Compiler examples (see NOTICE.md).
 * Copyright (C) 2007 Hisashi Nakai
 * Copyright (C) 2026 Sanada Euki
 * Modified by calc_dot contributors on 2026-12-12.
 * License notices restored 2026-12-13. No warranty. See LICENSE.
 */
#include "value.h"
#include "task.tab.h"
#include <limits.h>
#include <stdlib.h>

void yyerror(const char *message);

Value val_from_int(int payload) {
  return (Value){.type = VAL_INT, .integer = payload};
}

Value val_from_double(double payload) {
  return (Value){.type = VAL_REAL, .real = payload};
}

static const char *validate_binary(Value left, int op, Value right) {
  bool both_int = left.type == VAL_INT && right.type == VAL_INT;
  if (op == MOD && !both_int) {
    return "実数での剰余算は対応しかねます";
  }
  if ((op == DIV || op == MOD) &&
      (right.type == VAL_REAL ? right.real == 0 : right.integer == 0)) {
    return op == DIV ? "ゼロ除算が発生しました！"
                     : "剰余算を試みてゼロ除算が発生しました！";
  }
  if (op == DIV && both_int && left.integer == INT_MIN && right.integer == -1) {
    return "除算の結果が整数の表現範囲を超えています";
  }
  return NULL;
}

bool eval_binary(Value left, int op, Value right, Value *result) {
  const char *error = validate_binary(left, op, right);
  if (error != NULL) {
    yyerror(error);
    return false;
  }

  if (left.type == VAL_INT && right.type == VAL_INT) {
    int x = left.integer;
    int y = right.integer;
    int r;
    switch (op) {
    case PLUS:
      if (__builtin_add_overflow(x, y, &r)) {
        yyerror("加算の結果が整数の表現範囲を超えています");
        return false;
      }
      *result = val_from_int(r);
      return true;
    case MINUS:
      if (__builtin_sub_overflow(x, y, &r)) {
        yyerror("減算の結果が整数の表現範囲を超えています");
        return false;
      }
      *result = val_from_int(r);
      return true;
    case MULT:
      if (__builtin_mul_overflow(x, y, &r)) {
        yyerror("乗算の結果が整数の表現範囲を超えています");
        return false;
      }
      *result = val_from_int(r);
      return true;
    case DIV:
      *result = val_from_int(x / y);
      return true;
    case MOD:
      // INT_MIN % -1 は C では未定義動作になる。
      *result = val_from_int(x == INT_MIN && y == -1 ? 0 : x % y);
      return true;
    }
  } else {
    double x = left.type == VAL_REAL ? left.real : left.integer;
    double y = right.type == VAL_REAL ? right.real : right.integer;
    switch (op) {
    case PLUS:
      *result = val_from_double(x + y);
      return true;
    case MINUS:
      *result = val_from_double(x - y);
      return true;
    case MULT:
      *result = val_from_double(x * y);
      return true;
    case DIV:
      *result = val_from_double(x / y);
      return true;
    }
  }

  yyerror("未対応の二項演算です");
  return false;
}
