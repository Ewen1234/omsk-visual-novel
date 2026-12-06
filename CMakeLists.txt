# Проект визуальной новеллы «Омск: Город между строк» для ОС Аврора.
# Структура повторяет стандартный шаблон CMake-проекта Aurora IDE
# (Qt 5 + auroraapp). Перед сборкой сверьте с шаблоном вашей версии SDK:
# File → New Project → Aurora OS Application (CMake).

cmake_minimum_required(VERSION 3.5)

project(ru.example.OmskVisualNovel CXX)

find_package(Qt5 COMPONENTS Core Gui Qml Quick REQUIRED)

include(FindPkgConfig)
pkg_search_module(AURORA auroraapp REQUIRED)

set(CMAKE_AUTOMOC ON)
set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(${PROJECT_NAME}
    src/main.cpp
    src/GameController.h
    src/GameController.cpp
    src/SaveManager.h
    src/SaveManager.cpp
)

target_compile_definitions(${PROJECT_NAME} PRIVATE
    $<$<OR:$<CONFIG:Debug>,$<CONFIG:RelWithDebInfo>>:QT_QML_DEBUG>
)

target_include_directories(${PROJECT_NAME} PRIVATE ${AURORA_INCLUDE_DIRS})

target_link_libraries(${PROJECT_NAME}
    Qt5::Core
    Qt5::Gui
    Qt5::Qml
    Qt5::Quick
    ${AURORA_LDFLAGS}
)

install(TARGETS ${PROJECT_NAME} RUNTIME DESTINATION bin)
install(DIRECTORY qml    DESTINATION share/${PROJECT_NAME})
install(DIRECTORY data   DESTINATION share/${PROJECT_NAME})
install(DIRECTORY assets DESTINATION share/${PROJECT_NAME})
install(FILES ${PROJECT_NAME}.desktop DESTINATION share/applications)

foreach(_size 86x86 108x108 128x128 172x172)
    install(FILES icons/${_size}/${PROJECT_NAME}.png
            DESTINATION share/icons/hicolor/${_size}/apps)
endforeach()

# Чтобы QML/JSON/ассеты были видны в дереве проекта Aurora IDE.
file(GLOB_RECURSE QML_FILES qml/*.qml)
file(GLOB_RECURSE DATA_FILES data/*)
add_custom_target(distfiles SOURCES
    ${PROJECT_NAME}.desktop
    rpm/${PROJECT_NAME}.spec
    ${QML_FILES}
    ${DATA_FILES}
)
