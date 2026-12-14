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

set(USRAPP_DEFINE_LIST
    )

set(USRAPP_STARTUP_SRC
    )
set(USRAPP_LINKER_SCRIPT
    )
set(USRAPP_LINKER_OPTION
    )
set(USRAPP_MAIN_SRC
    "${PROJECT_ROOT}/app/test_main.c"
    )
set(USRAPP_CGF_H
    )
set(USRAPP_EXT_INC_PATHS
    "${PROJECT_ROOT}/lib/include"
    )
set(USRAPP_SW_PATHS
    "${PROJECT_ROOT}/app/test"
    )
set(USRAPP_HW_PATHS
    )

set_depend_files(USRAPP_STARTUP_SRC)
set_depend_files(USRAPP_LINKER_SCRIPT)
set_depend_files(USRAPP_MAIN_SRC)

get_filelist_paths(USRAPP_CFG_INCS  "${USRAPP_CGF_H}")

get_header_paths(USRAPP_EXT_INCS    "${USRAPP_EXT_INC_PATHS}")
#get_header_files(EXTERNAL_H         "${USRAPP_EXT_INC_PATHS}")

get_source_files(USRAPP_SW_SRCS     "${USRAPP_SW_PATHS}")
get_header_paths(USRAPP_SW_INCS     "${USRAPP_SW_PATHS}")
#get_header_files(SW_ONLY_H          "${USRAPP_SW_PATHS}")

get_source_files(USRAPP_HW_SRCS     "${USRAPP_HW_PATHS}")
get_header_paths(USRAPP_HW_INCS     "${USRAPP_HW_PATHS}")
#get_header_files(HW_DRIVER_H        "${USRAPP_HW_PATHS}")

