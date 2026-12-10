%%

"+" { return PLUS; }
"-" { return MINUS; }
"*" { return MULT; }
"/" { return DIV; }
  /* 先頭ゼロの数値をパーサーに不正なトークンとして渡す */
[+-]?0[0-9]+ { return YYUNDEF; }
[+-]?[0-9]+ {
  yylval = atoi(yytext);
  return NUM ;
}
"\n" { return NL; }
[ \t]+ { /* do nothing */ }
. { /* do nothing */ }

