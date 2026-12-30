cmake_minimum_required(VERSION 3.16)
project(cutie-sensors VERSION 1.0 LANGUAGES CXX)

set(CMAKE_INCLUDE_CURRENT_DIR ON)

include(GNUInstallDirs)

find_package(Qt6 REQUIRED COMPONENTS Core Quick Qml)

qt_standard_project_setup()

set(cutie-sensors_SOURCES
    src/main.cpp
)

qt_add_resources(APP_RESOURCES
    ${CMAKE_SOURCE_DIR}/src/qml/qml.qrc
)

qt_add_executable(cutie-sensors ${cutie-sensors_SOURCES} ${APP_RESOURCES})

target_include_directories(cutie-sensors PUBLIC src)

target_link_libraries(cutie-sensors PUBLIC Qt::Core Qt::Quick Qt::Qml)

install(TARGETS cutie-sensors RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}")
install(FILES cutie-sensors.desktop DESTINATION "${CMAKE_INSTALL_DATADIR}/applications")
install(FILES cutie-sensors.svg DESTINATION "${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps")
