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
