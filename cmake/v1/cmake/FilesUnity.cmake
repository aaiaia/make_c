include_guard(GLOBAL) # 중복 include 방지
# https://github.com/ThrowTheSwitch/Unity/tree/v2.7.0

include(UtilGetFileAndPathList)

if(NOT DEFINED PROJECT_ROOT)
    message(FATAL_ERROR "Needs to Define PROJECT_ROOT on cmake")
else ()
    message(STATUS "PROJECT_ROOT is: ${PROJECT_ROOT}")
endif()

# Unity Test (UNITTEST_COMMON_SOURCES/INCLUDES 에서 쓰이므로 먼저 정의)
if(RUN_ON_TARGET)  # on target
set(UNITY_DEFINE_LIST
    #-DUNITY_INCLUDE_CONFIG_H   # apply unity_config.h
    )
set(UNITY_STARTUP_SRC
    )
set(UNITY_LINKER_SCRIPT # Only use On target
    )
set(UNITY_LINKER_OPTION
    )
else()  # on local
endif()
set(UNITY_MAIN_SRC
    ${PROJECT_ROOT}/unity/unity_main.c    # it is dummy
    )
set(UNITY_CFG_H
    ${PROJECT_ROOT}/unity/unity_config.h    # it is dummy
    )

set(UNITY_TESTCASE_ROOT
)
set(UNITY_TESTVECTOR_ROOT
)
set(UNITY_ESSENTIAL_SRC
    ${UNITY_SRC_ROOT}/src/unity.c
    ${UNITY_SRC_ROOT}/extras/fixture/src/unity_fixture.c
    )
set(UNITY_ESSENTIAL_INC
    ${UNITY_SRC_ROOT}/extras/memory/src
    )
set(UNITY_HW_SRC
    ${PROJECT_ROOT}/uart.c
    )

set_depend_files("${UNITY_STARTUP_SRC}")
set_depend_files("${UNITY_LINKER_SCRIPT}")
set_depend_files(${UNITY_MAIN_SRC})

get_filelist_paths(UNITY_CFG_INC        "${UNITY_CFG_H}"            )

get_filelist_paths(UNITY_ESSENTIAL_INC  "${UNITY_ESSENTIAL_SRC}"    )

get_source_files(UNITY_TEST_SRC         "${UNITY_TESTCASE_ROOT}"    )
get_source_files(UNITY_TEST_SRC         "${UNITY_TESTVECTOR_ROOT}"  )

get_header_paths(UNITY_TEST_INC         "${UNITY_TESTCASE_ROOT}"    )
get_header_paths(UNITY_TEST_INC         "${UNITY_TESTVECTOR_ROOT}"  )

set_depend_files("${UNITY_HW_SRC}")
get_filelist_paths(UNITY_HW_INC         "${UNITY_HW_SRC}"           )
