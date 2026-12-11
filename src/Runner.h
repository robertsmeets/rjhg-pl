#ifndef RUNNER_H_
#define RUNNER_H_ 

#include "Comments.h"
#include "CodeGenerator.h"
#include "Disassembler.h"
#include "stdio.h"
#include "Assignment.h"
#include "If.h"
#include "While.h"
#include "PrintNode.h"
#include "Literal.h"
#include "ProcedureCall.h"
#include "MethodCall.h"

using namespace std;
 

int yyparse();
int yy_scan_string ( const char *yy_str  );

#ifdef  MAIN_FILE
AST* glob;
#else
extern AST* glob;
#endif

extern "C" void CI_init(char*);
extern "C" void CI_start(bool);
extern "C" void print_ast(AST*);

class Runner {

public:
   int compile_run(string ,bool );
   int compile_run_string(char*,bool );
   void compile_with_system(CodeGenerator* , string , bool );
   void compile(string ,bool );
};
#endif


