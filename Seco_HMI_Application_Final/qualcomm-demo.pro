QT += core gui widgets qml quick websockets

TEMPLATE = app

# You can make your code fail to compile if it uses deprecated APIs.
# In order to do so, uncomment the following line.
#DEFINES += QT_DISABLE_DEPRECATED_BEFORE=0x060000    # disables all the APIs deprecated before Qt 6.0.0

QML_IMPORT_PATH += $$PWD/resources/qml

CONFIG += c++17

SOURCES += \
    src/Application.cpp \
    src/AudioService.cpp \
    src/Backend.cpp \
    src/FaceRecognition.cpp \
    src/InspectionService.cpp \
    src/main.cpp

HEADERS += \
    src/Application.h \
    src/AudioService.h \
    src/Backend.h \
    src/FaceRecognition.h \
    src/InspectionService.h

DESTDIR = $$PWD

RESOURCES += \
    resources/resources.qrc \

# Additional import path used to resolve QML modules in Qt Creator's code model
QML_IMPORT_PATH =

# Additional import path used to resolve QML modules just for Qt Quick Designer
QML_DESIGNER_IMPORT_PATH =

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}
else: unix:!android: target.path = /opt/$${TARGET}
!isEmpty(target.path): INSTALLS += target

DISTFILES +=
