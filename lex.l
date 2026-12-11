%{
#include<stdio.h>
#include <stdlib.h>
#include "parser.tab.h"
%}

%%

"chologhuri"      {return FOR;}
"ghurtethaki"      {return WHILE;}
"jokhon" 	     {return IF;}
"arnahole" 	   {return ELSEIF;}
"konotainahole" {return ELSE;}
"(" 	   { return LB;}
")" 	   { return RB;}
";"        { return SEMI;}
"combine"  { return PLUS; }
"diff"     { return MINUS; }
"amplify"  { return MULTIPLY; }
"split"    { return DIVIDE; }
"modulo"   { return MODULO; }
"is"       { return ASSIGN; }
"gt"       { return GT; }
"lt"       { return LT; }
"gte"      { return GTE; }
"lte"      { return LTE; }
"equ"      { return EQ; }
"neq"      { return NEQ; }
".."       { return END; }
"purno_no" { return INT; }
"doshomik_no" { return FLOAT; }
"prodorshon" { return PRINT; }
[,{}]	   { return *yytext; }
"--"	   { return DEC; }
"++"       { return INC; }

[a-z] 		{yylval.num = yytext[0] - 'a'; return ID;}

[A-Z]		{yylval.num = yytext[0] - 'A'; return FID;}

[0-9]+"."[0-9]+ {yylval.dec = atof(yytext); return DECIMAL;}

[0-9]+ 		{yylval.num = atoi(yytext); return NUMBER;}

[ \t]+ {;}

\n 		{ return NEWLINE; }

.		{ printf("Unknown\n"); }

%%

int yywrap() { return 1; }