#include <stdio.h>
#include <stdlib.h>
#undef getchar
int tgetchar(void){ static int bol=1; int c; if(getenv("ADVTRACE")&&bol){ fputs("@@READ@@\n",stdout);} fflush(stdout); c=getc(stdin); if(getenv("ADVTRACE")&&c!=EOF){ if(bol) fputs("> ",stdout); putchar(c); bol=(c=='\n');} return c; }
