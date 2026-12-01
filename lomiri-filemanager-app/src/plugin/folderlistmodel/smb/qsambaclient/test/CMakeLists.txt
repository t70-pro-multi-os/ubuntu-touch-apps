add_executable(tst_qsambaclient
    main_testqsambaclient.cpp
    testqsambasuite.cpp
    testqsambasuite.h

    ../src/smbutil.cpp
    ../src/smbutil.h
    ../src/smbusershare.cpp
    ../src/smbusershare.h
    ../src/smbiteminfo.cpp
    ../src/smbiteminfo.h
    ../src/smbplaces.cpp
    ../src/smbplaces.h
    ../src/smbobject.cpp
    ../src/smbobject.h
    ../src/smblocationdiriterator.cpp
    ../src/smblocationdiriterator.h
    ../src/smblocationitemfile.cpp
    ../src/smblocationitemfile.h
    ../src/smblocationitemdir.cpp
    ../src/smblocationitemdir.h

    ../../../cleanurl.cpp
    ../../../cleanurl.h
    ../../../diriteminfo.cpp
    ../../../diriteminfo.h
    ../../../locationitemdir.cpp
    ../../../locationitemdir.h
    ../../../locationitemdiriterator.cpp
    ../../../locationitemdiriterator.h
    ../../../locationitemfile.cpp
    ../../../locationitemfile.h
    ../../../locationurl.cpp
    ../../../locationurl.h
    ../../../urliteminfo.cpp
    ../../../urliteminfo.h
    ../../../net/netutil.cpp
    ../../../net/netutil.h)

target_compile_definitions(tst_qsambaclient PRIVATE REGRESSION_TEST_QSAMBACLIENT)

target_include_directories(tst_qsambaclient PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ../src
    ../../..
    ../../../net
    ${SAMBA_INCLUDE_DIRS}
)

target_link_libraries(tst_qsambaclient
    Qt${QT_MAJOR_VERSION}::Core
    Qt${QT_MAJOR_VERSION}::Network
    Qt${QT_MAJOR_VERSION}::Test
    ${SAMBA_LIBRARIES}
)
