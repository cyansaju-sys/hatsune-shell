# Decoración de ventanas Hatsune, basada en Breeze 6.8.3 del KDE VDG
# (https://invent.kde.org/plasma/breeze, carpetas kdecoration y libbreezecommon).
cmake_minimum_required(VERSION 3.16)
project(hatsune-decoration VERSION 6.8.3)

set(KF6_MIN_VERSION "6.30.0")
set(KDE_COMPILERSETTINGS_LEVEL "5.82")
set(QT_MIN_VERSION "6.11.0")
set(QT_MAJOR_VERSION 6)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(QT_NO_CREATE_VERSIONLESS_TARGETS ON)
set(QT_NO_CREATE_VERSIONLESS_FUNCTIONS ON)

find_package(ECM ${KF6_MIN_VERSION} REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

include(KDEInstallDirs6)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)

find_package(Qt6 ${QT_MIN_VERSION} REQUIRED CONFIG COMPONENTS Core Gui Widgets DBus)
find_package(KF6 ${KF6_MIN_VERSION} REQUIRED COMPONENTS
    ColorScheme
    Config
    CoreAddons
    GuiAddons
    I18n
    IconThemes
    KCMUtils
    WindowSystem)
find_package(KDecoration3 REQUIRED)

# Igual que en Breeze: las traducciones se toman de las del sistema
add_definitions(-DTRANSLATION_DOMAIN="breeze_kwin_deco")
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/libbreezecommon ${CMAKE_CURRENT_BINARY_DIR}/libbreezecommon)

add_subdirectory(libbreezecommon)
add_subdirectory(kdecoration)
