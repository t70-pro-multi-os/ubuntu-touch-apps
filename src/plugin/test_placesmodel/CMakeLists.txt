add_executable(tst_placesmodel
    placesmodeltest.cpp
    ../placesmodel/placesmodel.cpp
    ../placesmodel/qmtabparser.cpp
)

target_compile_definitions(tst_placesmodel PRIVATE REGRESSION_TEST_PLACES_MODEL)

target_include_directories(tst_placesmodel PRIVATE ../placesmodel)

target_link_libraries(tst_placesmodel
    Qt${QT_MAJOR_VERSION}::Core
    Qt${QT_MAJOR_VERSION}::Test
)

add_test(NAME placesmodel COMMAND tst_placesmodel)
set_tests_properties(placesmodel PROPERTIES TIMEOUT 900)
