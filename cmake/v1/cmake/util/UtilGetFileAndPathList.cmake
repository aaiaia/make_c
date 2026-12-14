include_guard(GLOBAL) # 중복 include 방지
#include_guard()          # 현재 파일 범위(기본값, 가장 많이 사용됨)
#include_guard(DIRECTORY) # 현재 디렉토리 및 하위 디렉토리 범위
#include_guard(GLOBAL)    # 전체 프로젝트(전역) 범위

# 소스 파일이 있는 디렉토리 목록을 추출하는 함수 정의
function(get_source_files OUT_VAR SEARCH_DIR)
    message(STATUS "get_source_files(): ${SEARCH_DIR}")
    set(_FILES "")
    # 1. 지정된 경로에서 재귀적으로 모든 .h 파일 검색
    # SEARCH_DIR 은 단일 경로 또는 경로 리스트("a;b;c") 모두 허용
    foreach(_DIR ${SEARCH_DIR})
        file(GLOB_RECURSE _FOUND CONFIGURE_DEPENDS "${_DIR}/*.c")
        list(APPEND _FILES ${_FOUND})
    endforeach()

    # 4. 호출한 쪽의 변수(OUT_VAR)에 결과 전달
    # 기존 값에 누적 (foreach 등에서 반복 호출 시 덮어쓰기 방지)
    list(APPEND ${OUT_VAR} ${_FILES})
    list(REMOVE_DUPLICATES ${OUT_VAR})
    set(${OUT_VAR} "${${OUT_VAR}}" PARENT_SCOPE)
endfunction()
# 헤더 파일이 있는 디렉토리 목록을 추출하는 함수 정의
function(get_header_files OUT_VAR SEARCH_DIR)
    message(STATUS "get_header_files(): ${SEARCH_DIR}")
    set(_FILES "")
    # 1. 지정된 경로에서 재귀적으로 모든 .h 파일 검색
    # SEARCH_DIR 은 단일 경로 또는 경로 리스트("a;b;c") 모두 허용
    foreach(_DIR ${SEARCH_DIR})
        file(GLOB_RECURSE _FOUND CONFIGURE_DEPENDS "${_DIR}/*.h")
        list(APPEND _FILES ${_FOUND})
    endforeach()

    # 4. 호출한 쪽의 변수(OUT_VAR)에 결과 전달
    # 기존 값에 누적 (foreach 등에서 반복 호출 시 덮어쓰기 방지)
    list(APPEND ${OUT_VAR} ${_FILES})
    list(REMOVE_DUPLICATES ${OUT_VAR})
    set(${OUT_VAR} "${${OUT_VAR}}" PARENT_SCOPE)
endfunction()
# 헤더 파일이 있는 디렉토리 목록을 추출하는 함수 정의
function(get_header_paths OUT_VAR SEARCH_DIR)
    message(STATUS "get_header_paths(): ${SEARCH_DIR}")
    set(_FILES "")
    # 1. 지정된 경로에서 재귀적으로 모든 .h 파일 검색
    # SEARCH_DIR 은 단일 경로 또는 경로 리스트("a;b;c") 모두 허용
    foreach(_DIR ${SEARCH_DIR})
        file(GLOB_RECURSE _FOUND CONFIGURE_DEPENDS "${_DIR}/*.h")
        list(APPEND _FILES ${_FOUND})
    endforeach()

    set(_INCLUDE_DIRS "")

    # 2. 각 파일의 디렉토리 경로만 추출
    foreach(_HEADER ${_FILES})
        get_filename_component(_DIR "${_HEADER}" DIRECTORY)
        list(APPEND _INCLUDE_DIRS "${_DIR}")
    endforeach()

    # 3. 중복 제거
    list(REMOVE_DUPLICATES _INCLUDE_DIRS)

    # 4. 호출한 쪽의 변수(OUT_VAR)에 결과 전달
    # 기존 값에 누적 (foreach 등에서 반복 호출 시 덮어쓰기 방지)
    list(APPEND ${OUT_VAR} ${_INCLUDE_DIRS})
    list(REMOVE_DUPLICATES ${OUT_VAR})
    set(${OUT_VAR} "${${OUT_VAR}}" PARENT_SCOPE)
endfunction()
# 파일 목록에서 디렉토리 목록을 추출하는 함수 정의
function(get_filelist_paths OUT_VAR FILE_LIST)
    message(STATUS "get_filelist_paths(): ${FILE_LIST}")
    set(_PATH "")

    # 2. 각 파일의 디렉토리 경로만 추출
    foreach(_FILE ${FILE_LIST})
        if(NOT EXISTS "${_FILE}")
            list(APPEND _MISSING_FILE_LIST"${_FILE}")
        else()
            get_filename_component(_DIR "${_FILE}" DIRECTORY)
            file(GLOB SOURCES CONFIGURE_DEPENDS "${_FILE}")
            list(APPEND _PATH "${_DIR}")
        endif()
    endforeach()

    if(_MISSING_FILE_LIST)
        list(JOIN _MISSING_FILE_LIST "\n  " _MISSING_FILE_LIST_TEXT)
        message(FATAL_ERROR "missing files:\n  ${_MISSING_FILE_LIST_TEXT}")
    endif()

    # 3. 중복 제거
    list(REMOVE_DUPLICATES _PATH)

    # 4. 호출한 쪽의 변수(OUT_VAR)에 결과 전달
    # 기존 값에 누적 (foreach 등에서 반복 호출 시 덮어쓰기 방지)
    list(APPEND ${OUT_VAR} ${_PATH})
    list(REMOVE_DUPLICATES ${OUT_VAR})
    set(${OUT_VAR} "${${OUT_VAR}}" PARENT_SCOPE)
endfunction()

function(set_depend_files FILE_LIST)
    message(STATUS "set_depend_files(): ${FILE_LIST}")
    foreach(_FILE ${FILE_LIST})
        if(NOT EXISTS "${_FILE}")
            list(APPEND _MISSING_FILE_LIST"${_FILE}")
        else()
            file(GLOB SOURCES CONFIGURE_DEPENDS "${_FILE}")
        endif()
    endforeach()

    if(_MISSING_FILE_LIST)
        list(JOIN _MISSING_FILE_LIST "\n  " _MISSING_FILE_LIST_TEXT)
        message(FATAL_ERROR "missing files:\n  ${_MISSING_FILE_LIST_TEXT}")
    endif()
endfunction()

