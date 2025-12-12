import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15

Window {
    id: mainWindow
    // Mengatur ukuran window sesuai layar penuh
    width: Screen.width
    height: Screen.height
    minimumWidth: 1024  // Ukuran minimum window
    minimumHeight: 600

    // Posisi di (0,0) karena full screen
    x: 0
    y: 0

    visible: true
    title: "Sigmaterial"
    flags: Qt.Window | Qt.FramelessWindowHint    // Properties di level Window
    property var stackView: null  // Reference untuk stackView
    property var selectedProduct: null  // Store selected product data
    
    // Bind properties from C++
    property bool loggedIn: appLogic ? appLogic.loggedIn : false
    property string currentPage: appLogic ? appLogic.currentPage : "dashboard"    // Connect to C++ navigation signal
    Connections {
        target: appLogic
        function onNavigationRequested(qmlFile) {
            if (stackView) {
                stackView.replace(qmlFile);
            }
        }
        function onLoggedInChanged() {
            if (stackView) {
                if (appLogic.loggedIn) {
                    // User logged in, navigate to dashboard
                    stackView.replace("qrc:/Dashboard.qml");
                } else {
                    // User logged out, return to login
                    stackView.replace(loginComponent);
                }
            }
        }
    }

    // Forward navigation to C++
    function navigateToPage(page) {
        if (appLogic) {
            appLogic.navigateToPage(page);
        }
    }

    // Logout function to be called from QML pages
    function logout() {
        if (appLogic) {
            appLogic.logout();
        }
    }

    // Membuat window dapat di-drag
    MouseArea {
        anchors.fill: parent
        property point lastMousePos: Qt.point(0, 0)
        
        onPressed: function(mouse) { 
            lastMousePos = Qt.point(mouse.x, mouse.y)
        }
        onPositionChanged: function(mouse) {
            if (pressed) {
                mainWindow.x += (mouse.x - lastMousePos.x)
                mainWindow.y += (mouse.y - lastMousePos.y)
            }
        }
    }

    // Header dengan tombol window controls
    Rectangle {
        id: titleBar
        width: parent.width
        height: 32
        color: "#1A1A1A"
        z: 1

        Row {
            anchors.right: parent.right
            spacing: 0

            // Minimize Button
            Rectangle {
                width: 46
                height: 32
                color: "transparent"
                
                Text {
                    anchors.centerIn: parent
                    text: "−"
                    color: "#FFFFFF"
                    font.pixelSize: 16
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: mainWindow.showMinimized()
                    hoverEnabled: true
                    onEntered: parent.color = "#404040"
                    onExited: parent.color = "transparent"
                }
            }

            // Maximize/Restore Button
            Rectangle {
                width: 46
                height: 32
                color: "transparent"
                
                Text {
                    anchors.centerIn: parent
                    text: "□"
                    color: "#FFFFFF"
                    font.pixelSize: 14
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (mainWindow.visibility === Window.Maximized) {
                            mainWindow.showNormal();
                        } else {
                            mainWindow.showMaximized();
                        }
                    }
                    hoverEnabled: true
                    onEntered: parent.color = "#404040"
                    onExited: parent.color = "transparent"
                }
            }

            // Close Button
            Rectangle {
                width: 46
                height: 32
                color: "transparent"
                
                Text {
                    anchors.centerIn: parent
                    text: "×"
                    color: "#FFFFFF"
                    font.pixelSize: 16
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: mainWindow.close()
                    hoverEnabled: true
                    onEntered: parent.color = "#FF0000"
                    onExited: parent.color = "transparent"
                }
            }
        }
    }

    // Content area
    Rectangle {
        id: contentArea
        anchors.top: titleBar.bottom
        width: parent.width
        height: parent.height - titleBar.height
        color: "#f0f1f3"
        Component {
            id: loginComponent
            Login {
                onLoginSuccess: {
                    if (appLogic) {
                        appLogic.login();
                    }
                }
            }
        }        Component {
            id: dashboardComponent
            Loader {
                source: "Dashboard.qml"
            }
        }

        Component {
            id: stockComponent
            Stock {}
        }

        Component {
            id: manageStoreComponent
            ManageStore {}
        }
        StackView {
            id: stackView
            anchors.fill: parent
            initialItem: loginComponent

            // Nonaktifkan animasi transisi
            pushEnter: null
            pushExit: null
            popEnter: null
            popExit: null
            replaceEnter: null
            replaceExit: null

            // Assign stackView reference when component completes
            Component.onCompleted: {
                mainWindow.stackView = stackView
            }
        }
    }
}
