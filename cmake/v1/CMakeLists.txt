cmake_minimum_required(VERSION 3.20)

project(EXAMPLE_PROJECT LANGUAGES C)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

option(RUN_ON_TARGET
    "Build Unity tests as a RH850-ICUM(rh850g3k) ELF (off: native CMock exe)"
    OFF
)
# Find cmake files
set(USER_CMAKE_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/cmake")
file(GLOB_RECURSE UTIL_SUBDIRS LIST_DIRECTORIES true CONFIGURE_DEPENDS "${USER_CMAKE_ROOT}/*")
list(APPEND CMAKE_MODULE_PATH "${USER_CMAKE_ROOT}")
foreach(dir IN LISTS UTIL_SUBDIRS)
  if(IS_DIRECTORY "${dir}")
    list(APPEND CMAKE_MODULE_PATH "${dir}")
  endif()
endforeach()

#주요 컴파일러 ID 값 목록
#CMake가 공식적으로 인식하여 반환하는 대표적인 문자열 값은 다음과 같습니다.
#컴파일러			|CMAKE_<LANG>_COMPILER_ID 값	|비고
#GCC				|GNU							|GCC가 아니라 GNU임에 주의
#IAR				|IAR							|IAR Embedded Workbench
#Green Hills (GHS)  |GHS							|Green Hills Software 컴파일러
#Clang				|Clang / AppleClang				|macOS 기본 Clang은 AppleClang
#MSVC				|MSVC							|Microsoft Visual C++
#ARM Compiler		|ARMCC / ARMClang				|ARM Compiler 5(ARMCC), 6(ARMClang)
#Texas Instruments	|TI / TIClang					|TI 컴파일러
#ex: CMAKE_<LANG>_COMPILER_ID
#C  : CMAKE_C_COMPILER_ID
#C++: CMAKE_CXX_COMPILER_ID
if(CMAKE_C_COMPILER_ID STREQUAL "GNU")
    message(STATUS "Detected Compiler: ${CMAKE_C_COMPILER_ID}")
    include(ToolChainOption-gcc-unity-mock)
elseif(CMAKE_C_COMPILER_ID STREQUAL "IAR")
    message(STATUS "Detected Compiler: ${CMAKE_C_COMPILER_ID}")
    message(FATAL_ERROR "Not describe ToolChainOption-iar-rh850-u2b.cmake")
elseif(CMAKE_C_COMPILER_ID STREQUAL "GHS")
    message(STATUS "Detected Compiler: ${CMAKE_C_COMPILER_ID}")
    include(ToolChainOption-ghs-rh850-u2b)
else()
    message(FATAL_ERROR "Unknown Compiler: ${CMAKE_C_COMPILER_ID}")
endif()

# include cmake functions
include(UtilGetFileAndPathList)
include(UtilBuildImage)

# Target Sources
set(PROJECT_ROOT
    ${CMAKE_CURRENT_SOURCE_DIR}
)
# Tool Path
set(UNITY_SRC_ROOT
    ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/unity
)
set(TOOL_CMOCK_ROOT
    ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/cmock
)

include(FilesUsrApp)
include(FilesUsrLib)
include(FilesUnity)

set(USRLIB_ON_TARGET_DEFS
    "${LIB_DEFINE_LIST}"
    )
set(USRLIB_ON_TARGET_SOURCE
    "${LIB_SW_SRCS}"
    "${LIB_HW_SRCS}"  # hardware dependency
    )
set(USRLIB_ON_TARGET_INCLUDES
    "${LIB_CFG_INC}"
    "${LIB_EXT_INC}"
    "${LIB_SW_INCS}"
    "${LIB_HW_INCS}"  # hardware dependency
    )

set(USRLIB_ON_LOCAL_DEFS
    "${LIB_DEFINE_LIST}"
    )
set(USRLIB_ON_LOCAL_SOURCE
    "${LIB_SW_SRCS}"
    #"${LIB_HW_SRCS}"  # hardware dependency
    )
set(USRLIB_ON_LOCAL_INCLUDES
    "${LIB_CFG_INC}"
    "${LIB_EXT_INC}"
    "${LIB_SW_INCS}"
    "${LIB_HW_INCS}"  # hardware dependency
    )

set(USRAPP_ON_TARGET_SOURCE
    "${USRAPP_SW_SRCS}"
    "${USRAPP_HW_SRCS}"
    )
set(USRAPP_ON_TARGET_INCLUDES
    "${USRAPP_CFG_INCS}"
    "${USRAPP_EXT_INCS}"
    "${USRAPP_SW_INCS}"
    "${USRAPP_HW_INCS}"
    )
set(USRAPP_ON_TARGET_DEFS
    "${USRAPP_DEFINE_LIST}"
    )

set(UT_ON_LOCAL_DEFS
    "${UNITY_DEFINE_LIST}"
)
set(UT_ON_LOCAL_SOURCES
    "${UNITY_ESSENTIAL_SRC}"
    "${UNITY_TEST_SRC}"
    "${USRAPP_SW_SRCS}"
)
set(UT_ON_LOCAL_INCLUDES
    "${UNITY_ESSENTIAL_INC}"
    "${UNITY_TEST_INC}"
    "${LIB_HW_INCS}"  # hardware dependency
    "${USRAPP_CFG_INCS}"
    "${USRAPP_EXT_INCS}"
    "${USRAPP_SW_INCS}"
    "${USRAPP_SW_SRCS}"
)

set(UT_ON_TARGET_DEFS
    "${UNITY_DEFINE_LIST}"
    "${USRAPP_DEFINE_LIST}"
)
set(UT_ON_TARGET_SOURCES
    "${UNITY_ESSENTIAL_SRC}"
    "${UNITY_TEST_SRC}"
    "${UNITY_HW_SRC}"
    "${USRAPP_SW_SRCS}"
    "${USRAPP_HW_SRCS}"
)
set(UT_ON_TARGET_INCLUDES
    "${UNITY_ESSENTIAL_INC}"
    "${UNITY_TEST_INC}"
    "${UNITY_HW_INC}"
    "${USRAPP_CFG_INCS}"
    "${USRAPP_EXT_INCS}"
    "${USRAPP_SW_INCS}"
    "${USRAPP_HW_INCS}"
)

if(NOT RUN_ON_TARGET)  # on local
    include(FilesCmock)
    message(STATUS "Build image for: ${CMAKE_C_COMPILER_ID}")

    # mocking_lib
    set_static_library(mocking_lib
        "${TOOLCHAIN_COMPILE_DEFINE}"
        "${TOOLCHAIN_COMPILE_OPTION}"
        "${USRLIB_ON_LOCAL_SOURCE}"
        )

    target_include_directories(mocking_lib PRIVATE
        ${USRLIB_ON_LOCAL_INCLUDES}
        )

    target_compile_definitions(mocking_lib PRIVATE
        ${USRLIB_ON_LOCAL_DEFS}
        )

    # Mocking_test
    set_build_image(mocking_test
        "${TOOLCHAIN_COMPILE_DEFINE}"
        "${TOOLCHAIN_COMPILE_OPTION}"
        "${UNITY_STARTUP_SRC}"
        "${UNITY_MAIN_SRC}"
        )

    target_sources(mocking_test PRIVATE
        ${UT_ON_LOCAL_SOURCES}
        )

    target_include_directories(mocking_test PRIVATE
        ${UT_ON_LOCAL_INCLUDES}
        )

    target_compile_definitions(mocking_test PRIVATE
        ${UT_ON_LOCAL_DEFS}
        )

    target_sources(mocking_test PRIVATE
        ${CMOCK_ESSENTIAL_SRC}
        ${CMOCK_MOCK_SRC}
        ${CMOCK_FAKE_SRC}
    )

    target_include_directories(mocking_test PRIVATE
        ${CMOCK_ESSENTIAL_INC}
        ${CMOCK_MOCK_INC}
        ${CMOCK_FAKE_INC}
        )

    target_compile_definitions(mocking_test PRIVATE
        ENABLE_MOCK
        )

    target_sources(mocking_test PRIVATE
        ${GENERATED_MOCKS_C}   # 타깃에 연결되어야 add_custom_command가 실행됨
        )

    target_link_libraries(mocking_test PRIVATE mocking_lib)
    target_link_libraries(mocking_test PUBLIC m)
endif()

if(RUN_ON_TARGET)
    message(STATUS "Build image for: ${CMAKE_C_COMPILER_ID}")

    # aesf_host
    set_static_library(aesf_host
        "${TOOLCHAIN_COMPILE_DEFINE}"
        "${TOOLCHAIN_COMPILE_OPTION}"
        "${USRLIB_ON_TARGET_SOURCE}"
        )

    target_include_directories(aesf_host PRIVATE
        ${USRLIB_ON_TARGET_INCLUDES}
        )

    target_compile_definitions(aesf_host PRIVATE
        ${USRLIB_ON_TARGET_DEFS}
        )

    # Debug information in libu2b_host.a (DWARF inside each object).
    option(AESF_HOST_DEBUG_INFO "Build libu2b_host.a with debug information" OFF)
    if(AESF_HOST_DEBUG_INFO)
        target_compile_options(aesf_host PRIVATE
            -G      # Debug Symbol Option
            -dwarf2 # Debug Symbol Option
            )
    endif()

    add_test_legacy_inc(aesf_host)

    set_library_output(aesf_host
        "libu2b_host"
        )

    # usr_app_unity
    set_build_image(usr_app_unity
        "${TOOLCHAIN_COMPILE_DEFINE}"
        "${TOOLCHAIN_COMPILE_OPTION}"
        "${UNITY_STARTUP_SRC}"
        "${UNITY_MAIN_SRC}"
        )

    target_sources(usr_app_unity PRIVATE
        ${UT_ON_TARGET_SOURCES}
        )

    target_include_directories(usr_app_unity PRIVATE
        ${UT_ON_TARGET_INCLUDES}
        )

    target_compile_definitions(usr_app_unity PRIVATE
        ${UT_ON_TARGET_DEFS}
        )

    set_build_linker(usr_app_unity
        "${TOOLCHAIN_LINKER_OPTION}"
        "${UNITY_LINKER_SCRIPT}"
        "${UNITY_LINKER_OPTION}"
        )

    set_mapfile(usr_app_unity
        "u2b_test_unity"
        )
    set_output(usr_app_unity
        "u2b_test_unity"
        )
    set_convert_binary(usr_app_unity
        "u2b_test_unity"
        )

    target_link_libraries(usr_app_unity PRIVATE aesf_host)
    target_link_libraries(usr_app_unity PUBLIC m)

    # usr_app
    set_build_image(usr_app
        "${TOOLCHAIN_COMPILE_DEFINE}"
        "${TOOLCHAIN_COMPILE_OPTION}"
        "${USRAPP_STARTUP_SRC}"
        "${USRAPP_MAIN_SRC}"
        )

    target_sources(usr_app PRIVATE
        ${USRAPP_ON_TARGET_SOURCE}
        )

    target_include_directories(usr_app PRIVATE
        ${USRAPP_ON_TARGET_INCLUDES}
        )

    target_compile_definitions(usr_app PRIVATE
        ${USRAPP_ON_TARGET_DEFS}
        )

    add_test_legacy_code(usr_app)

    set_build_linker(usr_app
        "${TOOLCHAIN_LINKER_OPTION}"
        "${USRAPP_LINKER_SCRIPT}"
        "${USRAPP_LINKER_OPTION}"
        )

    set_mapfile(usr_app
        "u2b_test"
        )
    set_output(usr_app
        "u2b_test"
        )
    set_convert_binary(usr_app
        "u2b_test"
        )

    target_link_libraries(usr_app PRIVATE aesf_host)
    target_link_libraries(usr_app PUBLIC m)

endif()

