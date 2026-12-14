include_guard(GLOBAL)       # Protect Duplicated Includes
#include_guard()            # In This file
#include_guard(DIRECTORY)   # In This path and Child path
#include_guard(GLOBAL)      # In Global

if(NOT CMAKE_C_COMPILER_ID STREQUAL "GHS")
    message(WARNING "${CMAKE_CURRENT_LIST_FILE} is support only GreenHills.")
    message(WARNING "Detected Compiler is ${CMAKE_C_COMPILER_ID}, but include ${CMAKE_CURRENT_LIST_FILE}")
    message(WARNING "exit ${CMAKE_CURRENT_LIST_FILE}")
    return()
endif()

if(DEFINED TOOLCHAIN_COMPILE_OPTION)
    message(WARNING "TOOLCHAIN_COMPILE_OPTION is already defined: ${TOOLCHAIN_COMPILE_OPTION}")
    message(WARNING "exit ${CMAKE_CURRENT_LIST_FILE}")
    return()
endif()

message(STATUS "Detected Compiler: ${CMAKE_C_COMPILER_ID}")
message(STATUS "Run: ${CMAKE_CURRENT_LIST_FILE}")

set(TOOLCHAIN_COMPILE_DEFINE     # Toolchain target_compile_definitions()
    )

set(TOOLCHAIN_COMPILE_OPTION   # Toolchain target_compile_options()
    -cpu=rh850g4mh
    -rh850_fxu
    #-G                         # Debug Symbol Option
    #-dwarf2                    # Debug Symbol Option
    )

set(TOOLCHAIN_LINKER_OPTION     # Toolchain target_link_options()
    -cpu=rh850g4mh
    -rh850_fxu
    -dwarf2
    -nostartfiles
    )

set(TOOLCHAIN_MAP_OPTION
    "-map"   # build_name specific
    )

set(TOOLCHAIN_BIN_CMD_IN
    "${GHS_SREC}"
    -hex386
    )
set(TOOLCHAIN_BIN_CMD_OUT
    -o
    )
