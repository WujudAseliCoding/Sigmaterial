import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15

Rectangle {
    id: root
    width: parent ? parent.width : 1280
    height: parent ? parent.height : 720
    color: "#f0f1f3"
    readonly property real spacing: 24
    readonly property real sidebarWidth: 280
    
    // Search functionality
    property string searchText: ""
    property bool isSearching: false
    property int searchResultCount: 0
    property var searchTimer: Timer {
        id: searchTimer
        interval: 300  // 300ms debounce
        repeat: false
        onTriggered: {
            performSearchWithTimer(searchText)
        }
    }

    // Search functionality for ManageStore
    property var originalPemasukanData: []
    property var originalPengeluaranData: []
    
    // Function to perform search with debouncing
    function performSearch(text) {
        searchText = text
        searchTimer.restart()
    }
      // Function to perform actual search with timer debouncing
    function performSearchWithTimer(text) {
        var searchQuery = text.toLowerCase().trim()
        isSearching = searchQuery !== ""
        
        if (database) {
            if (searchQuery !== "") {
                // Search in pemasukan data
                var allPemasukan = database.loadPemasukan()
                var filteredPemasukan = allPemasukan.filter(function(item) {
                    var keteranganMatch = item.keterangan && item.keterangan.toLowerCase().indexOf(searchQuery) !== -1
                    var nominalMatch = item.nominal && item.nominal.toString().toLowerCase().indexOf(searchQuery) !== -1
                    var tanggalMatch = item.tanggal && item.tanggal.toLowerCase().indexOf(searchQuery) !== -1
                    var jamMatch = item.jam && item.jam.toLowerCase().indexOf(searchQuery) !== -1
                    return keteranganMatch || nominalMatch || tanggalMatch || jamMatch
                })
                
                // Search in pengeluaran data
                var allPengeluaran = database.loadPengeluaran()
                var filteredPengeluaran = allPengeluaran.filter(function(item) {
                    var keteranganMatch = item.keterangan && item.keterangan.toLowerCase().indexOf(searchQuery) !== -1
                    var nominalMatch = item.nominal && item.nominal.toString().toLowerCase().indexOf(searchQuery) !== -1
                    var tanggalMatch = item.tanggal && item.tanggal.toLowerCase().indexOf(searchQuery) !== -1
                    var jamMatch = item.jam && item.jam.toLowerCase().indexOf(searchQuery) !== -1
                    return keteranganMatch || nominalMatch || tanggalMatch || jamMatch
                })
                
                // Update models with filtered results
                pemasukanModel.clear()
                for (var i = 0; i < filteredPemasukan.length; i++) {
                    pemasukanModel.append(filteredPemasukan[i])
                }
                
                pengeluaranModel.clear()
                for (var j = 0; j < filteredPengeluaran.length; j++) {
                    pengeluaranModel.append(filteredPengeluaran[j])
                }
                
                searchResultCount = filteredPemasukan.length + filteredPengeluaran.length
            } else {
                // Reset to original data
                updatePemasukanData()
                updatePengeluaranData()
                searchResultCount = 0
            }
        }
    }
    
    // Function to clear search
    function clearSearch() {
        searchText = ""
        isSearching = false
        searchResultCount = 0
        updatePemasukanData()
        updatePengeluaranData()
    }

    // ===== ListModels =====
    ListModel {
        id: pemasukanModel
        // Data diisi dari database, tidak perlu ListElement hardcoded
    }

    ListModel {
        id: pengeluaranModel
        // Data diisi dari database, tidak perlu ListElement hardcoded
    }

    // ===== Sidebar =====
    Rectangle {
        id: sidebar
        width: sidebarWidth
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
        }
        color: "#FFC800"

        Rectangle {
            id: logoContainer
            width: parent.width
            height: 120
            color: "transparent"

            Image {
                x: 36
                y: 28
                width: 48
                height: 48
                source: "../assets/Rectangle2807.png"
                cache: true
                fillMode: Image.PreserveAspectFit
            }

            Image {
                x: 96
                y: 37
                width: 161
                height: 30
                source: "../assets/SIGMATERIAL.png"
                cache: true
                fillMode: Image.PreserveAspectFit
            }
        }

        Column {
            anchors.top: logoContainer.bottom
            anchors.topMargin: 40
            width: parent.width
            spacing: 10

            // Dashboard
            Rectangle {
                width: parent.width
                height: 50
                color: mouseAreaDashboard.containsMouse ? "#FFE17F" : "transparent"

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    spacing: 12

                    Image {
                        width: 24
                        height: 24
                        source: "../assets/Home.png"
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        text: "Dashboard"
                        font.pixelSize: 16
                        color: "#1A1A1A"
                    }
                }

                MouseArea {
                    id: mouseAreaDashboard
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: mainWindow.navigateToPage("dashboard")
                }
            }

            // Stok
            Rectangle {
                width: parent.width
                height: 50
                color: mouseAreaStok.containsMouse ? "#FFE17F" : "transparent"

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    spacing: 12

                    Image {
                        width: 24
                        height: 24
                        source: "../assets/stockIcon.png"
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        text: "Stok"
                        font.pixelSize: 16
                        color: "#1A1A1A"
                    }
                }

                MouseArea {
                    id: mouseAreaStok
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: mainWindow.navigateToPage("stock")
                }
            }            // Kelola Toko (highlighted)
            Rectangle {
                width: parent.width
                height: 50
                color: "#FFD84D"

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    spacing: 12

                    Image {
                        width: 24
                        height: 24
                        source: "../assets/ManageStore.png"
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        text: "Kelola Toko"
                        font.pixelSize: 16
                        font.bold: true
                        color: "#1A1A1A"
                    }
                }
            }
        }        // Bottom menu items
        Column {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 40
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 20            // Settings Row with left margin
            Rectangle {
                width: parent.width
                height: 50
                color: settingsMouseArea.containsMouse ? "#FFE17F" : "transparent"
                
                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 24
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12
                    Image {
                        width: 24
                        height: 24
                        source: "../assets/Settings.png"
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        text: "Pengaturan"
                        font.pixelSize: 16
                        color: "#1A1A1A"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: settingsMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        settingsPopup.openSettings();
                    }
                }
            }

            // Logout Rectangle spans full width
            Rectangle {
                width: parent.width
                height: 50
                color: logoutMouseArea.containsMouse ? "#FFE17F" : "transparent"
                
                Row {
                    spacing: 12
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 24
                    
                    Image {
                        width: 24
                        height: 24
                        source: "../assets/LogOut.png"
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        text: "Logout"
                        font.pixelSize: 16
                        color: "#1A1A1A"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: logoutMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        mainWindow.logout()
                    }
                }
            }
        }
    }

    // ===== Header =====
    Rectangle {
        id: header
        anchors {
            left: sidebar.right
            right: parent.right
            top: parent.top
        }
        height: 100
        color: "#FFFFFF"
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 32
            width: 480
            height: 40
            color: "#F3F4F6"
            radius: 5
            border.width: searchField.activeFocus ? 2 : 0
            border.color: "#0F50AA"
            Row {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.rightMargin: 12
                spacing: 8
                clip: true

                Text {
                    text: "🔍"
                    font.pixelSize: 16
                    anchors.verticalCenter: parent.verticalCenter
                    color: searchField.activeFocus ? "#0F50AA" : "#6B7280"
                }

                TextInput {
                    id: searchField
                    anchors.verticalCenter: parent.verticalCenter
                    width: {
                        // Calculate available width dynamically
                        var baseWidth = parent.width - 32; // Account for search icon and spacing
                        var indicatorWidth = 0;
                        
                        if (isSearching) {
                            indicatorWidth += Math.min(80, searchResultText.width + 18); // Search indicator + spacing
                        }
                        if (text !== "") {
                            indicatorWidth += 26; // Clear button + spacing
                        }
                        
                        return Math.max(100, baseWidth - indicatorWidth); // Minimum 100px for input
                    }
                    font.pixelSize: 14
                    color: "#1A1A1A"
                    clip: true
                      Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Cari keterangan, nominal, tanggal..."
                        color: "#6B7280"
                        font.pixelSize: 14
                        visible: !parent.activeFocus && parent.text === ""
                    }
                    
                    onTextChanged: {
                        performSearch(text)
                    }
                }
                
                // Search indicator and clear button
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    
                    // Search result indicator
                    Rectangle {
                        visible: isSearching
                        width: Math.min(80, searchResultText.width + 12) // Limit max width
                        height: 20
                        radius: 10
                        color: searchResultCount > 0 ? "#DCFCE7" : "#FEE2E2"
                        clip: true
                        
                        Text {
                            id: searchResultText
                            anchors.centerIn: parent
                            text: searchResultCount + " hasil"
                            font.pixelSize: 10
                            font.bold: true
                            color: searchResultCount > 0 ? "#16A34A" : "#DC2626"
                            elide: Text.ElideRight
                        }
                    }
                    
                    // Clear button
                    Rectangle {
                        visible: searchField.text !== ""
                        width: 20
                        height: 20
                        radius: 10
                        color: clearMouseArea.containsMouse ? "#FEE2E2" : "#F3F4F6"
                        border.width: 1
                        border.color: "#E5E7EB"
                        
                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            font.pixelSize: 10
                            color: "#6B7280"
                        }
                        
                        MouseArea {
                            id: clearMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                searchField.text = ""
                                clearSearch()
                            }
                        }
                    }
                }
            }
        }        Row {
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 32
            spacing: 12

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: database && database.isUserLoggedIn() ? 
                      (database.getCurrentUser().full_name || database.getCurrentUsername() || "User") : 
                      "Guest"
                font.pixelSize: 16
                color: "#1A1A1A"
            }            // User Profile with high-performance circular image
            CircularProfilePhoto {
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                height: 40
                borderWidth: 2
                borderColor: "#E5E7EB"
                
                source: {
                    if (database && database.isUserLoggedIn()) {
                        var user = database.getCurrentUser()
                        var photoPath = user.profile_photo || ""
                        if (photoPath !== "") {
                            // Convert Windows path to file URL for CircularImage
                            var normalizedPath = photoPath.replace(/\\/g, '/');
                            if (!normalizedPath.startsWith('/')) {
                                normalizedPath = '/' + normalizedPath;
                            }
                            return "file://" + normalizedPath;
                        }
                    }
                    return ""
                }
                
                fallbackText: {
                    if (database && database.isUserLoggedIn()) {
                        var user = database.getCurrentUser()
                        var name = user.full_name || database.getCurrentUsername() || "U"
                        return name.charAt(0).toUpperCase()
                    }
                    return "G"
                }
                
                fallbackBackgroundColor: "#E0E0E0"
                fallbackTextColor: "#1A1A1A"
            }
        }
    }

    // ===== Content Area =====
    Rectangle {
        id: contentArea
        anchors {
            left: sidebar.right
            right: parent.right
            top: header.bottom
            bottom: parent.bottom
            margins: root.spacing
            topMargin: root.spacing - 2
        }
        color: "transparent"

        Row {
            anchors.fill: parent
            spacing: root.spacing

            // Column Pemasukan
            Rectangle {
                id: pemasukanColumn
                width: (parent.width - root.spacing) / 2
                height: parent.height
                color: "#FFFFFF"
                radius: 16

                Rectangle {
                    id: pemasukanHeader
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                    }
                    height: 80
                    color: "transparent"

                    Text {
                        anchors {
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                            leftMargin: 20
                        }
                        text: "Pemasukan"
                        font.pixelSize: 24
                        font.bold: true
                        color: "#1A1A1A"
                    }
                      Button {
                        id: addPemasukanButton
                        anchors {
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                            rightMargin: 20
                        }
                        width: 160
                        height: 40
                        background: Rectangle {
                            id: pemasukanButtonBg
                            color: addPemasukanButton.hovered ? Qt.darker("#10B981", 1.1) : "#10B981"
                            radius: 8
                        }
                        contentItem: Text {
                            text: "Tambah Catatan"
                            color: "#FFFFFF"
                            font.pixelSize: 14
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        hoverEnabled: true
                        onClicked: tambahCatatanDialog.visible = true
                    }
                }                ListView {
                    id: pemasukanList
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: pemasukanHeader.bottom
                        bottom: parent.bottom
                        margins: 16
                        topMargin: 20
                    }
                    spacing: 16
                    clip: true
                    model: pemasukanModel
                    ScrollBar.vertical: ScrollBar {}

                    // Empty state message for pemasukan
                    Rectangle {
                        visible: pemasukanModel.count === 0
                        anchors.centerIn: parent
                        width: parent.width
                        height: 100
                        color: "transparent"
                        
                        Text {
                            anchors.centerIn: parent
                            text: "Belum ada catatan pemasukan"
                            font.pixelSize: 16
                            color: "#6B7280"
                            font.italic: true
                        }
                    }

                    delegate: Rectangle {
                        width: ListView.view.width
                        height: 100
                        radius: 8
                        color: "#F9FAFB"
                        border.color: "#E5E7EB"
                        border.width: 1

                        Row {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 8
                            Column {
                                width: parent.width - 170 // lebih kecil agar muat tombol
                                height: parent.height
                                spacing: 4

                                Row {
                                    spacing: 8
                                    Text {
                                        text: nominal
                                        font.pixelSize: 16
                                        font.bold: true
                                        color: "#10B981"
                                    }                                    // Badge untuk menunjukkan income yang terhubung dengan purchase
                                    Rectangle {
                                        width: 80
                                        height: 20
                                        radius: 10
                                        color: purchase_id && purchase_id !== "" ? "#3B82F6" : "transparent"
                                        visible: purchase_id && purchase_id !== ""
                                        
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Auto"
                                            font.pixelSize: 10
                                            font.bold: true
                                            color: "#FFFFFF"
                                        }
                                    }
                                }

                                Text {
                                    text: keterangan
                                    font.pixelSize: 14
                                    color: "#374151"
                                }

                                Text {
                                    text: tanggal + " - " + jam
                                    font.pixelSize: 12
                                    color: "#6B7280"
                                }
                            }

                            Button {
                                width: 70
                                height: 28
                                anchors.verticalCenter: parent.verticalCenter
                                background: Rectangle {
                                    color: parent.hovered ? Qt.darker("#e9e7e7", 1.2) : "#e9e7e7"
                                    radius: 4
                                }
                                contentItem: Text {
                                    text: "Edit"
                                    font.pixelSize: 12
                                    color: "#1F2937"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }                                hoverEnabled: true
                                onClicked: {
                                    editIndex = index;
                                    editDialogType = "pemasukan";
                                    var item = pemasukanModel.get(index);
                                    if (item) {
                                        // Check if this income is linked to a purchase
                                        if (item.purchase_id && item.purchase_id !== "") {
                                            syncWarningDialog.warningType = "edit";
                                            syncWarningDialog.itemType = "pemasukan";
                                            syncWarningDialog.targetItem = item;
                                            syncWarningDialog.open();
                                        } else {
                                            editNominalField.text = item.nominal.replace("Rp ", "").replace(/\./g, "");
                                            editKeteranganField.text = item.keterangan;
                                            editDialog.open();
                                        }
                                    }
                                }
                            }
                            Button {
                                width: 70
                                height: 28
                                anchors.verticalCenter: parent.verticalCenter
                                background: Rectangle {
                                    color: parent.hovered ? Qt.darker("#F87171", 1.2) : "#F87171"
                                    radius: 4
                                }
                                contentItem: Text {
                                    text: "Hapus"
                                    font.pixelSize: 12
                                    color: "#fff"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }                                hoverEnabled: true
                                onClicked: {
                                    var item = pemasukanModel.get(index);
                                    if (item) {
                                        // Check if this income is linked to a purchase
                                        if (item.purchase_id && item.purchase_id !== "") {
                                            syncWarningDialog.warningType = "delete";
                                            syncWarningDialog.itemType = "pemasukan";
                                            syncWarningDialog.targetItem = item;
                                            syncWarningDialog.open();
                                        } else {
                                            deletePemasukanDialog.itemToDelete = item;
                                            deletePemasukanDialog.open();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Column Pengeluaran
            Rectangle {
                id: pengeluaranColumn
                width: (parent.width - root.spacing) / 2
                height: parent.height
                color: "#FFFFFF"
                radius: 16
                border.color: "#E5E7EB"
                border.width: 1

                Rectangle {
                    id: pengeluaranHeader
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                    }
                    height: 80
                    color: "transparent"

                    Text {
                        anchors {
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                            leftMargin: 20
                        }
                        text: "Pengeluaran"
                        font.pixelSize: 24
                        font.bold: true
                        color: "#1A1A1A"
                    }                    Button {
                        id: addPengeluaranButton
                        anchors {
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                            rightMargin: 20
                        }
                        width: 160
                        height: 40
                        background: Rectangle {
                            id: pengeluaranButtonBg
                            color: addPengeluaranButton.hovered ? Qt.darker("#EF4444", 1.1) : "#EF4444"
                            radius: 8
                        }
                        contentItem: Text {
                            text: "Tambah Catatan"
                            color: "#FFFFFF"
                            font.pixelSize: 14
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        hoverEnabled: true
                        onClicked: tambahCatatanPengeluaranDialog.visible = true
                    }
                }                ListView {
                    id: pengeluaranList
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: pengeluaranHeader.bottom
                        bottom: parent.bottom
                        margins: 16
                        topMargin: 20
                    }
                    spacing: 16
                    clip: true
                    model: pengeluaranModel
                    ScrollBar.vertical: ScrollBar {}

                    // Empty state message for pengeluaran
                    Rectangle {
                        visible: pengeluaranModel.count === 0
                        anchors.centerIn: parent
                        width: parent.width
                        height: 100
                        color: "transparent"
                        
                        Text {
                            anchors.centerIn: parent
                            text: "Belum ada catatan pengeluaran"
                            font.pixelSize: 16
                            color: "#6B7280"
                            font.italic: true
                        }
                    }

                    delegate: Rectangle {
                        width: ListView.view.width
                        height: 100
                        radius: 8
                        color: "#F9FAFB"
                        border.color: "#E5E7EB"
                        border.width: 1

                        Row {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 8

                            Column {
                                width: parent.width - 170
                                height: parent.height
                                spacing: 4

                                Text {
                                    text: nominal
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#EF4444"
                                }

                                Text {
                                    text: keterangan
                                    font.pixelSize: 14
                                    color: "#374151"
                                }

                                Text {
                                    text: tanggal + " - " + jam
                                    font.pixelSize: 12
                                    color: "#6B7280"
                                }
                            }

                            Button {
                                width: 70
                                height: 28
                                anchors.verticalCenter: parent.verticalCenter
                                background: Rectangle {
                                    color: parent.hovered ? Qt.darker("#e9e7e7", 1.2) : "#e9e7e7"
                                    radius: 4
                                }
                                contentItem: Text {
                                    text: "Edit"
                                    font.pixelSize: 12
                                    color: "#1F2937"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                hoverEnabled: true
                                onClicked: {
                                    editIndex = index;
                                    editDialogType = "pengeluaran";
                                    var item = pengeluaranModel.get(index);
                                    if (item) {
                                        editNominalField.text = item.nominal.replace("Rp ", "").replace(/\./g, "");
                                        editKeteranganField.text = item.keterangan;
                                        editDialog.open();
                                    }
                                }
                            }
                            Button {
                                width: 70
                                height: 28
                                anchors.verticalCenter: parent.verticalCenter
                                background: Rectangle {
                                    color: parent.hovered ? Qt.darker("#F87171", 1.2) : "#F87171"
                                    radius: 4
                                }
                                contentItem: Text {
                                    text: "Hapus"
                                    font.pixelSize: 12
                                    color: "#fff"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                hoverEnabled: true
                                onClicked: {
                                    var item = pengeluaranModel.get(index);
                                    deletePengeluaranDialog.itemToDelete = item;
                                    deletePengeluaranDialog.open();
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ===== Popup Tambah Catatan =====
    Dialog {
        id: tambahCatatanDialog
        modal: true
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        width: 420
        height: 330
        visible: false
        standardButtons: Dialog.NoButton
        title: ""
        background: Rectangle {
            color: "white"
            radius: 15
        }
        Rectangle {
            id: popupBgPemasukan
            anchors.fill: parent
            color: "#FFFFFF"
            radius: 15
            border.width: 0
            Column {
                anchors.fill: parent
                anchors.margins: 0
                spacing: 0
                // Header putih dengan sudut atas membulat, tanpa lingkaran
                Rectangle {
                    width: parent.width
                    height: 70
                    color: "white"
                    antialiasing: true
                    radius: Qt.vector4d(24, 24, 0, 0)
                    // Judul di tengah header
                    Text {
                        text: "Tambah Catatan Pemasukan"
                        font.pixelSize: 20
                        font.bold: true
                        color: "#1A1A1A"
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                // Form
                Column {
                    spacing: 12
                    width: parent.width - 64
                    anchors.horizontalCenter: parent.horizontalCenter
                    Item { height: 20 }
                    Text {
                        text: "Masukkan Nominal"
                        font.pixelSize: 14
                        color: "#374151"
                    }
                    TextField {
                        id: inputNominal
                        width: parent.width
                        height: 36
                        placeholderText: "Nominal (cth: 1000000)"
                        inputMethodHints: Qt.ImhDigitsOnly
                        validator: IntValidator { bottom: 0 }
                        font.pixelSize: 14
                        leftPadding: 8
                        background: Rectangle {
                            color: "#F3F4F6"
                            radius: 6
                        }
                        color: "#374151"
                        placeholderTextColor: "#9CA3AF"
                        onTextChanged: {
                            text = text.replace(/[^\d]/g, "");
                        }
                    }
                    Text {
                        text: "Masukkan Keterangan"
                        font.pixelSize: 14
                        color: "#374151"
                    }
                    TextField {
                        id: inputKeterangan
                        width: parent.width
                        height: 36
                        placeholderText: "Keterangan"
                        font.pixelSize: 14
                        leftPadding: 8
                        background: Rectangle {
                            color: "#F3F4F6"
                            radius: 6
                        }
                        color: "#374151"
                        placeholderTextColor: "#9CA3AF"
                    }
                    Item { height: 24 }
                    Row {
                        spacing: 16
                        anchors.horizontalCenter: parent.horizontalCenter
                        topPadding: 15
                        Button {
                            width: 100
                            height: 36
                            background: Rectangle {
                            radius: 8
                            color: parent.hovered ? Qt.darker("#F3F4F6", 1.2) : "#F3F4F6"
                            }
                            Text {
                                anchors.centerIn: parent
                                text: "Batal"
                                font.pixelSize: 14
                                color: "#1F2937"
                            }
                            MouseArea {
                                id: mouseAreaBatal1
                                anchors.fill: parent
                                onClicked: {
                                    tambahCatatanDialog.visible = false;
                                    inputNominal.text = "";
                                    inputKeterangan.text = "";
                                }
                                cursorShape: Qt.PointingHandCursor
                                hoverEnabled: true
                            }
                        }
                        Button {
                            width: 100
                            height: 36
                            background: Rectangle {
                            radius: 8
                            color: parent.hovered ? Qt.darker("#1366D9", 1.2) : "#1366D9"
                            }
                            Text {
                                anchors.centerIn: parent
                                text: "Simpan"
                                font.pixelSize: 14
                                color: "#FFFFFF"
                            }
                            MouseArea {
                                id: mouseAreaSimpan1
                                anchors.fill: parent
                                enabled: inputNominal.text.length > 0 && inputKeterangan.text.length > 0
                                hoverEnabled: true
                                onClicked: {
                                    var now = new Date();
                                    var jam = now.getHours().toString().padStart(2, '0') + ":" + now.getMinutes().toString().padStart(2, '0');
                                    var tgl = now.getDate().toString().padStart(2, '0') + " " +
                                        ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"][now.getMonth()] +
                                        " " + now.getFullYear();                                    var nominalStr = "Rp " + database.formatRupiah(inputNominal.text);
                                    if (database.insertPemasukan(nominalStr, inputKeterangan.text, tgl, jam)) {
                                        updatePemasukanData();
                                        tambahCatatanDialog.visible = false;
                                        inputNominal.text = "";
                                        inputKeterangan.text = "";
                                    }
                                }
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }
                }
            }
        }
    }

    // ===== Popup Tambah Catatan Pengeluaran =====
    Dialog {
        id: tambahCatatanPengeluaranDialog
        modal: true
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        width: 420
        height: 330
        visible: false
        standardButtons: Dialog.NoButton
        title: ""
        background: Rectangle {
            color: "white"
            radius: 15
        }
        Rectangle {
            id: popupBgPengeluaran
            anchors.fill: parent
            color: "#FFFFFF"
            radius: 15
            border.width: 0
            Column {
                anchors.fill: parent
                anchors.margins: 0
                spacing: 0
                // Header putih dengan sudut atas membulat, tanpa lingkaran
                Rectangle {
                    width: parent.width
                    height: 70
                    color: "white"
                    antialiasing: true
                    radius: Qt.vector4d(24, 24, 0, 0)
                    // Judul di tengah header
                    Text {
                        text: "Tambah Catatan Pengeluaran"
                        font.pixelSize: 20
                        font.bold: true
                        color: "#1A1A1A"
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                // Form
                Column {
                    spacing: 12
                    width: parent.width - 64
                    anchors.horizontalCenter: parent.horizontalCenter
                    Item { height: 20 }
                    Text {
                        text: "Masukkan Nominal"
                        font.pixelSize: 14
                        color: "#374151"
                    }
                    TextField {
                        id: inputNominalPengeluaran
                        width: parent.width
                        height: 36
                        placeholderText: "Nominal (cth: 1000000)"
                        inputMethodHints: Qt.ImhDigitsOnly
                        validator: IntValidator { bottom: 0 }
                        font.pixelSize: 14
                        leftPadding: 8
                        background: Rectangle {
                            color: "#F3F4F6"
                            radius: 6
                        }
                        color: "#374151"
                        placeholderTextColor: "#9CA3AF"
                        onTextChanged: {
                            text = text.replace(/[^\d]/g, "");
                        }
                    }
                    Text {
                        text: "Masukkan Keterangan"
                        font.pixelSize: 14
                        color: "#374151"
                    }
                    TextField {
                        id: inputKeteranganPengeluaran
                        width: parent.width
                        height: 36
                        placeholderText: "Keterangan"
                        font.pixelSize: 14
                        leftPadding: 8
                        background: Rectangle {
                            color: "#F3F4F6"
                            radius: 6
                        }
                        color: "#374151"
                        placeholderTextColor: "#9CA3AF"
                    }
                    Item { height: 24 }
                    Row {
                        spacing: 16
                        anchors.horizontalCenter: parent.horizontalCenter
                        topPadding: 15
                        Button {
                            width: 100
                            height: 36
                            background: Rectangle {
                            radius: 8
                            color: parent.hovered ? Qt.darker("#F3F4F6", 1.2) : "#F3F4F6"
                            }
                            Text {
                                anchors.centerIn: parent
                                text: "Batal"
                                font.pixelSize: 14
                                color: "#1F2937"
                            }
                            MouseArea {
                                id: mouseAreaBatal2
                                anchors.fill: parent
                                onClicked: {
                                    tambahCatatanPengeluaranDialog.visible = false;
                                    inputNominalPengeluaran.text = "";
                                    inputKeteranganPengeluaran.text = "";
                                }
                                cursorShape: Qt.PointingHandCursor
                                hoverEnabled: true
                            }
                        }
                        Button {
                            width: 100
                            height: 36
                            background: Rectangle {
                            radius: 8
                            color: parent.hovered ? Qt.darker("#1366D9", 1.2) : "#1366D9"
                            }
                            Text {
                                anchors.centerIn: parent
                                text: "Simpan"
                                font.pixelSize: 14
                                color: "#FFFFFF"
                            }
                            MouseArea {
                                id: mouseAreaSimpan2
                                anchors.fill: parent
                                enabled: inputNominalPengeluaran.text.length > 0 && inputKeteranganPengeluaran.text.length > 0
                                hoverEnabled: true
                                onClicked: {
                                    var now = new Date();
                                    var jam = now.getHours().toString().padStart(2, '0') + ":" + now.getMinutes().toString().padStart(2, '0');
                                    var tgl = now.getDate().toString().padStart(2, '0') + " " +
                                        ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"][now.getMonth()] +
                                        " " + now.getFullYear();
                                    var nominalStr = "Rp " + database.formatRupiah(inputNominalPengeluaran.text);
                                    if (database.insertPengeluaran(nominalStr, inputKeteranganPengeluaran.text, tgl, jam)) {
                                        updatePengeluaranData();
                                        tambahCatatanPengeluaranDialog.visible = false;
                                        inputNominalPengeluaran.text = "";
                                        inputKeteranganPengeluaran.text = "";
                                    }
                                }
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }
                }
            }
        }
    }

    // Tambahkan property dan dialog edit di root Rectangle
    property int editIndex: -1
    property string editNominal: ""
    property string editKeterangan: ""
    property string editDialogType: ""
    Dialog {
        id: editDialog
        modal: true
        width: 420
        height: 330
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        visible: false
        standardButtons: Dialog.NoButton
        title: ""
        background: Rectangle {
            color: "white"
            radius: 15
        }
        onClosed: {
            editNominalField.text = "";
            editKeteranganField.text = "";
        }
        Rectangle {
            anchors.fill: parent
            color: "#FFFFFF"
            radius: 15
            border.width: 0
            Column {
                anchors.fill: parent
                anchors.margins: 0
                spacing: 0
                // Header putih dengan sudut atas membulat
                Rectangle {
                    width: parent.width
                    height: 70
                    color: "white"
                    antialiasing: true
                    radius: Qt.vector4d(24, 24, 0, 0)
                    // Judul di tengah header
                    Text {
                        text: "Edit Catatan"
                        font.pixelSize: 20
                        font.bold: true
                        color: "#1A1A1A"
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                // Form
                Column {
                    spacing: 12
                    width: parent.width - 64
                    anchors.horizontalCenter: parent.horizontalCenter
                    Item { height: 20 }
                    Text {
                        text: "Masukkan Nominal"
                        font.pixelSize: 14
                        color: "#374151"
                    }
                    TextField {
                        id: editNominalField
                        width: parent.width
                        height: 36
                        placeholderText: "Nominal (cth: 1000000)"
                        inputMethodHints: Qt.ImhDigitsOnly
                        validator: IntValidator { bottom: 0 }
                        font.pixelSize: 14
                        leftPadding: 8
                        background: Rectangle {
                            color: "#F3F4F6"
                            radius: 6
                        }
                        color: "#374151"
                        placeholderTextColor: "#9CA3AF"
                        onTextChanged: text = text.replace(/[^\d]/g, "");
                    }
                    Text {
                        text: "Masukkan Keterangan"
                        font.pixelSize: 14
                        color: "#374151"
                    }
                    TextField {
                        id: editKeteranganField
                        width: parent.width
                        height: 36
                        placeholderText: "Keterangan"
                        font.pixelSize: 14
                        leftPadding: 8
                        background: Rectangle {
                            color: "#F3F4F6"
                            radius: 6
                        }
                        color: "#374151"
                        placeholderTextColor: "#9CA3AF"
                    }
                    Item { height: 24 }
                    Row {
                        spacing: 16
                        anchors.horizontalCenter: parent.horizontalCenter
                        topPadding: 15
                        Button {
                            width: 100
                            height: 36
                            background: Rectangle {
                            radius: 8
                            color: parent.hovered ? Qt.darker("#F3F4F6", 1.2) : "#F3F4F6"
                            }
                            Text {
                                anchors.centerIn: parent
                                text: "Batal"
                                font.pixelSize: 14
                                color: "#1F2937"
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: editDialog.close()
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                        Button {
                            width: 100
                            height: 36
                            background: Rectangle {
                            radius: 8
                            color: parent.hovered ? Qt.darker("#1366D9", 1.2) : "#1366D9"
                            }
                            Text {
                                anchors.centerIn: parent
                                text: "Simpan"
                                font.pixelSize: 14
                                color: "#FFFFFF"
                            }
                            MouseArea {
                                anchors.fill: parent
                                enabled: editNominalField.text.length > 0 && editKeteranganField.text.length > 0
                                onClicked: {
                                    if (editDialogType === "pemasukan") {
                                        var item = pemasukanModel.get(editIndex);
                                        database.updatePemasukan(item.id, "Rp " + database.formatRupiah(editNominalField.text), editKeteranganField.text);
                                        updatePemasukanData();
                                    } else if (editDialogType === "pengeluaran") {
                                        var item2 = pengeluaranModel.get(editIndex);
                                        database.updatePengeluaran(item2.id, "Rp " + database.formatRupiah(editNominalField.text), editKeteranganField.text);
                                        updatePengeluaranData();
                                    }
                                    editDialog.close();
                                }
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }
                }
            }
        }
    }    function updatePemasukanData() {
        pemasukanModel.clear();
        var pemasukanList = database.loadPemasukan();
        for (var i = 0; i < pemasukanList.length; ++i) {
            pemasukanModel.append(pemasukanList[i]);
        }
    }
    
    function updatePengeluaranData() {
        pengeluaranModel.clear();
        var pengeluaranList = database.loadPengeluaran();
        for (var j = 0; j < pengeluaranList.length; ++j) {
            pengeluaranModel.append(pengeluaranList[j]);
        }    }

    // Delete Confirmation Dialog for Pemasukan
    Dialog {
        id: deletePemasukanDialog
        modal: true
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        width: 400
        height: 200
        title: "Konfirmasi Hapus"

        property var itemToDelete: null

        background: Rectangle {
            color: "white"
            radius: 12
            border.width: 1
            border.color: "#E5E7EB"
        }

        contentItem: Column {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 20
            Text {
                text: deletePemasukanDialog.itemToDelete ? 
                      "Apakah Anda yakin ingin menghapus pemasukan \"" + deletePemasukanDialog.itemToDelete.keterangan + "\" dengan nominal " + deletePemasukanDialog.itemToDelete.nominal + "?" :
                      "Apakah Anda yakin ingin menghapus pemasukan ini?"
                font.pixelSize: 14
                color: "#374151"
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                topPadding: 40
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12

                Rectangle {
                    width: 100
                    height: 36
                    color: "#F3F4F6"
                    radius: 6

                    Text {
                        anchors.centerIn: parent
                        text: "Batal"
                        font.pixelSize: 14
                        color: "#374151"
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: parent.color = "#E5E7EB"
                        onExited: parent.color = "#F3F4F6"
                        onClicked: deletePemasukanDialog.close()
                    }
                }

                Rectangle {
                    width: 100
                    height: 36
                    color: "#EF4444"
                    radius: 6

                    Text {
                        anchors.centerIn: parent
                        text: "Hapus"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#FFFFFF"
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: parent.color = "#DC2626"
                        onExited: parent.color = "#EF4444"
                        onClicked: {
                            if (deletePemasukanDialog.itemToDelete) {
                                var success = database.deletePemasukanById(deletePemasukanDialog.itemToDelete.id);
                                if (success) {
                                    updatePemasukanData();
                                    console.log("Pemasukan deleted successfully");
                                } else {
                                    console.log("Failed to delete pemasukan");
                                }
                            }
                            deletePemasukanDialog.close();
                        }
                    }
                }
            }
        }
    }

    // Delete Confirmation Dialog for Pengeluaran
    Dialog {
        id: deletePengeluaranDialog
        modal: true
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        width: 400
        height: 200
        title: "Konfirmasi Hapus"

        property var itemToDelete: null

        background: Rectangle {
            color: "white"
            radius: 12
            border.width: 1
            border.color: "#E5E7EB"
        }

        contentItem: Column {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 20
            Text {
                text: deletePengeluaranDialog.itemToDelete ? 
                      "Apakah Anda yakin ingin menghapus pengeluaran \"" + deletePengeluaranDialog.itemToDelete.keterangan + "\" dengan nominal " + deletePengeluaranDialog.itemToDelete.nominal + "?" :
                      "Apakah Anda yakin ingin menghapus pengeluaran ini?"
                font.pixelSize: 14
                color: "#374151"
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                topPadding: 40
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12

                Rectangle {
                    width: 100
                    height: 36
                    color: "#F3F4F6"
                    radius: 6

                    Text {
                        anchors.centerIn: parent
                        text: "Batal"
                        font.pixelSize: 14
                        color: "#374151"
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: parent.color = "#E5E7EB"
                        onExited: parent.color = "#F3F4F6"
                        onClicked: deletePengeluaranDialog.close()
                    }
                }

                Rectangle {
                    width: 100
                    height: 36
                    color: "#EF4444"
                    radius: 6

                    Text {
                        anchors.centerIn: parent
                        text: "Hapus"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#FFFFFF"
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: parent.color = "#DC2626"
                        onExited: parent.color = "#EF4444"
                        onClicked: {
                            if (deletePengeluaranDialog.itemToDelete) {
                                var success = database.deletePengeluaranById(deletePengeluaranDialog.itemToDelete.id);
                                if (success) {
                                    updatePengeluaranData();
                                    console.log("Pengeluaran deleted successfully");
                                } else {
                                    console.log("Failed to delete pengeluaran");
                                }
                            }
                            deletePengeluaranDialog.close();
                        }
                    }
                }
            }
        }
    }

    // Synchronization Warning Dialog
    Dialog {
        id: syncWarningDialog
        modal: true
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        width: 500
        height: 300
        title: "Peringatan Sinkronisasi"

        property string warningType: "" // "edit" or "delete"
        property string itemType: "" // "pemasukan" or "purchase"
        property var targetItem: null

        background: Rectangle {
            color: "white"
            radius: 12
            border.width: 1
            border.color: "#E5E7EB"
        }

        contentItem: Column {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 20

            // Warning Icon
            Rectangle {
                width: 48
                height: 48
                color: "white"
                radius: 24
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    anchors.centerIn: parent
                    text: "⚠"
                    font.pixelSize: 24
                    color: "#F59E0B"
                    topPadding: 15
                }
            }

            // Warning Message
            Text {
                id: warningMessage
                font.pixelSize: 14
                color: "#374151"
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width

                text: {
                    if (syncWarningDialog.warningType === "edit") {
                        if (syncWarningDialog.itemType === "pemasukan") {
                            return "Catatan pemasukan ini terhubung dengan riwayat pembelian.\n\n" +
                                   "Jika Anda mengedit catatan ini, data pembelian yang terkait " +
                                   "juga akan ikut berubah secara otomatis.\n\n" +
                                   "Apakah Anda ingin melanjutkan?"
                        } else {
                            return "Pembelian ini terhubung dengan catatan pemasukan.\n\n" +
                                   "Jika Anda mengedit pembelian ini, catatan pemasukan yang terkait " +
                                   "juga akan ikut berubah secara otomatis.\n\n" +
                                   "Apakah Anda ingin melanjutkan?"
                        }
                    } else if (syncWarningDialog.warningType === "delete") {
                        if (syncWarningDialog.itemType === "pemasukan") {
                            return "Catatan pemasukan ini terhubung dengan riwayat pembelian.\n\n" +
                                   "Jika Anda menghapus catatan ini, data pembelian yang terkait " +
                                   "juga akan ikut terhapus secara otomatis.\n\n" +
                                   "Apakah Anda yakin ingin melanjutkan?"
                        } else {
                            return "Pembelian ini terhubung dengan catatan pemasukan.\n\n" +
                                   "Jika Anda menghapus pembelian ini, catatan pemasukan yang terkait " +
                                   "juga akan ikut terhapus secara otomatis.\n\n" +
                                   "Apakah Anda yakin ingin melanjutkan?"
                        }
                    }
                    return "Terjadi kesalahan dalam sistem sinkronisasi."
                }
            }

            // Action Buttons
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12

                Rectangle {
                    width: 100
                    height: 36
                    color: "#F3F4F6"
                    radius: 6

                    Text {
                        anchors.centerIn: parent
                        text: "Batal"
                        font.pixelSize: 14
                        color: "#374151"
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: parent.color = "#E5E7EB"
                        onExited: parent.color = "#F3F4F6"
                        onClicked: syncWarningDialog.close()
                    }
                }

                Rectangle {
                    width: 120
                    height: 36
                    color: syncWarningDialog.warningType === "delete" ? "#EF4444" : "#3B82F6"
                    radius: 6

                    Text {
                        anchors.centerIn: parent
                        text: syncWarningDialog.warningType === "delete" ? "Ya, Hapus" : "Ya, Lanjutkan"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#FFFFFF"
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: {
                            if (syncWarningDialog.warningType === "delete") {
                                parent.color = "#DC2626"
                            } else {
                                parent.color = "#2563EB"
                            }
                        }
                        onExited: {
                            if (syncWarningDialog.warningType === "delete") {
                                parent.color = "#EF4444"
                            } else {
                                parent.color = "#3B82F6"
                            }
                        }                        onClicked: {
                            syncWarningDialog.close()
                            
                            var item = syncWarningDialog.targetItem // Declare once at function scope
                            
                            if (syncWarningDialog.warningType === "edit") {
                                // Open the edit dialog
                                if (syncWarningDialog.itemType === "pemasukan") {
                                    if (item) {
                                        editNominalField.text = item.nominal.replace("Rp ", "").replace(/\./g, "");
                                        editKeteranganField.text = item.keterangan;
                                        editDialog.open();
                                    }
                                }
                            } else if (syncWarningDialog.warningType === "delete") {
                                // Perform the delete operation
                                if (syncWarningDialog.itemType === "pemasukan") {
                                    if (item) {
                                        var success = database.deletePemasukanById(item.id);
                                        if (success) {
                                            updatePemasukanData();
                                            console.log("Linked pemasukan deleted successfully");
                                        } else {
                                            console.log("Failed to delete linked pemasukan");
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Function to perform auto sync and format update
    function performAutoSyncAndUpdate() {
        console.log("Performing auto sync and format update...");
        
        // First, update format for existing records with old format
        var formatUpdateSuccess = database.updateIncomeDescriptionFormat();
        if (formatUpdateSuccess) {
            console.log("Format update completed successfully");
        }
        
        // Then, sync any existing purchases that don't have income records
        var syncSuccess = database.syncExistingPurchasesToIncome();
        if (syncSuccess) {
            console.log("Auto sync completed successfully");
        }
        
        // Refresh data to show updated records
        updatePemasukanData();
        updatePengeluaranData();
    }

    Component.onCompleted: {
        // Load initial data
        var pemasukanList = database.loadPemasukan();
        for (var i = 0; i < pemasukanList.length; ++i) {
            pemasukanModel.append(pemasukanList[i]);
        }
        var pengeluaranList = database.loadPengeluaran();
        for (var j = 0; j < pengeluaranList.length; ++j) {
            pengeluaranModel.append(pengeluaranList[j]);
        }
          // Perform auto sync and format update
        performAutoSyncAndUpdate();
    }

    // Settings Popup
    SettingsPopup {
        id: settingsPopup
        onProfileUpdated: {
            // Refresh user profile display
            // The header will automatically update through binding
        }
    }
}
