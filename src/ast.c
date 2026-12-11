#include "ast.h"

void print_ast(AST* ast)
{
    printf("--------- in print_ast()\n");
    if (ast == NULL)
    {
    printf("NULL");
    }
    else
    {
        printf("Operand %d\n",ast->operand);
    /* for (int i=0;i< ast->listsize; i++)
    {
    print_ast(ast->list[i]);
    }
    */
    }
}

