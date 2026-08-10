add_custom_target(tst_folderlistmodel ALL
    COMMAND qmake DEFINES+=DO_NOT_USE_TAG_LIB
            ${CMAKE_CURRENT_SOURCE_DIR}/regression_folderlilstmodel.pro
    COMMAND $(MAKE)
    WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
    COMMENT "Building the folderlistmodel regression tests"
)

add_test(NAME folderlistmodel COMMAND ${CMAKE_CURRENT_BINARY_DIR}/regression_folderlilstmodel)
set_tests_properties(folderlistmodel PROPERTIES
    ENVIRONMENT "QT_QPA_PLATFORM=minimal"
    TIMEOUT 900
)
