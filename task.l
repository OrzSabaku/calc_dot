%{
#include <stdlib.h>
#include "task.tab.h"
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
  yylval.integer = atoi(yytext);
  return INT;
}
"(" { return LPAREN; }
")" { return RPAREN; }
"\n" { return NL; }
[ \t]+ { /* do nothing */ }
  /* 未知の文字は未定義トークンとしたほうがよい */
. { return YYUNDEF; }
