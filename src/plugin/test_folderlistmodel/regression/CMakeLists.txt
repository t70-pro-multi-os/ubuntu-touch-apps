include(../../folderlistmodel/folderlistmodel.cmake)

add_executable(tst_folderlistmodel
    tst_folderlistmodel.cpp
    tempfiles.cpp
    ../../folderlistmodel/smb/qsambaclient/test/testqsambasuite.cpp
    ${folderlistmodel_SRCS}
)

target_compile_definitions(tst_folderlistmodel PRIVATE REGRESSION_TEST_FOLDERLISTMODEL)

target_include_directories(tst_folderlistmodel PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${folderlistmodel_INCLUDE_DIRS}
    ../../folderlistmodel/smb/qsambaclient/test
)

target_link_libraries(tst_folderlistmodel
    Qt${QT_MAJOR_VERSION}::Core
    Qt${QT_MAJOR_VERSION}::Gui
    Qt${QT_MAJOR_VERSION}::Qml
    Qt${QT_MAJOR_VERSION}::Quick
    Qt${QT_MAJOR_VERSION}::Widgets
    Qt${QT_MAJOR_VERSION}::Test
    ${SAMBA_LIBRARIES}
)

add_test(NAME folderlistmodel COMMAND tst_folderlistmodel)
set_tests_properties(folderlistmodel PROPERTIES
    ENVIRONMENT "QT_QPA_PLATFORM=minimal"
    TIMEOUT 900
)
