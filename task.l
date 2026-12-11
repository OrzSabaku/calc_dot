/* SPDX-License-Identifier: GPL-2.0-or-later
 * Based on Hisashi Nakai's Compiler examples (see NOTICE.md).
 * Copyright (C) 2007 Hisashi Nakai
 * Copyright (C) 2026 Sanada Euki
 * Modified by calc_dot contributors on 2026-12-10, 2026-12-11.
 * License notices restored 2026-12-13. No warranty. See LICENSE.
 */
%option noyywrap
%%

"+" { return PLUS; }
"-" { return MINUS; }
"*" { return MULT; }
"/" { return DIV; }
"%" { return MOD; }
  /* 先頭ゼロの数値をパーサーに不正なトークンとして渡す */
0[0-9]+(\.[0-9]+)? { return YYUNDEF; }

[0-9]+\.[0-9]+ {
    yylval.real = atof(yytext);
    return REAL;
}
[0-9]+ {
  yylval.integer = atoi(yytext);
  return INT;
}
"(" { return LPAREN; }
")" { return RPAREN; }
"\n" { return NL; }
[ \t]+ { /* do nothing */ }
  /* 未知の文字は未定義トークンとしたほうがよい */
. { return YYUNDEF; }
