include(../../folderlistmodel/folderlistmodel.cmake)

set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTORCC ON)

add_executable(simpleui
    main.cpp
    simplelist.cpp
    simplelist.h
    simpleslots.cpp
    placesmodel.cpp
    placesmodel.h
    terminalfolderapp.cpp
    terminalfolderapp.h
    res.qrc
    ${folderlistmodel_SRCS}
)

target_compile_definitions(simpleui PRIVATE
    REGRESSION_TEST_FOLDERLISTMODEL
    SIMPLE_UI
    SIMULATE_LONG_ACTION
    DEBUG_EXT_FS_WATCHER
)

target_include_directories(simpleui PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${folderlistmodel_INCLUDE_DIRS}
)

target_link_libraries(simpleui
    Qt${QT_MAJOR_VERSION}::Core
    Qt${QT_MAJOR_VERSION}::Gui
    Qt${QT_MAJOR_VERSION}::Qml
    Qt${QT_MAJOR_VERSION}::Quick
    Qt${QT_MAJOR_VERSION}::Widgets
    ${SAMBA_LIBRARIES}
)
