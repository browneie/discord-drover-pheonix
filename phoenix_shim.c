#include <stdlib.h>

__attribute__((constructor))
static void phoenix_shim(void) {
    unsetenv("DYLD_INSERT_LIBRARIES");
}
