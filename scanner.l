%{
#include "parser.tab.h"
#include <stdlib.h>
%}

/* Lexical rules */
%%
"if"            { return IF; }
"while"         { return WHILE; }
"read"          { return READ; }
"write"         { return WRITE; }

/* Numbers */
[0-9]+          { yylval.num = atoi(yytext); return NUMBER; }

/* Identifiers (single-letter variables) */
[a-z]           { yylval.id = yytext[0]; return IDENT; }

/* Operators */
"+"             { return PLUS; }
"-"             { return MINUS; }
"*"             { return MUL; }
"/"             { return DIV; }
"="             { return ASSIGN; }

/* Delimiters */
";"             { return SEMI; }
"("             { return LPAREN; }
")"             { return RPAREN; }

/* Ignore whitespace */
[ \t\n]+        ;

/* Ignore unknown characters */
.               ;
%%
int yywrap(void) { return 1; }
