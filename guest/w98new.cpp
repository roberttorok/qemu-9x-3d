/*
 * new and delete for OpenGlide, which is built with -fno-exceptions -fno-rtti.
 *
 * libstdc++'s operator new is malloc plus a new_handler loop that throws bad_alloc.
 * Throwing links in the exception runtime, whose unwinder and emergency pool take
 * locks from winpthreads (MSYS2's GCC uses the posix thread model). winpthreads
 * from mingw-w64 14 on imports GetTickCount64, GetProcessGroupAffinity and other
 * functions Windows 98's kernel32 lacks, so Windows would refuse to load the DLL.
 * These versions call the same msvcrt malloc and free, without that loop, and keep
 * libstdc++, libgcc_eh and winpthreads out of glide2x.dll and glide3x.dll.
 */
#include <stdlib.h>
#include <stddef.h>

void *operator new(size_t n) { return malloc(n ? n : 1); }
void *operator new[](size_t n) { return malloc(n ? n : 1); }
void operator delete(void *p) noexcept { free(p); }
void operator delete[](void *p) noexcept { free(p); }
void operator delete(void *p, size_t) noexcept { free(p); }
void operator delete[](void *p, size_t) noexcept { free(p); }

/* new T[n] with an n too big to size: libstdc++'s version throws. */
extern "C" void __cxa_throw_bad_array_new_length(void) { abort(); }
/* A pure virtual function called during construction or destruction. */
extern "C" void __cxa_pure_virtual(void) { abort(); }
