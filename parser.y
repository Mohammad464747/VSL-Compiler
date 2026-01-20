%{
#include <stdio.h>
#include <stdlib.h>

/* Symbol table for variables a–z */
int symtab[26];

/* Label counter for control flow */
int label = 0;

/* Labels for if / while */
int if_end;
int while_start;
int while_end;

int yylex(void);
void yyerror(const char *s);

/* Generate new unique label */
int new_label() { return label++; }

/* Code generation helpers */
void emit(const char *s) { printf("%s\n", s); }
void emit_num(int n) { printf("PUSH %d\n", n); }
void emit_var(char v) { printf("VAR %c\n", v); }
void emit_label(int l) { printf("L%d:\n", l); }
void emit_jump(const char *s, int l) { printf("%s L%d\n", s, l); }
%}

%union {
    int num;    /* numeric literals */
    char id;    /* variable name */
}

/* Tokens */
%token <num> NUMBER
%token <id> IDENT
%token PLUS MINUS MUL DIV
%token ASSIGN SEMI
%token LPAREN RPAREN
%token IF WHILE READ WRITE

%%

/* Program consists of zero or more statements */
program
    : program statement
    | /* empty */
    ;

/* Statements supported by the language */
statement
    /* Assignment */
    : IDENT ASSIGN expr SEMI
        {
            symtab[$1 - 'a'] = 1;
            emit_var($1);
            emit("STORE");
        }

    /* Read input into variable */
    | READ IDENT SEMI
        {
            symtab[$2 - 'a'] = 1;
            emit_var($2);
            emit("READ");
        }

    /* Write expression value */
    | WRITE expr SEMI
        {
            emit("WRITE");
        }

    /* If statement */
    | IF LPAREN expr RPAREN
        {
            if_end = new_label();
            emit_jump("JZ", if_end);
        }
      statement
        {
            emit_label(if_end);
        }

    /* While loop */
    | WHILE
        {
            while_start = new_label();
            while_end   = new_label();
            emit_label(while_start);
        }
      LPAREN expr RPAREN
        {
            emit_jump("JZ", while_end);
        }
      statement
        {
            emit_jump("JMP", while_start);
            emit_label(while_end);
        }
    ;

/* Expressions with precedence */
expr
    : expr PLUS term   { emit("ADD"); }
    | expr MINUS term  { emit("SUB"); }
    | term
    ;

/* Multiplicative terms */
term
    : term MUL factor  { emit("MUL"); }
    | term DIV factor  { emit("DIV"); }
    | factor
    ;

/* Factors */
factor
    : NUMBER
        {
            emit_num($1);
        }
    | IDENT
        {
            if (!symtab[$1 - 'a']) {
                printf("Undefined variable: %c\n", $1);
                exit(1);
            }
            emit_var($1);
            emit("LOAD");
        }
    | LPAREN expr RPAREN
    ;

%%

/* Syntax error handler */
void yyerror(const char *s) {
    printf("Syntax Error\n");
}
