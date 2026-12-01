%{
#include "Expression.h"
#include "Assignment.h"
#include "If.h"
#include "ReturnNode.h"
#include "While.h"
#include "CommaSeparated.h"
#include "MethodCall.h"
#include "ExpressionList.h"
#include "LitBool.h"
#include "LitNull.h"
#include "Literal.h"
#include "LitFloat.h"
#include "LitInt.h"
#include "LitString.h"
#include "ClassDefinition.h"
#include "ProcedureNode.h"
#include "ProgramNode.h"
#include "ProcedureCall.h"
#include "NotExpression.h"
#include "Val2Expression.h"
#include "VariableValue.h"
#include "CodeGenerator.h"
#include "Disassembler.h"
#include "PrintNode.h"
#include "CInterpreter.h"
#include "Extern.h"
#include "Self.h"
#include "SelfTest.h"
#include "Comments.h"
#include "Runner.h"
#include "SelfStart.h"
#include "FileCreator.h"
#include "Interactive.h"
#include "ast.h"
#include <stdio.h>
#include <iostream>
#include <stdbool.h>

extern int line_num;
extern char *yytext;

using namespace std;

extern "C"
{
    int yylex(void);
    int yywrap()
    {
        return 1;
    }
    int S_start(char*);
}
void yyerror(const char* y) { printf("yyerror : line_num %d\n",line_num); exit(-1); }


// #define YYDEBUG 0
#define YYDEBUG_LEXER_TEXT yytext
%}
%union
{
    char* sval;
    AST *a_program;
    AST *a_class;
    AST *a_procedure;
    AST *a_method;
    AST *an_assignment;
    AST* an_if;
    AST* a_return;
    AST* a_while;
    AST *a_methodcall;
    AST *a_procedurecall;
    AST *an_expressionlist;
    AST *an_expression;
    AST *a_statements;
    AST *a_comma_separated;
    AST *a_literal;
    AST *a_variablevalue;
    AST* a_printnode;
    AST *an_extern;
    AST* ast;
    char* Integer;
    double Double;
    char* Boolean;
    char* String;
    char* an_estring;
    void* nullid;
};

%token IDENTIFIER
%token SELF
%token PROCEDURE
%token BLOCK
%token ENDBLOCK
%token METHOD
%token CLASS
%token POINT
%token COMMA
%token EQUALS
%token SEQUALS
%token GT
%token LT
%token GE
%token LE
%token NE
%token AND
%token OR
%token NOT
%token MOD
%token LPAREN
%token RPAREN
%token LBRACKET
%token RBRACKET
%token SEMICOL
%token PLUS
%token MINUS
%token MUL
%token DIV
%token FLOAT
%token STRING
%token BOOLEAN
%token INTEGER
%token RETURN
%token WHILE
%token IF
%token ELSE
%token PRINT
%token EXTERN
%token ESTRING
%token NULLID

%nonassoc BLOCK
%nonassoc IDENTIFIER

%left PLUS MINUS
%left MUL DIV
%left NEG

%right POINT

/*

%parse-param {AST *glob}
%parse-param {char **errmsg}


*/

%type <a_program> Program
%type <an_extern> Extern
%type <a_class> Class
%type <a_procedure> Procedure
%type <a_method> Method
%type <a_program> Highlevelblock
%type <an_assignment> Assignment
%type <an_if> If
%type <a_return> Return
%type <a_while> While
%type <a_methodcall> MethodCall
%type <a_procedurecall> ProcedureCall
%type <an_expressionlist> ExpressionList
%type <an_expression> Expression
%type <an_expression> Statement
%type <a_statements> BSB
%type <a_statements> Statements
%type <a_comma_separated> CommaSeparated
%type <a_literal> Literal
%type <a_variablevalue> Lhs
%type <Integer> INTEGER
%type <String> FLOAT
%type <Boolean> BOOLEAN
%type <String> STRING
%type <sval> IDENTIFIER
%type <a_printnode> Print
%type <an_estring> ESTRING
%type <nullid> NULLID

%glr-parser
%start Program
%%

Program:
   /* empty */  {$$ =glob;}
   |Program Highlevelblock {$$=glob;}
   ;

Highlevelblock:
    Class {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_CLASSDEFINITION;
      term -> two = $1;
      glob -> list[0] = term;
      }
   |Procedure {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_PROCEDURECALL;
      term -> two = $1;
      glob -> list[0] = term; }
   |Method {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_METHODCALL;
      term -> two = $1;
      glob -> list[0] = term; }
   |Extern {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_EXTERN;
      term -> two = $1;
      glob -> list[0] = term; }
   |Statements {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_STATEMENTS;
      term -> two = $1;
      glob -> list[0] = term; }

Procedure:
   PROCEDURE IDENTIFIER LPAREN CommaSeparated RPAREN BSB
 /* ProcedureNode("",$2,$4,$6) */
      { AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_PROCEDURECALL;
      term -> two = $2;
      $$ = term;}

Class:
   CLASS IDENTIFIER BLOCK CommaSeparated ENDBLOCK
    /*  $$ = new ClassDefinition($2,$4) */
      { AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_CLASSDEFINITION;
      term -> two = $2;
      $$ = term;}

Extern:
   EXTERN IDENTIFIER ESTRING SEMICOL
    /* new Extern($2,$3) */
      { AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_EXTERN;
      term -> two = $2;
      $$ = term;}

Method:
   METHOD IDENTIFIER POINT IDENTIFIER LPAREN CommaSeparated RPAREN BSB
    /*  $$ = new ProcedureNode($2,$4,$6,$8); */
      { AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_METHODCALL;
      term -> two = $2;
      $$ = term;}
Statements:
   Statement {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_STATEMENTS;
      term -> two = $1;
      $$ = term;}
   |Statements SEMICOL Statement {
      AST* term = (AST*) $1;
      int size = term->data.intValue + 1;
      AST* newloc = (AST*) realloc(term, sizeof(struct AST)  + size * sizeof(void*));
      newloc -> data.intValue = size;
      newloc -> list[size-1] = $3;
      $$ = newloc; }
   |Statements SEMICOL { $$=$1; }
   ;

BSB:
   BLOCK Statements ENDBLOCK {$$ = $2;}
   ;

Assignment:
   Lhs EQUALS Expression
    {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_ASSIGNMENT;
      term -> two = $1;
      term -> three = $3;
      $$ = term;}



Return:
   RETURN Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_RETURNNODE;
      term -> two = $2;
      $$ = term;}
  |RETURN {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_RETURNNODE;
      term -> two = 0;
      $$ = term;}
   ;

While:
   WHILE Expression BSB {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_WHILE;
      term -> two = $2;
      term -> three = $3;
      $$ = term;}
   ;

If:
   IF Expression BSB {
      AST *term = (AST*) malloc(sizeof(struct AST) + 2 * sizeof(void*));
             term -> operand = AST_IF;
             term -> data.intValue = 2;
             term -> list[0] = $2;
             term -> list[1] = $3;
             $$ = term;}
  |IF Expression BSB ELSE BSB {
      AST *term = (AST*) malloc(sizeof(struct AST) + 3 * sizeof(void*));
             term -> operand = AST_IF;
             term -> data.intValue = 3;
             term -> list[0] = $2;
             term -> list[1] = $3;
             term -> list[2] = $5;
             $$ = term;}
   ;

Lhs:
   IDENTIFIER  {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VARIABLEVALUE;
             term -> two = $1;
             $$ = term;}

ProcedureCall:
   IDENTIFIER LPAREN ExpressionList RPAREN  {
      AST *term = (AST*) malloc(sizeof(struct AST));
      term -> operand = AST_PROCEDURECALL;
      term -> two = $1;
      term -> three = $3;
      $$ = term;}

ExpressionList:
    /* empty */ {
      AST *term = (AST*) malloc(sizeof(struct AST) );
             term -> operand = AST_EXPRESSIONLIST;
             term -> data.intValue = 0;
             $$ = term;}
   | Expression {
      AST *term = (AST*) malloc(sizeof(struct AST) + sizeof(void*));
             term -> operand = AST_EXPRESSIONLIST;
             term -> data.intValue = 1;
             term -> list[0] = $1;
             $$ = term;}
   | ExpressionList COMMA Expression  {
             AST* term = (AST*) $1;
             int size = term->data.intValue + 1;
             AST* newloc = (AST*) realloc(term, sizeof(struct AST)  + size * sizeof(void*));
             newloc -> data.intValue = size;
             newloc -> list[size-1] = $3;
             $$ = newloc; }
   ;

MethodCall:
   Expression POINT IDENTIFIER LPAREN ExpressionList RPAREN {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_METHODCALL;
             term -> two = $1;
             term -> three = $3;
             term -> four = $5;
             $$ = term;}

Expression:
    Literal { $$= $1; }
   |IDENTIFIER {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VARIABLEVALUE;
             term -> three = $1;
             $$ = term;}
   |Expression PLUS Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) '+';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression MINUS Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) '-';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression MUL Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) '*';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression DIV Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) '/';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression GE Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) 'G';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression GT Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) '>';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression LE Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) 'L';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression LT Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) '>';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression AND Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) '&';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression MOD Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) '%';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression OR Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) '|';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |NOT Expression {
      AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*) '!';
             term -> three = $2;
             $$ = term;}
   |Expression SEQUALS Expression {
             AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*)'=';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |Expression NE Expression {
             AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*)'N';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |LPAREN Expression RPAREN {$$=$2;}
   |Expression LBRACKET Expression RBRACKET  {
             AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_VAL2EXPRESSION;
             term -> two = (void*)'I';
             term -> three = $1;
             term -> four = $3;
             $$ = term;}
   |MethodCall {$$=$1;}
   |ProcedureCall {$$=(AST*) $1;}
   |SELF {
             AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_SELF;
             $$ = term;}
   ;

Statement:
    Assignment {$$ = (AST*) $1;}
   |Return {$$ = $1;}
   |While {$$ = (AST*) $1;}
   |If {$$ = (AST*) $1;}
   |Print {$$ = $1;}
   |MethodCall {$$= $1;}
   |ProcedureCall {$$=(AST*) $1;}
   ;


Print:
   PRINT Expression {
             AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_PRINTNODE;
             term -> two = $2;
             $$ = term;}
   ;


Literal:
    FLOAT {  AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_LITFLOAT ;
             term -> data.intValue = atof($1);
             $$ = term;}
   |BOOLEAN {AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_LITBOOL ;
             term -> data.boolValue = litboolconversion($1);
             $$ = term;}
   |INTEGER {AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_LITINT ;
             term -> data.intValue = atoi($1);
             $$ = term;}
   |STRING {AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_LITSTRING ;
             term -> data.ptrValue = $1;
             $$ = term;}
   |NULLID {AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_LITNULL ;
             $$ = term;}
   ;

CommaSeparated:
         /* empty */ {
             AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_COMMASEPARATED ;
             $$ = term; }
   |IDENTIFIER {
             AST *term = (AST*) malloc(sizeof(struct AST));
             term -> operand = AST_COMMASEPARATED ;
             term -> data.intValue = 1;
             term -> list[0] = $1;
             $$ = term; }
   |CommaSeparated COMMA IDENTIFIER {
      AST* term = $1;
      int size = term->data.intValue + 1;
      AST* newloc = (AST*) realloc(term, sizeof(struct AST)  + size * sizeof(void*));
      newloc -> data.intValue = size;
      newloc -> list[size-1] = $3;
      $$ = newloc; }
;


%%

/**
 *
 * main entry point
 *
 */
int main(int argc, char* argv[]) {
   //
   // workaround for a bug in the Eclipse console
   //
   setvbuf(stdout, NULL, _IONBF, 0);
   GC_INIT();
   //yydebug=1;
   if (argc == 2)
   {
      if (strcmp(argv[1],"t") == 0)
      {
         SelfTest st;
         st.run();
      }
      else
      {
         Runner runner;
         return runner.compile_run(argv[1],true);
      }
   }
   else if (argc == 3)
   {
      if (strcmp(argv[1],"c") == 0)
      {
         Runner runner;
         CodeGenerator* cg = new CodeGenerator();
         runner.compile_with_system(cg,argv[2],false);
         FileCreator fc;
         fc.start(argv[2],cg->getCodeBuffer(),cg->getHere());
      }
   }
   else
   {
      int result = S_start(argv[0]);
      if (result==-1)
      {
         Interactive i;
         i.run();
      }
   }
}
