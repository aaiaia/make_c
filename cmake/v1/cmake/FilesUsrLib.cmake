include_guard(GLOBAL)       # Protect Duplicated Includes
#include_guard()            # In This file
#include_guard(DIRECTORY)   # In This path and Child path
#include_guard(GLOBAL)      # In Global

include(UtilGetFileAndPathList)

if(NOT DEFINED PROJECT_ROOT)
    message(FATAL_ERROR "Needs to Define PROJECT_ROOT on cmake")
else ()
    message(STATUS "PROJECT_ROOT is: ${PROJECT_ROOT}")
endif()

set(LIB_DEFINE_LIST
    USE_AESF_CTX_ALIGN
    )

set(LIB_STARTUP_SRC
    )
set(LIB_LINKER_SCRIPT
    )
set(LIB_LINKER_OPTION
    )
set(LIB_MAIN_SRC
    )
set(LIB_CFG_H
    )
set(LIB_EXT_INC_PATHS
    )
set(LIB_SW_PATHS
    "${PROJECT_ROOT}/lib"
    )
set(LIB_HW_PATHS
    )

set_depend_files(LIB_STARTUP_SRC)
set_depend_files(LIB_LINKER_SCRIPT)
set_depend_files(LIB_MAIN_SRC)

get_filelist_paths(LIB_CFG_INC      "${LIB_CFG_H}")

get_header_paths(LIB_EXT_INC        "${LIB_EXT_INC_PATHS}")
#get_header_files(EXTERNAL_H         "${LIB_EXT_INC_PATHS}")

get_source_files(LIB_SW_SRCS        "${LIB_SW_PATHS}")
get_header_paths(LIB_SW_INCS        "${LIB_SW_PATHS}")
#get_header_files(SW_ONLY_H          "${LIB_SW_PATHS}")

get_source_files(LIB_HW_SRCS        "${LIB_HW_PATHS}")
get_header_paths(LIB_HW_INCS        "${LIB_HW_PATHS}")
#get_header_files(HW_DRIVER_H        "${LIB_HW_PATHS}")
