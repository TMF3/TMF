#define MAINPREFIX x
#define PREFIX TMF

// BUILD is replaced with the build date (YYMMDD) by .hemtt/hooks/pre_build/01_set_build_date.rhai
#define MAJOR 2
#define MINOR 0
#define PATCH 0
#define BUILD 000000

#define VERSION MAJOR.MINOR
#define VERSION_STR MAJOR.MINOR.PATCH.BUILD
#define VERSION_AR MAJOR,MINOR,PATCH,BUILD

#define REQUIRED_VERSION 2.18
