cmake_minimum_required(VERSION 3.22)
# cmake_policy(SET CMP0076 OLD)

# Zshot version (Zshot 1.x is based on Flameshot 15.0.0)
set(FLAMESHOT_VERSION 1.1.4)

# Flameshot-org
set(GIT_API_URL "https://api.github.com/repos/flameshot-org/flameshot/releases/latest")

project(
  flameshot
  VERSION ${FLAMESHOT_VERSION}
  LANGUAGES CXX)
set(PROJECT_NAME_CAPITALIZED "Flameshot")

include(FetchContent)
#Must be set before fetching external content!
#QT_DEFAULT_MAJOR_VERSION used by QHotkey
set(QT_DEFAULT_MAJOR_VERSION 6 CACHE STRING "")
#QT_VERSION_MAJOR used by Flameshot and QtColorWidgets
set(QT_VERSION_MAJOR 6 CACHE STRING "")
#BUILD_SHARED_LIBS used by QHotkey and QtColorWidgets
option(BUILD_SHARED_LIBS OFF)
#QHOTKEY_INSTALL used by QHotkey; must be disabled on Windows
if(WIN32)
set(QHOTKEY_INSTALL OFF CACHE BOOL "qHotkey install")
endif()

#Needed due to linker error with QtColorWidget
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

# Control Flow Guard. Both flags are required: /guard:cf instruments the code,
# /GUARD:CF marks the image. Above add_subdirectory() so vendored targets get it too.
if(MSVC)
  add_compile_options(/guard:cf)
  add_link_options(/GUARD:CF)
endif()

# Dependency can be fetched via flatpak builder
if(EXISTS "${CMAKE_SOURCE_DIR}/external/Qt-Color-Widgets/CMakeLists.txt")
  add_subdirectory("${CMAKE_SOURCE_DIR}/external/Qt-Color-Widgets" EXCLUDE_FROM_ALL)
else()
  FetchContent_Declare(
    qtColorWidgets
    GIT_REPOSITORY https://gitlab.com/mattbas/Qt-Color-Widgets.git
    GIT_TAG 5d52e907e50dc88cf969b41cea44665ff6c475b1
  )
  #Workaround for duplicate GUID in windows WIX installer
  if(WIN32)
    FetchContent_GetProperties(qtColorWidgets)
    if(NOT qtcolorwidgets_POPULATED)
      FetchContent_Populate(qtColorWidgets)
      add_subdirectory(${qtcolorwidgets_SOURCE_DIR} ${qtcolorwidgets_BINARY_DIR} EXCLUDE_FROM_ALL)
    endif()
  else()
    FetchContent_MakeAvailable(qtColorWidgets)
  endif()
endif()

# This can be read from ${PROJECT_NAME} after project() is called
if(APPLE)
  set(CMAKE_OSX_DEPLOYMENT_TARGET "10.15" CACHE STRING "Minimum OS X deployment version")
endif()


# Configuration options
set(DEFAULT_USE_PORTABLE_CONFIG FALSE)
if(WIN32)
  set(DEFAULT_USE_PORTABLE_CONFIG TRUE)
  # For Windows RC file.
  add_definitions(-DFLAMESHOT_VERSION_MAJOR=${CMAKE_PROJECT_VERSION_MAJOR})
  add_definitions(-DFLAMESHOT_VERSION_MINOR=${CMAKE_PROJECT_VERSION_MINOR})
  add_definitions(-DFLAMESHOT_VERSION_BUGFIX=${CMAKE_PROJECT_VERSION_PATCH})
  add_definitions(-DFLAMESHOT_VERSION_BUILD=1)
  add_definitions(-DFLAMESHOT_VERSION_STRING="${PROJECT_VERSION}")
elseif(APPLE)
  set(Qt6_DIR "$(brew --prefix qt6)/lib/cmake/Qt6/" CACHE PATH "directory where Qt6Config.cmake exists.")
endif()
set(USE_PORTABLE_CONFIG
  ${DEFAULT_USE_PORTABLE_CONFIG}
  CACHE BOOL "Store config in application folder")

option(FLAMESHOT_DEBUG_CAPTURE "Enable mode to make debugging easier" OFF)
option(USE_MONOCHROME_ICON "Build using monochrome icon as default" OFF)
option(GENERATE_TS "Regenerate translation source files" OFF)
option(USE_KDSINGLEAPPLICATION "Use KDSingleApplication library" ON)
option(USE_BUNDLED_KDSINGLEAPPLICATION "Use a bundled version of the KDSingleApplication library" ${USE_KDSINGLEAPPLICATION})
option(USE_LAUNCHER_ABSOLUTE_PATH "Use absolute path for the desktop launcher" ON)
option(USE_WAYLAND_CLIPBOARD "USE KF Gui Wayland Clipboard" OFF)
# Zshot: the update checker reads Flameshot releases, so it is off by default
option(DISABLE_UPDATE_CHECKER "Disable check for updates" ON)
option(ENABLE_IMGUR "Enable Imgur Uploader" OFF)
# Zshot: build for the Microsoft Store package (packaging/msix): the Store
# handles updates and startup, so the app does not
option(ZSHOT_STORE_BUILD "Build for the Microsoft Store (MSIX) package" OFF)

if(ENABLE_IMGUR)
  add_compile_definitions(ENABLE_IMGUR)
endif()

if(DISABLE_UPDATE_CHECKER)
  add_compile_definitions(DISABLE_UPDATE_CHECKER)
endif()

include(cmake/StandardProjectSettings.cmake)

add_library(project_options INTERFACE)
target_compile_features(project_options INTERFACE cxx_std_20)

add_library(project_warnings INTERFACE)

# enable cache system
include(cmake/Cache.cmake)

# standard compiler warnings
include(cmake/CompilerWarnings.cmake)
# set_project_warnings(project_warnings)

# sanitizer options if supported by compiler
include(cmake/Sanitizers.cmake)
enable_sanitizers(project_options)

if(USE_KDSINGLEAPPLICATION)
  if(USE_BUNDLED_KDSINGLEAPPLICATION)
    set(KDSingleApplication_EXAMPLES OFF CACHE BOOL "Don't build the examples")
    set(KDSingleApplication_STATIC ON CACHE BOOL "Build static versions of the libraries")

    # Check if KDSingleApplication is available locally
    if(EXISTS "${CMAKE_SOURCE_DIR}/external/KDSingleApplication/CMakeLists.txt")
      add_subdirectory("${CMAKE_SOURCE_DIR}/external/KDSingleApplication")
    else()
      FetchContent_Declare(
        kdsingleApplication
        GIT_REPOSITORY https://github.com/KDAB/KDSingleApplication.git
        GIT_TAG v1.2.1
      )
      FetchContent_MakeAvailable(kdsingleApplication)
    endif()
  else()
    find_package(KDSingleApplication-qt6 REQUIRED)
  endif()
endif()

# allow for static analysis options (include after kdsingleApplication because
# of potential conflict if ENABLE_QT_DEPRECATION_CHECK is used)
include(cmake/StaticAnalyzers.cmake)

# ToDo: Check if this is used anywhere
option(BUILD_STATIC_LIBS ON)

if(WIN32 OR APPLE)
  FetchContent_Declare(
    qHotKey
    GIT_REPOSITORY https://github.com/flameshot-org/QHotkey
    GIT_TAG master
  )
  FetchContent_MakeAvailable(QHotKey)
endif()

add_subdirectory(src)

# USE_PORTABLE_CONFIG and ZSHOT_STORE_BUILD only reach the files that read
# them, so one build folder can switch between the installer, portable and
# Store variants by recompiling a few files (CI builds all three in a row).
if(USE_PORTABLE_CONFIG)
  set_property(SOURCE ${CMAKE_SOURCE_DIR}/src/utils/confighandler.cpp
               DIRECTORY ${CMAKE_SOURCE_DIR}/src
               APPEND PROPERTY COMPILE_DEFINITIONS USE_PORTABLE_CONFIG)
endif()
if(ZSHOT_STORE_BUILD)
  set_property(SOURCE ${CMAKE_SOURCE_DIR}/src/core/phonehome.cpp
                      ${CMAKE_SOURCE_DIR}/src/config/generalconf.cpp
               DIRECTORY ${CMAKE_SOURCE_DIR}/src
               APPEND PROPERTY COMPILE_DEFINITIONS ZSHOT_STORE_BUILD)
endif()

# CPack
set(CPACK_PACKAGE_VENDOR "Zshot")
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Zshot - screenshots with annotations and beautiful backgrounds (based on Flameshot).")
set(CPACK_PACKAGE_VERSION ${PROJECT_VERSION})
set(CPACK_PACKAGE_HOMEPAGE_URL "https://github.com/locphamnguyen/Zshot")
set(CPACK_PACKAGE_CONTACT "Nguyen Tien Loc <locnt@locnguyendata.com>")
set(CPACK_PACKAGE_ICON "${CMAKE_SOURCE_DIR}/data/img/app/zshot.svg") # TODO: Can any generator make
# use of this?
set(CPACK_PACKAGE_DESCRIPTION_FILE "${CMAKE_SOURCE_DIR}/README.md") # TODO: Where is this used? Do we need a better
# source?

if(WIN32)
  # Include all dynamically linked runtime libraries such as MSVCRxxx.dll
  include(InstallRequiredSystemLibraries)

  if(USE_PORTABLE_CONFIG)
    set(CPACK_PACKAGE_FILE_NAME "zshot-${PROJECT_VERSION}-win64")
    set(CPACK_GENERATOR ZIP)

  else()
    set(CPACK_GENERATOR WIX ZIP)
    # Zshot: the executable is zshot.exe (the project keeps its upstream name)
    set(CPACK_PACKAGE_NAME "Zshot")
    set(CPACK_PACKAGE_FILE_NAME "Zshot-${PROJECT_VERSION}-win64")
    set(CPACK_PACKAGE_INSTALL_DIRECTORY "Zshot")
    set(CPACK_PACKAGE_EXECUTABLES zshot "Zshot")
    set(CPACK_CREATE_DESKTOP_LINKS zshot)

    # WIX (Windows .msi installer)
    # 48x48 pixels
    set(CPACK_WIX_PRODUCT_ICON "${CMAKE_SOURCE_DIR}/data/img/app/zshot.ico")
    # Supported languages can be found at http://wixtoolset.org/documentation/manual/v3/wixui/wixui_localization.html
    # set(CPACK_WIX_CULTURES "ar-SA,bg-BG,ca-ES,hr-HR,cs-CZ,da-DK,nl-NL,en-US,et-EE,fi-FI,fr-FR,de-DE")
    set(CPACK_WIX_UI_BANNER "${CMAKE_SOURCE_DIR}/packaging/win-installer/Bitmaps/CPACK_WIX_UI_BANNER.BMP")
    set(CPACK_WIX_UI_DIALOG "${CMAKE_SOURCE_DIR}/packaging/win-installer/Bitmaps/CPACK_WIX_UI_DIALOG.BMP")
    set(CPACK_WIX_PROPERTY_ARPHELPLINK "${CPACK_PACKAGE_HOMEPAGE_URL}")
    set(CPACK_WIX_PROPERTY_ARPURLINFOABOUT "${CPACK_PACKAGE_HOMEPAGE_URL}")
    set(CPACK_WIX_ROOT_FEATURE_DESCRIPTION "${CPACK_PACKAGE_DESCRIPTION_SUMMARY}")
    set(CPACK_WIX_LIGHT_EXTRA_FLAGS "-dcl:high") # set high compression

    set(CPACK_RESOURCE_FILE_LICENSE "${CMAKE_SOURCE_DIR}/packaging/win-installer/LICENSE/GPL-3.0.txt")
    set(CPACK_RESOURCE_FILE_README "${CMAKE_SOURCE_DIR}/README.md")

    set(CPACK_WIX_UPGRADE_GUID "7B1D5E2C-4A8F-4C35-9E61-3F0B2D7A9C14")
  endif()
elseif(APPLE)
  set(CPACK_INCLUDE_TOPLEVEL_DIRECTORY 0)
  set(CPACK_PACKAGE_FILE_NAME "zshot-${PROJECT_VERSION}-osx")
  set(CPACK_GENERATOR ZIP)
else()
  set(CPACK_PACKAGE_FILE_NAME "zshot-${PROJECT_VERSION}-linux")
  set(CPACK_GENERATOR TGZ)
  set(CPACK_SOURCE_GENERATOR TGZ)
endif()

include(CPack)
