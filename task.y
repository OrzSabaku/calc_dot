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

static Value eval_binary(Value left, Value right);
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
    $$ = eval_binary($1, $3);
  }
  | E MINUS T {
    if ($1.type == VAL_INT && $3.type == VAL_INT) {
      $$ = val_from_int($1.integer - $3.integer);
    } else {
      double left = $1.type == VAL_REAL ? $1.real : $1.integer;
      double right = $3.type == VAL_REAL ? $3.real : $3.integer;
      $$ = val_from_double(left - right);
    }
  }
  | T { $$ = $1; }
  ;

T : T MULT F {
    if ($1.type == VAL_INT && $3.type == VAL_INT) {
      $$ = val_from_int($1.integer * $3.integer);
    } else {
      double left = $1.type == VAL_REAL ? $1.real : $1.integer;
      double right = $3.type == VAL_REAL ? $3.real : $3.integer;
      $$ = val_from_double(left * right);
    }
  }
  | T DIV F {
    if ($3.type == VAL_REAL ? $3.real == 0 : $3.integer == 0) {
      yyerror("ゼロ除算が発生しました！");
      YYERROR;
    }
    if ($1.type == VAL_INT && $3.type == VAL_INT) {
      $$ = val_from_int($1.integer / $3.integer);
    } else {
      double left = $1.type == VAL_REAL ? $1.real : $1.integer;
      double right = $3.type == VAL_REAL ? $3.real : $3.integer;
      $$ = val_from_double(left / right);
    }
  }
  | T MOD F {
    // バリデーションの優先順位を考えると
    // 1. 剰余は整数同士の演算という規則
    // 2. ゼロ除算の禁止
    // この順番が自然に導かれるので，これに準じたほうが良いと思われる
    if ($1.type == VAL_INT && $3.type == VAL_INT) {
      if ($3.integer == 0) {
        yyerror("剰余算を試みてゼロ除算が発生しました！");
        YYERROR;
      }

      // Cの演算では
      // -1073741824 * 2 % -1 * 0
      // のような式は商が表現範囲を肥えてUBになるらしい
      // 一般に
      // INT_MIN % -1
      // を評価するとSIGFPEで異常終了になる
      int ans = ($1.integer == INT_MIN && $3.integer == -1) ? 0 : $1.integer % $3.integer;

      $$ = val_from_int(ans);
    } else {
      yyerror("実数での剰余算は対応しかねます");
      YYERROR;
    }
  }
  | F { $$ = $1; }
  ;

F : PLUS F { $$ = $2; }
  | MINUS F {
      if ($2.real == VAL_REAL) {
        $$ = val_from_double($2.real);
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

static Value eval_binary(Value left, Value right) {
  if (left.type == VAL_INT && right.type == VAL_INT) {
    return val_from_int(left.integer + right.integer);
  }

  double x = left.type == VAL_REAL ? left.real : left.integer;
  double y = right.type == VAL_REAL ? right.real : right.integer;
  return val_from_double(x + y);
}
