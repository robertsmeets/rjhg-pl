#define MAIN_FILE
#include "Runner.h"

int Runner::compile_run(string filename,bool debug)
{  
   printf("--- compile_run_string() debug is %b\n", debug);
   CodeGenerator* cg = new CodeGenerator();
   if (debug) printf("before compile_with_system()\n");
   compile_with_system(cg, filename, debug);
   if (debug) printf("after compile_with_system()\n");
   //
   // start interpreting
   //
   CI_init(cg->getCodeBuffer());
   CI_start(debug);
   return 0;
}

int Runner::compile_run_string(char* buffer,bool debug)
{  
   if (debug) printf("--------------------- in compile_run_string()\n");
   // CodeGenerator* cg = new CodeGenerator();
   if (glob == NULL)
   {
      glob = (AST*) malloc(sizeof(struct AST));
      glob -> operand = AST_STATEMENTS;
      glob -> listsize = 0;
   }
   //glob->clearStatements();
   char buffer2[100];
   memcpy(buffer2,buffer,strlen(buffer)+1);
   yy_scan_string(buffer2); 
   int result = yyparse();
//   if(debug){print_ast(glob);}
   //glob->findMain();

  /*
   cg->start(glob,NULL, debug);
   //
   // start interpreting
   //
   CI_init(cg->getCodeBuffer());
   if (debug) {
      //Disassembler d ; 
      //d.start(cg->getCodeBuffer(),cg->getHere());
   }
   CI_start(debug); */
   return 0;
}


void Runner::compile_with_system(CodeGenerator* cg, string filename, bool debug)
{
   if (glob == NULL)
   {
      glob = (AST*) malloc(sizeof(struct AST));
      glob -> operand = AST_STATEMENTS;
      glob -> listsize = 0;
   }
   //compile("system/helement.src",debug);
   //compile("system/hashtable.src",debug);
   compile(filename,debug);
   print_ast(glob);
   //glob->findMain();
   //if(debug){glob->print(0);}
   //cg->start(glob,NULL, debug);
   //if (debug) {
      //Disassembler d; 
      //d.start(cg->getCodeBuffer(),cg->getHere());
   //} 
}


void Runner::compile(string filename,bool debug)
{
   FILE *infile = fopen (filename.c_str(), "rt");
   if (infile == NULL)
   {
      printf("Cannot open %s\n",filename.c_str());
      exit(-1);
   }
   extern FILE * yyin;
   char outfilename[100];
   snprintf(outfilename,100,"%s%s",filename.c_str(),".strip");
   FILE* outfile = fopen (outfilename, "w");
   if (outfile == NULL) { printf("cannot open %s\n",outfilename); exit(-1);  }
   stripcmt(infile, outfile);
   fclose(infile);
   fclose(outfile);
   if (debug) {printf("Parsing... %s ...\n",filename.c_str());}
   extern FILE* yyin;
   yyin = fopen(outfilename,"r");
   char errmsg[] = "error";
   char* ptr = (char*)errmsg;
   int result = yyparse();
   fclose(yyin);
   remove(outfilename);
}
