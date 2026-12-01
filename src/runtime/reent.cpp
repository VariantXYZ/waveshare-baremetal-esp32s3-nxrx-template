#include <reent.h>

// Note, this uses a global reentry state, so there's no "true" thread-safety
// This means calling printf from two threads is likely to break horribly, for example
extern "C" struct _reent* __getreent()
{
    return _GLOBAL_REENT;
}