%{
#include <stdio.h>
#include <stdlib.h>
int yylex(void);  
void yyerror(const char *message);
%}

%define parse.error detailed

%union {
  int integer;
  double real;
}
%token PLUS MINUS MULT DIV NUM NL
%token <integer> INT
%token <real> REAL
%%

S : Ls
  ;

Ls  : Ls Line
    | Line
    ;

Line  : E NL { printf("%d\n", $1 ); }
      ;

E : E PLUS T { $$ = $1 + $3; }
  | E MINUS T { $$ = $1 - $3; }
  | T { $$ = $1; }
  ;

T : T MULT F { $$ = $1 * $3; }
  | T DIV F { $$ = $1 / $3; }
  | F { $$ = $1; }
  ;

F : PLUS F { $$ = +$2; }
  | MINUS F { $$ = -$2; }
  | NUM { $$ = $1; }
  ;

%%

#include "lex.yy.c"

int main()
{
  yyparse();
}

void yyerror(const char *message)
{
  fprintf(stderr, "%s\n", message);
}
