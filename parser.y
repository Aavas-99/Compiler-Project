%{

#include<stdio.h>
#include <stdlib.h>
#include<math.h>

int yylex();

void yyerror(char* s);

float values[52];

int vis[52];

extern FILE *yyin, *yyout;

%}

%union{

int num;
float dec;

}

%token <dec> DECIMAL
%token <num> ID FID NUMBER
%token FOR WHILE ELSE ELSEIF IF LB RB END SEMI NEWLINE CHAR FLOAT INT
%token EQ NEQ GT LT GTE LTE PLUS MINUS MULTIPLY DIVIDE MODULO ASSIGN DEC INC PRINT

%left EQ NEQ
%left GT LT GTE LTE
%left PLUS MINUS
%left MULTIPLY DIVIDE MODULO

%type <dec> expression

%%

program: | program declaration END NEWLINE
	 | program for_loop
	 | program while_loop
	 | program if_else NEWLINE { fprintf(yyout,"Valid if-else Syntax\n"); }
	 | program statement END NEWLINE
	 ;

declaration: INT variables 
	   | FLOAT fvariables
	   | PRINT LB ID RB 
		{
			if(vis[$3]==0) { fprintf(yyout,"Variable Not Declared yet"); exit(1); }
			else fprintf(yyout,"%d\n",(int)values[$3]);
		}
	   | PRINT LB FID RB
		{
			if(vis[$3+26]==0) { fprintf(yyout,"Variable Not Declared yet"); exit(1); }
			else fprintf(yyout,"%f\n",values[$3 + 26]);
		} 
           ;

variables: ID ',' variables { vis[$1]=1; }
	 | ID ASSIGN NUMBER ',' variables { values[$1] = $3; vis[$1]=1; }
	 | ID { vis[$1]=1; }
	 | ID ASSIGN NUMBER { values[$1] = $3; vis[$1]=1; }
         ;

fvariables: FID ',' fvariables { vis[$1 +26]=1; }
	 | FID ASSIGN DECIMAL ',' fvariables { values[$1 + 26] = $3; vis[$1 +26]=1; }
	 | FID { vis[$1 +26]=1; }
	 | FID ASSIGN DECIMAL { values[$1 + 26] = $3; vis[$1 +26]=1; }
         ;

for_loop: FOR LB INT ID ASSIGN NUMBER SEMI ID GT NUMBER SEMI ID DEC RB '{' PRINT LB FID RB END '}' NEWLINE 
		{ int i=$6-$10; if(i>0)while(i--){fprintf(yyout,"%f\n",values[$18+26]);} }
        | FOR LB INT ID ASSIGN NUMBER SEMI ID GTE NUMBER SEMI ID DEC RB '{' PRINT LB FID RB END '}' NEWLINE 
		{ int i=$6-$10+1; if(i>0)while(i--){fprintf(yyout,"%f\n",values[$18+26]);} }
	| FOR LB INT ID ASSIGN NUMBER SEMI ID LT NUMBER SEMI ID INC RB '{' PRINT LB FID RB END '}' NEWLINE 
		{ int i=$10-$6; if(i>0)while(i--){fprintf(yyout,"%f\n",values[$18+26]);} }
	| FOR LB INT ID ASSIGN NUMBER SEMI ID LTE NUMBER SEMI ID INC RB '{' PRINT LB FID RB END '}' NEWLINE 
		{ int i=$10-$6+1; if(i>0)while(i--){fprintf(yyout,"%f\n",values[$18+26]);} }
	;

while_loop: WHILE LB ID DEC RB '{' PRINT LB ID RB END '}' NEWLINE
		{ int i=values[$3]; if(i>0)while(i--){values[$3]-=1;fprintf(yyout,"%d\n",(int)values[$9]);} }
	  | WHILE LB ID logical ID RB '{' PRINT LB ID RB END '}' NEWLINE
		{ fprintf(yyout,"Valid While Loop Syntax\n"); }
	  ;

if_else: IF LB ID logical ID RB '{' END '}' elseif_list
       | IF LB ID logical ID RB '{' END '}' elseif_list ELSE '{' END '}'
       ;

elseif_list: 
	| elseif_list ELSEIF LB ID logical ID RB '{' END '}'
        ;

logical: EQ | NEQ | GT | GTE | LT | LTE ;

statement: FID ASSIGN expression { if(vis[(int)$1+26]==0) { fprintf(yyout,"Variable Not Declared yet"); exit(1); } values[(int)$1+26] = $3; };

expression: DECIMAL { $$ = $1 ; }
	  | FID {
    			if(vis[$1+26] == 0) {
        			fprintf(yyout, "Variable Not Declared\n"); exit(1);
    			}
    			$$ = values[$1+26];
		}
	  | expression MINUS expression { $$ = $1 - $3; }
	  | expression PLUS expression { $$ = $1 + $3; }
	  | expression DIVIDE expression 
		{ 
			if($3 == 0.0) {fprintf(yyout,"Error: Divide by Zero"); exit(1);}
			else $$ = $1 / $3; 
		}
   	  | expression MULTIPLY expression { $$ = $1 * $3; }
	  | expression MODULO expression {
    			if($3 == 0.0) { fprintf(yyout, "Error: Modulo by Zero\n"); exit(1); }
    			else $$ = fmod($1, $3);
		}
	  | LB expression RB { $$ = $2; }
	  ;


%%

void yyerror(char* s){
    fprintf(stderr, "%s\n", s);
}

int main()
{
    yyin = fopen("input.txt","r");
    yyout = fopen("output.txt","w");

    yyparse();

    fclose(yyin);
    fclose(yyout);
}