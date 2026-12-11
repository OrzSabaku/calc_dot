/* SPDX-License-Identifier: GPL-2.0-or-later
 * Based on Hisashi Nakai's Compiler examples (see NOTICE.md).
 * Copyright (C) 2007 Hisashi Nakai
 * Copyright (C) 2026 Sanada Euki
 * Modified by calc_dot contributors on 2026-12-10, 2026-12-11.
 * License notices restored 2026-12-13. No warranty. See LICENSE.
 */
%{
#include <stdio.h>
#include <stdlib.h>
#include <limits.h>
#include <stdbool.h>
int yylex(void);  
void yyerror(const char *message);

typedef enum {
  VAL_INT,
  VAL_REAL
} Type;

typedef struct {
  Type type;
  union {
    int integer;
    double real;
  };
} Value;

Value val_from_int(int);
Value val_from_double(double);

static bool eval_binary(Value left, int op, Value right, Value *result);
%}

%define parse.error detailed

/* 使える値の一覧．内部的には共用体らしい． */
%union {
  int integer;
  double real;
  Value value;
}
%token PLUS MINUS MULT DIV MOD NL LPAREN RPAREN
%token <integer> INT
%token <real> REAL
/* この文法要素はどの型を使うか  */
%type <value> E T F


%%

S : Ls
  ;

Ls : Ls Line
   | Line
   ;

Line : E NL {
       switch ($1.type) {
        case VAL_REAL: printf("%lf\n", $1.real); break;
        case VAL_INT: printf("%d\n", $1.integer); break;
       }
     }
     ;

E : E PLUS T {
    if (!eval_binary($1, PLUS, $3, &$$)) YYERROR;
  }
  | E MINUS T {
    if (!eval_binary($1, MINUS, $3, &$$)) YYERROR;
  }
  | T { $$ = $1; }
  ;

T : T MULT F {
    if (!eval_binary($1, MULT, $3, &$$)) YYERROR;
  }
  | T DIV F {
    if (!eval_binary($1, DIV, $3, &$$)) YYERROR;
  }
  | T MOD F {
    if (!eval_binary($1, MOD, $3, &$$)) YYERROR;
  }
  | F { $$ = $1; }
  ;

F : PLUS F { $$ = $2; }
  | MINUS F {
      if ($2.type == VAL_REAL) {
        $$ = val_from_double(-$2.real);
      } else {
        if ($2.integer == INT_MIN) {
          yyerror("単項マイナスの結果が整数の表現範囲を超えています");
          YYERROR;
        }
        $$ = val_from_int(-$2.integer);
      }
    }
  | LPAREN E RPAREN { $$ = $2; }
    /* ここでの$1はINT, REAL自身であってValueではない． */
  | INT { $$ = val_from_int($1); }
  | REAL { $$ = val_from_double($1); }
  ;

%%

#include "lex.yy.c"

int main()
{
  return yyparse();
}

void yyerror(const char *message)
{
  fprintf(stderr, "%s\n", message);
}

Value val_from_int(int payload) {
  return (Value){
    .type = VAL_INT,
    .integer = payload
  };
}
Value val_from_double(double payload) {
  return (Value){
    .type = VAL_REAL,
    .real = payload
  };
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

static bool eval_binary(Value left, int op, Value right, Value *result) {
  const char *error = validate_binary(left, op, right);
  if (error != NULL) {
    yyerror(error);
    return false;
  }

  if (left.type == VAL_INT && right.type == VAL_INT) {
    int x = left.integer;
    int y = right.integer;
    switch (op) {
      case PLUS: *result = val_from_int(x + y); return true;
      case MINUS: *result = val_from_int(x - y); return true;
      case MULT: *result = val_from_int(x * y); return true;
      case DIV: *result = val_from_int(x / y); return true;
      case MOD:
        // INT_MIN % -1 は C では未定義動作になる。
        *result = val_from_int(x == INT_MIN && y == -1 ? 0 : x % y);
        return true;
    }
  } else {
    double x = left.type == VAL_REAL ? left.real : left.integer;
    double y = right.type == VAL_REAL ? right.real : right.integer;
    switch (op) {
      case PLUS: *result = val_from_double(x + y); return true;
      case MINUS: *result = val_from_double(x - y); return true;
      case MULT: *result = val_from_double(x * y); return true;
      case DIV: *result = val_from_double(x / y); return true;
    }
  }

  yyerror("未対応の二項演算です");
  return false;
}
