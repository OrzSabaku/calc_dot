/* SPDX-License-Identifier: GPL-2.0-or-later
 * Based on Hisashi Nakai's Compiler examples (see NOTICE.md).
 * Copyright (C) 2007 Hisashi Nakai
 * Copyright (C) 2026 Sanada Euki
 * Modified by calc_dot contributors on 2026-12-10, 2026-12-11, 2026-12-12.
 * License notices restored 2026-12-13. No warranty. See LICENSE.
 */
%{
#include <errno.h>
#include <limits.h>
#include <stdlib.h>
#include "task.tab.h"

void yyerror(const char *message);
%}

%option noyywrap
DIGIT [0-9]
%%

"+" { return PLUS; }
"-" { return MINUS; }
"*" { return MULT; }
"/" { return DIV; }
"%" { return MOD; }
  /* 先頭ゼロの数値をパーサーに不正なトークンとして渡す */
0{DIGIT}+(\.{DIGIT}+)? { return YYUNDEF; }

{DIGIT}+\.{DIGIT}+ {
    yylval.real = atof(yytext);
    return REAL;
}
{DIGIT}+ {
  errno = 0;
  char *end;
  long v = strtol(yytext, &end, 10);
  if (errno == ERANGE || v > INT_MAX) {
    yyerror("整数リテラルが表現範囲を超えています");
    return YYUNDEF;
  }
  yylval.integer = (int)v;
  return INT;
}
"(" { return LPAREN; }
")" { return RPAREN; }
"\n" { return NL; }
[ \t]+ { /* do nothing */ }
  /* 未知の文字は未定義トークンとしたほうがよい */
. { return YYUNDEF; }
