%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int col = 1;

void compter() {
    col += yyleng;
}
%}

%option noyywrap
%option yylineno

%x COMMENT

%%

[ \t]+          { compter(); }
\n              { col = 1; }
    
#.* { }

"/*"            { col += 2; BEGIN(COMMENT); }
<COMMENT>"\n"   { col = 1; }
<COMMENT>"*/"   { col += 2; BEGIN(INITIAL); }
<COMMENT>.      { col++; }

"automate"      { compter(); return AUTOMATE; }
"alphabet"      { compter(); return ALPHABET; }
"etats"         { compter(); return ETATS; }
"initial"       { compter(); return INITIAL_TOK; }
"finaux"        { compter(); return FINAUX; }
"transitions"   { compter(); return TRANSITIONS; }
"verifier"      { compter(); return VERIFIER; }

"{"             { compter(); return ACCOLADE_OUV; }
"}"             { compter(); return ACCOLADE_FER; }
";"             { compter(); return POINT_VIRGULE; }
":"             { compter(); return DEUX_POINTS; }
"="             { compter(); return EGAL; }
"->"            { compter(); return FLECHE; }
","             { compter(); return VIRGULE; }

[a-zA-Z0-9]+ { 
    compter();
    yylval.str = strdup(yytext); 
    return ID; 
}

\"[^\"]*\"  { 
    compter();
    yylval.str = strdup(yytext + 1); 
    yylval.str[strlen(yylval.str)-1] = 0; 
    return CHAINE; 
}

. { 
    printf("\nerreur lexicale : Ligne %d, Colonne %d, Caractere inconnu '%s'\n", yylineno, col, yytext);
    exit(1);
}

%%