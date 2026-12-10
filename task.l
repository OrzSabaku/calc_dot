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

