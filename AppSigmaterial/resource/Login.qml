import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15

Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: "#ffc800"
    signal loginSuccess

    // Background image
    Image {
        anchors.fill: parent
        source: "../assets/Intersect.png"
        width: parent.width
        fillMode: Image.PreserveAspectCrop
    }

    // Properties untuk menyimpan nilai input
    property string password: ""
    property string username: ""
    property string fullName: ""
    property string confirmPassword: ""
    property bool isRegistering: false
    property string errorMessage: ""

    Row {
        anchors.fill: parent
        anchors.margins: 40
        spacing: 40

        // Kolom kiri: Logo dan judul
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 20
            width: parent.width / 2
            
            Image {
                source: "../assets/logoSigmaterial.png"
                width: parent.width * 0.25
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
            }
            
            Text {
                text: "SIGMATERIAL"
                font.pointSize: 48
                font.bold: true
                font.family: "Inter"
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
        
        // Kolom kanan: Form login
        Item {
            width: parent.width / 2.2
            height: parent.height * 0.8
            anchors.verticalCenter: parent.verticalCenter

            // Kotak putih transparan sebagai background
            Rectangle {
                anchors.fill: parent
                radius: 15
                color: "#ffffff"
                opacity: 0.75
                border.color: "#dddddd"
                border.width: 1
                z: -1
            }
            
            // Form login di atas background, tetap solid
            Column {
                anchors.centerIn: parent
                spacing: 12
                width: parent.width * 0.8

                Text {
                    text: isRegistering ? "Create Account" : "Login to your account"
                    font.pointSize: 20
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: "black"
                }

                // Error message display
                Rectangle {
                    width: parent.width
                    height: errorText.contentHeight + 20
                    color: "#ffebee"
                    border.color: "#f44336"
                    radius: 5
                    visible: errorMessage !== ""
                    
                    Text {
                        id: errorText
                        anchors.centerIn: parent
                        text: errorMessage
                        color: "#f44336"
                        font.pointSize: 10
                        wrapMode: Text.WordWrap
                        width: parent.width - 20
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
                
                // Username field
                Text {
                    text: "Username *"
                    color: "#333333"
                    font.pointSize: 12
                    font.bold: true
                }
                TextField {
                    id: usernameField
                    width: parent.width
                    placeholderText: "Enter your username"
                    color: "black"
                    onTextChanged: username = text
                    background: Rectangle {
                        radius: 5
                        border.color: "lightgray"
                        color: "white"
                    }
                }

                // Full name field (only for registration)
                Text {
                    text: "Full Name"
                    color: "#333333"
                    font.pointSize: 12
                    font.bold: true
                    visible: isRegistering
                }
                TextField {
                    id: fullNameField
                    width: parent.width
                    placeholderText: "Enter your full name (optional)"
                    color: "black"
                    visible: isRegistering
                    onTextChanged: fullName = text
                    background: Rectangle {
                        radius: 5
                        border.color: "lightgray"
                        color: "white"
                    }
                }

                // Password field
                Text {
                    text: "Password *"
                    color: "#333333"
                    font.pointSize: 12
                    font.bold: true
                }
                TextField {
                    id: passwordField
                    width: parent.width
                    placeholderText: "Enter your password"
                    color: "black"
                    echoMode: TextInput.Password
                    onTextChanged: password = text
                    background: Rectangle {
                        radius: 5
                        border.color: "lightgray"
                        color: "white"
                    }
                }
                
                // Confirm password field (only for registration)
                Text {
                    text: "Confirm Password *"
                    color: "#333333"
                    font.pointSize: 12
                    font.bold: true
                    visible: isRegistering
                }
                TextField {
                    id: confirmPasswordField
                    width: parent.width
                    placeholderText: "Re-enter your password"
                    color: "black"
                    echoMode: TextInput.Password
                    visible: isRegistering
                    onTextChanged: confirmPassword = text
                    background: Rectangle {
                        radius: 5
                        border.color: "lightgray"
                        color: "white"
                    }
                }

                // Main action button (Login/Register)
                Rectangle {
                    width: parent.width
                    height: 40
                    radius: 5
                    color: "#1a1a1a"
                    anchors.horizontalCenter: parent.horizontalCenter

                    Text {
                        anchors.centerIn: parent
                        text: isRegistering ? "Create Account" : "Sign In"
                        color: "white"
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: parent.color = "#404040"
                        onExited: parent.color = "#1a1a1a"
                        cursorShape: Qt.PointingHandCursor
                        
                        onClicked: {
                            errorMessage = ""
                            
                            if (isRegistering) {
                                // Registration logic
                                if (username.trim() === "" || password === "") {
                                    errorMessage = "Please fill in all required fields"
                                    return
                                }
                                
                                if (password !== confirmPassword) {
                                    errorMessage = "Passwords do not match"
                                    return
                                }
                                
                                if (password.length < 6) {
                                    errorMessage = "Password must be at least 6 characters long"
                                    return
                                }
                                
                                // Call database registration
                                if (database.createUser(username.trim(), password, fullName.trim())) {
                                    // Auto login after successful registration
                                    if (database.authenticateUser(username.trim(), password)) {
                                        loginSuccess()
                                    } else {
                                        errorMessage = "Registration successful but login failed"
                                    }
                                } else {
                                    errorMessage = "Registration failed. Username may already exist."
                                }
                            } else {
                                // Login logic
                                if (username.trim() === "" || password === "") {
                                    errorMessage = "Please enter username and password"
                                    return
                                }
                                
                                // Try to authenticate user
                                if (database.authenticateUser(username.trim(), password)) {
                                    loginSuccess()
                                } else {
                                    errorMessage = "Invalid username or password"
                                }
                            }
                        }
                    }
                }

                // Toggle between login and registration
                Text {
                    text: isRegistering ? "Already have an account? Sign In" : "Don't have an account? Create Account"
                    color: "#1a1a1a"
                    font.pointSize: 10
                    anchors.horizontalCenter: parent.horizontalCenter
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            isRegistering = !isRegistering
                            errorMessage = ""
                            // Clear all fields when switching
                            passwordField.text = ""
                            usernameField.text = ""
                            fullNameField.text = ""
                            confirmPasswordField.text = ""
                        }
                        cursorShape: Qt.PointingHandCursor
                    }
                }
                  // Forgot password (only for login)
                Text {
                    text: "Forgot password?"
                    color: "#1a1a1a"
                    font.pointSize: 10
                    visible: !isRegistering
                    anchors.horizontalCenter: parent.horizontalCenter
                    font.underline: forgotPasswordMouseArea.containsMouse
                    
                    MouseArea {
                        id: forgotPasswordMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            forgotPasswordDialog.openDialog()
                        }
                        cursorShape: Qt.PointingHandCursor
                    }
                }            }
        }
    }

    // Forgot Password Dialog
    ForgotPasswordDialog {
        id: forgotPasswordDialog
        onPasswordResetSuccess: {
            errorMessage = ""
            // Optionally show a success message on login page
        }
    }
}
