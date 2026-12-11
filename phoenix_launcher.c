#include <libgen.h>
#include <limits.h>
#include <mach-o/dyld.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(int argc, char **argv) {
    (void)argc;
    char exe[PATH_MAX], real[PATH_MAX], libs[PATH_MAX * 2 + 2];
    uint32_t size = sizeof(exe);
    if (_NSGetExecutablePath(exe, &size) != 0) return 1;
    const char *dir = dirname(exe);
    snprintf(real, sizeof(real), "%s/Discord-real", dir);
    snprintf(libs, sizeof(libs), "%s/../Frameworks/phoenix_shim.dylib:%s/../Frameworks/drover_direct.dylib", dir, dir);
    setenv("DYLD_INSERT_LIBRARIES", libs, 1);
    argv[0] = real;
    execv(real, argv);
    perror("execv");
    return 1;
}
