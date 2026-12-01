# Disable TagLib in folderlistmodel plugin
ADD_DEFINITIONS(-DDO_NOT_USE_TAG_LIB)

add_subdirectory(folderlistmodel)
add_subdirectory(placesmodel)
add_subdirectory(archives)

add_subdirectory(test_placesmodel)

if(SAMBA_FOUND)
    add_subdirectory(test_folderlistmodel/regression)
    add_subdirectory(test_folderlistmodel/simpleUI)
    add_subdirectory(folderlistmodel/smb/qsambaclient/test)
else()
    message(STATUS "folderlistmodel tests disabled: no libsmbclient installed")
endif()
