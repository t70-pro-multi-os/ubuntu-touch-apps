add_custom_target(tst_placesmodel ALL
    COMMAND qmake ${CMAKE_CURRENT_SOURCE_DIR}/test_placesmodel.pro
    COMMAND $(MAKE)
    WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
    COMMENT "Building the placesmodel unit tests"
)

add_test(NAME placesmodel COMMAND ${CMAKE_CURRENT_BINARY_DIR}/tst_placesmodeltest)
set_tests_properties(placesmodel PROPERTIES TIMEOUT 900)
