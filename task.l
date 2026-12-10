/* SPDX-License-Identifier: GPL-2.0-or-later
 * Based on Hisashi Nakai's Compiler examples (see NOTICE.md).
 * Copyright (C) 2007 Hisashi Nakai
 * Copyright (C) 2026 Sanada Euki
 * Modified by calc_dot contributors on 2026-12-10.
 * License notices restored 2026-12-13. No warranty. See LICENSE.
 */
%%

"+" { return PLUS; }
"-" { return MINUS; }
"*" { return MULT; }
"/" { return DIV; }
  /* NUMトークンの出力の前にMSDが0の入力を弾く */
0[0-9]+ {}
[0-9]+ {
  yylval = atoi(yytext);
  return NUM ;
}
"\n" { return NL; }
[ \t]+ { /* do nothing */ }
. { /* do nothing */ }

