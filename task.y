/* SPDX-License-Identifier: GPL-2.0-or-later
 * Based on Hisashi Nakai's Compiler examples (see NOTICE.md).
 * Copyright (C) 2007 Hisashi Nakai
 * Copyright (C) 2026 Sanada Euki
 * Modified by calc_dot contributors on 2026-12-10, 2026-12-11, 2026-12-12.
 * License notices restored 2026-12-13. No warranty. See LICENSE.
 */
%{
#include <stdio.h>
#include <stdlib.h>
#include <limits.h>
#include <stdbool.h>
#include "value.h"
int yylex(void);  
void yyerror(const char *message);
%}

%code requires {
#include "value.h"
}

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

