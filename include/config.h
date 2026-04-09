/* Minimal config.h for building libelf with Zig on Linux/glibc */

#ifndef ELFUTILS_CONFIG_H
#define ELFUTILS_CONFIG_H

#define _GNU_SOURCE 1

#define PACKAGE "elfutils"
#define PACKAGE_NAME "elfutils"
#define PACKAGE_VERSION "0.192"
#define PACKAGE_URL "https://sourceware.org/elfutils/"
#define VERSION "0.192"
#define LOCALEDIR "/usr/share/locale"

/* We build a static library, no symbol versioning needed */
/* #undef SYMBOL_VERSIONING */

/* No threading support needed */
/* #undef USE_LOCKS */

/* No zstd support */
/* #undef USE_ZSTD */
/* #undef USE_ZSTD_COMPRESS */

/* GCC/Clang attributes */
#define HAVE_VISIBILITY 1
#define HAVE_GCC_STRUCT 1
#define HAVE_FALLTHROUGH 1

/* glibc functions */
#define HAVE_DECL_MEMPCPY 1
#define HAVE_DECL_MEMRCHR 1
#define HAVE_DECL_RAWMEMCHR 1
#define HAVE_DECL_REALLOCARRAY 1
#define HAVE_DECL_POWEROF2 1

/* System features */
#define HAVE_ERROR_H 1
#define HAVE_ERR_H 1
#define HAVE_MREMAP 1
#define HAVE_STDATOMIC_H 1

/* Compression support */
#define HAVE_ZLIB 1

/* === Macros from eu-config.h that libelfP.h needs === */

#include <libintl.h>
#define N_(Str) Str
#define _(Str) dgettext ("elfutils", Str)

#ifdef HAVE_VISIBILITY
#define attribute_hidden __attribute__ ((visibility ("hidden")))
#else
#define attribute_hidden
#endif

#ifdef HAVE_GCC_STRUCT
#define attribute_packed __attribute__ ((packed, gcc_struct))
#else
#define attribute_packed __attribute__ ((packed))
#endif

#ifdef __i386__
# define internal_function __attribute__ ((regparm (3), stdcall))
#else
# define internal_function
#endif

#define strong_alias(name, aliasname) \
  extern __typeof (name) aliasname __attribute__ ((alias (#name)));

#define internal_strong_alias(name, aliasname) \
  extern __typeof (name) aliasname __attribute__ ((alias (#name))) internal_function;

/* No symbol versioning for static library */
#define NEW_INTDEF(name) \
  extern __typeof (name) name;
#define OLD_VERSION(name, version)
#define NEW_VERSION(name, version)

/* Avoid PLT entries - not building PIC */
#define INTUSE(name) name
#define INTDEF(name)
#define INTDECL(name)

#ifndef FALLTHROUGH
# ifdef HAVE_FALLTHROUGH
#  define FALLTHROUGH __attribute__ ((fallthrough))
# else
#  define FALLTHROUGH ((void) 0)
# endif
#endif

#if (defined __i386__ || defined __x86_64__)
# define ALLOW_UNALIGNED 1
#else
# define ALLOW_UNALIGNED 0
#endif

#ifndef likely
# define unlikely(expr) __builtin_expect (!!(expr), 0)
# define likely(expr) __builtin_expect (!!(expr), 1)
#endif

#if __STDC_VERSION__ >= 199901L
# define flexarr_size
#else
# define flexarr_size 0
#endif

/* Calling conventions */
#ifdef __i386__
# define CALLING_CONVENTION regparm (3), stdcall
# define AND_CALLING_CONVENTION , regparm (3), stdcall
#else
# define CALLING_CONVENTION
# define AND_CALLING_CONVENTION
#endif

#define ELFUTILS_HEADER(name) <lib##name.h>

#endif /* ELFUTILS_CONFIG_H */
