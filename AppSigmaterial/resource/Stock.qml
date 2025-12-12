import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import QtQuick.Dialogs

Rectangle {
    id: root
    width: parent ? parent.width : 1280
    height: parent ? parent.height : 720
    color: "#f0f1f3"
    clip: true  // Ensure content doesn't overflow// Add ListModel for products
    ListModel {
        id: productsModel
    }

    // Add filtered model for filtering functionality
    ListModel {
        id: filteredProductsModel
    }    // Filter properties
    property string currentFilter: "all"
    property string searchText: ""
    property bool showFilterDropdown: false
    
    // Enhanced search properties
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

    // Add function to refresh products
    function refreshProducts() {
        productsModel.clear()
        var products = database.getAllProducts()
        for (var i = 0; i < products.length; i++) {
            productsModel.append(products[i])
        }
        applyFilters() // Apply current filters when refreshing
    }

    // Add function to apply filters
    function applyFilters() {
        filteredProductsModel.clear()

        for (var i = 0; i < productsModel.count; i++) {
            var product = productsModel.get(i)
            var includeProduct = true

            // Apply filter by status
            if (currentFilter === "in_stock" && product.stock <= 0) {
                includeProduct = false
            } else if (currentFilter === "low_stock" && (product.stock >= 10 || product.stock <= 0)) {
                includeProduct = false
            } else if (currentFilter === "out_of_stock" && product.stock > 0) {
                includeProduct = false
            } else if (currentFilter === "material" && product.category !== "Material") {
                includeProduct = false
            } else if (currentFilter === "perkakas" && product.category !== "Perkakas") {
                includeProduct = false
            } else if (currentFilter === "lainnya" && product.category !== "Lainnya") {
                includeProduct = false
            }

            // Apply search filter
            if (searchText !== "" && includeProduct) {
                var searchLower = searchText.toLowerCase()
                var nameMatches = product.name.toLowerCase().indexOf(searchLower) !== -1
                var categoryMatches = product.category.toLowerCase().indexOf(searchLower) !== -1
                var idMatches = product.id.toString().indexOf(searchLower) !== -1

                if (!nameMatches && !categoryMatches && !idMatches) {
                    includeProduct = false
                }
            }

            if (includeProduct) {
                filteredProductsModel.append(product)
            }
        }
    }

    // Function to set filter
    function setFilter(filterType) {
        currentFilter = filterType
        showFilterDropdown = false
        applyFilters()
    }    // Function to handle search with debouncing
    function performSearch(text) {
        searchText = text
        searchTimer.restart()
    }
    
    // Function to perform actual search with timer debouncing
    function performSearchWithTimer(text) {
        var searchQuery = text.toLowerCase().trim()
        isSearching = searchQuery !== ""
        searchText = searchQuery
        applyFilters()
        
        // Update search result count
        searchResultCount = filteredProductsModel.count
    }
    
    // Function to clear search
    function clearSearch() {
        searchText = ""
        isSearching = false
        searchResultCount = 0
        applyFilters()
    }// Add function to refresh summary statistics
    function refreshSummaryStats() {
        var stats = database.getStockStatistics()

        // Update summary card properties
        totalStockValue = stats.totalStock || 0
        lowStockValue = stats.lowStockCount || 0
        outOfStockValue = stats.outOfStockCount || 0
        mostPopularProductValue = stats.mostPopularProduct || "Tidak Ada Data"
        mostPopularProductSoldCount = stats.mostPopularProductSoldCount || 0 // Add sold count

        // Calculate additional informative data
        var products = database.getAllProducts()
        totalProductCount = products.length

        // Count products with low stock (stock < 10) and out of stock
        lowStockProductCount = 0
        outOfStockProductCount = 0
        for (var i = 0; i < products.length; i++) {
            if (products[i].stock <= 0) {
                outOfStockProductCount++
            } else if (products[i].stock < 10) {
                lowStockProductCount++
            }
        }

        console.log("Updated stats:", JSON.stringify(stats))    }// Properties for summary cards
    property int totalStockValue: 0
    property int lowStockValue: 0
    property int outOfStockValue: 0
    property string mostPopularProductValue: "Tidak Ada Data"
    property int mostPopularProductSoldCount: 0 // Add property for sold count

    // Additional properties for informative descriptions
    property int totalProductCount: 0
    property int lowStockProductCount: 0
    property int outOfStockProductCount: 0    // Call refresh functions when component is completed
    Component.onCompleted: {
        refreshProducts()
        refreshSummaryStats()
    }

    // Click outside filter dropdown to close it
    MouseArea {
        anchors.fill: parent
        enabled: showFilterDropdown
        onClicked: {
            showFilterDropdown = false
        }
        z: -1
    }

    readonly property real spacing: 24
    readonly property real sidebarWidth: 280

    // Sidebar
    Rectangle {
        id: sidebar
        width: sidebarWidth
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
        }
        color: "#FFC800"

        // Logo container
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

        // Menu items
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
            }            // Stok (highlighted)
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
                        source: "../assets/stockIcon.png"
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        text: "Stok"
                        font.pixelSize: 16
                        font.bold: true
                        color: "#1A1A1A"
                    }
                }
            }

            // Kelola Toko
            Rectangle {
                width: parent.width
                height: 50
                color: mouseAreaKelola.containsMouse ? "#FFE17F" : "transparent"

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
                        color: "#1A1A1A"
                    }
                }

                MouseArea {
                    id: mouseAreaKelola
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: mainWindow.navigateToPage("managestore")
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
                }                MouseArea {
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

    // Top Header
    Rectangle {
        id: header
        anchors {
            left: sidebar.right
            right: parent.right
            top: parent.top
        }
        height: 100
        color: "#FFFFFF"        // Enhanced Search Bar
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
                        text: "Cari produk, kategori, atau ID..."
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
        }        // User Profile
        Row {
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

    // Summary Cards
    Rectangle {
        id: summaryCards
        x: sidebar.width + 32
        y: header.height + 22
        width: parent.width - sidebar.width - 64
        height: 160
        color: "#FFFFFF"
        radius: 20

        Row {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 24            // Card 1: Total Stock
            Rectangle {
                width: (parent.width - 72) / 4 // Changed to 4 columns
                height: parent.height
                color: "transparent"
                Column {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8

                    Text {
                        text: "Total Stok"
                        font.pixelSize: 16
                        color: "#6B7280"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Text {
                        text: totalStockValue
                        font.pixelSize: 32
                        font.bold: true
                        color: "#1A1A1A"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 8

                        Text {
                            text: totalProductCount + " produk"
                            font.pixelSize: 18
                            font.bold: true
                            color: "#3B82F6"
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "tersedia"
                            font.pixelSize: 14
                            color: "#6B7280"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }            // Card 2: Low Stock
            Rectangle {
                width: (parent.width - 72) / 4
                height: parent.height
                color: "transparent"
                Column {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8
                    Text {
                        text: "Stok Menipis"
                        font.pixelSize: 16
                        color: "#6B7280"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Text {
                        text: lowStockValue
                        font.pixelSize: 32
                        font.bold: true
                        color: "#1A1A1A"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 8

                        Text {
                            text: lowStockProductCount + " produk"
                            font.pixelSize: 18
                            font.bold: true
                            color: "#F59E0B"
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "perlu restok"
                            font.pixelSize: 14
                            color: "#6B7280"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }            // Card 3: Out of Stock
            Rectangle {
                width: (parent.width - 72) / 4
                height: parent.height
                color: "transparent"

                Column {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8
                    Text {
                        text: "Stok Habis"
                        font.pixelSize: 16
                        color: "#6B7280"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }                    Text {
                        text: outOfStockValue
                        font.pixelSize: 32
                        font.bold: true
                        color: "#1A1A1A"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 8

                        Text {
                            text: outOfStockProductCount + " produk"
                            font.pixelSize: 18
                            font.bold: true
                            color: "#EF4444"
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "segera isi"
                            font.pixelSize: 14
                            color: "#6B7280"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }// Card 4: Most Popular Products
            Rectangle {
                width: (parent.width - 72) / 4
                height: parent.height
                color: "transparent"

                Column {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8

                    Text {
                        text: "Produk Terlaris"
                        font.pixelSize: 16
                        color: "#6B7280"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }                    Text {
                        width: parent.width
                        text: mostPopularProductValue
                        font.pixelSize: 32
                        font.bold: true
                        color: "#1A1A1A"
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                    }Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 8

                        Text {
                            text: mostPopularProductSoldCount + " unit"
                            font.pixelSize: 18
                            font.bold: true
                            color: "#3B82F6"
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "terjual"
                            font.pixelSize: 14
                            color: "#6B7280"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }
    }

    // Data Table
    Rectangle {
        id: dataTable
        x: sidebar.width + 32
        y: summaryCards.y + summaryCards.height + 30
        width: parent.width - sidebar.width - 64
        height: parent.height - y - 32
        color: "#FFFFFF"
        radius: 20

        // Table Header
        Rectangle {
            id: tableHeader
            width: parent.width
            height: 70
            color: "transparent"            // Title and buttons
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 32
                anchors.verticalCenter: parent.verticalCenter
                spacing: 16

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Text {
                        text: "Produk"
                        font.pixelSize: 18
                        font.bold: true
                        color: "#1A1A1A"
                    }

                    // Filter indicator
                    Row {
                        spacing: 8
                        visible: currentFilter !== "all" || searchText !== ""

                        Text {
                            text: "Filter aktif:"
                            font.pixelSize: 12
                            color: "#6B7280"
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        // Current filter tag
                        Rectangle {
                            width: filterText.width + 16
                            height: 20
                            radius: 10
                            color: "#E3F2FD"
                            visible: currentFilter !== "all"

                            Text {
                                id: filterText
                                anchors.centerIn: parent
                                text: {
                                    switch(currentFilter) {
                                        case "in_stock": return "Stok Tersedia"
                                        case "low_stock": return "Stok Menipis"
                                        case "out_of_stock": return "Stok Habis"
                                        case "material": return "Material"
                                        case "perkakas": return "Perkakas"
                                        case "lainnya": return "Lainnya"
                                        default: return ""
                                    }
                                }
                                font.pixelSize: 10
                                color: "#1366D9"
                                font.bold: true
                            }
                        }

                        // Search indicator
                        Rectangle {
                            width: searchIndicatorText.width + 16
                            height: 20
                            radius: 10
                            color: "#FEF3C7"
                            visible: searchText !== ""

                            Text {
                                id: searchIndicatorText
                                anchors.centerIn: parent
                                text: "Pencarian: \"" + searchText + "\""
                                font.pixelSize: 10
                                color: "#F59E0B"
                                font.bold: true
                            }
                        }

                        // Clear filters button
                        Rectangle {
                            width: 20
                            height: 20
                            radius: 10
                            color: "#FEE2E2"

                            Text {
                                anchors.centerIn: parent
                                text: "✕"
                                font.pixelSize: 10
                                color: "#EF4444"
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    currentFilter = "all"
                                    searchText = ""
                                    searchField.text = ""
                                    applyFilters()
                                }
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }
                }
            }

            // Action buttons
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 32
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12

                // Add Button
                Rectangle {
                    id: btnAddItem
                    width: 120
                    height: 40
                    radius: 5
                    color: mouseAreaAdd.containsMouse ? Qt.darker("#1366D9", 1.2) : "#1366D9"
                    // Hover effect: warna lebih gelap saat hover
                    Text {
                        anchors.centerIn: parent
                        text: "Tambah Produk"
                        color: "#FFFFFF"
                        font.pixelSize: 14
                        font.bold: true
                    }
                    MouseArea {
                        id: mouseAreaAdd
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.showAddProductPopup = true
                        cursorShape: Qt.PointingHandCursor
                    }
                }                // Filter Button
                Rectangle {
                    id: btnFilter
                    width: 100
                    height: 40
                    radius: 5
                    color: showFilterDropdown ? "#E3F2FD" : "#fff5f2"
                    z: 10001  // Higher z-index than dropdown to ensure proper layering

                    Row {
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "Filter"
                            color: "#1A1A1A"
                            font.pixelSize: 14
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: showFilterDropdown ? "▲" : "▼"
                            color: "#1A1A1A"
                            font.pixelSize: 10
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            showFilterDropdown = !showFilterDropdown
                        }
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }
        }

        // Table Content
        Rectangle {
            anchors.top: tableHeader.bottom
            anchors.topMargin: 24
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 32
            color: "transparent"

            // Table Headers
            Rectangle {
                id: columnHeaders
                width: parent.width
                height: 40
                color: "#F3F4F6"

                Row {
                    anchors.fill: parent                    // ID Column
                    Rectangle {
                        width: parent.width * 0.05
                        height: parent.height
                        color: "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 16
                            text: "ID"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#374151"
                        }
                    }

                    // Name Column
                    Rectangle {
                        width: parent.width * 0.2
                        height: parent.height
                        color: "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 16
                            text: "Nama Barang"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#374151"
                        }
                    }

                    // Category Column
                    Rectangle {
                        width: parent.width * 0.15
                        height: parent.height
                        color: "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 16
                            text: "Kategori"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#374151"
                        }
                    }

                    // Stock Column
                    Rectangle {
                        width: parent.width * 0.1
                        height: parent.height
                        color: "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 11
                            text: "Stok"
                            font.pixelSize: 14
                            anchors.verticalCenterOffset: 0
                            font.bold: true
                            color: "#374151"
                        }
                    }

                    // Status Column (NEW)
                    Rectangle {
                        width: parent.width * 0.15
                        height: parent.height
                        color: "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 41
                            text: "Status"
                            font.pixelSize: 14
                            anchors.verticalCenterOffset: 0
                            font.bold: true
                            color: "#374151"
                        }
                    }                    // Price Column
                    Rectangle {
                        width: parent.width * 0.15
                        height: parent.height
                        color: "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 28
                            text: "Harga"
                            font.pixelSize: 14
                            anchors.verticalCenterOffset: 0
                            font.bold: true
                            color: "#374151"
                        }
                    }                    // Actions Column
                    Rectangle {
                        width: parent.width * 0.15
                        height: parent.height
                        color: "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 71
                            text: "Aksi"
                            font.pixelSize: 14
                            anchors.verticalCenterOffset: 0
                            font.bold: true
                            color: "#374151"
                        }
                    }
                }
            }            // Sample Table Data
            ListView {
                anchors.top: columnHeaders.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: 0
                anchors.rightMargin: 0
                anchors.topMargin: 0
                anchors.bottomMargin: 0
                clip: true
                model: filteredProductsModel

                // Empty state when no products match filter
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width
                    height: 200
                    color: "transparent"
                    visible: filteredProductsModel.count === 0

                    Column {
                        anchors.centerIn: parent
                        spacing: 16

                        Text {
                            text: "📦"
                            font.pixelSize: 48
                            anchors.horizontalCenter: parent.horizontalCenter
                            opacity: 0.5
                        }

                        Text {
                            text: {
                                if (searchText !== "") {
                                    return "Tidak ada produk yang cocok dengan pencarian \"" + searchText + "\""
                                } else if (currentFilter !== "all") {
                                    return "Tidak ada produk yang sesuai dengan filter yang dipilih"
                                } else {
                                    return "Belum ada produk"
                                }
                            }
                            font.pixelSize: 16
                            color: "#6B7280"
                            anchors.horizontalCenter: parent.horizontalCenter
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            width: 300
                        }

                        Text {
                            text: {
                                if (searchText !== "" || currentFilter !== "all") {
                                    return "Coba gunakan kata kunci lain atau hapus filter"
                                } else {
                                    return "Mulai tambahkan produk untuk melihat daftar produk di sini"
                                }
                            }
                            font.pixelSize: 14
                            color: "#9CA3AF"
                            anchors.horizontalCenter: parent.horizontalCenter
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            width: 250
                        }
                    }
                }

                delegate: Rectangle {
                    width: ListView.view.width
                    height: 60
                    color: index % 2 === 0 ? "#FFFFFF" : "#F9FAFB"

                    property int stockValue: model.stock
                    property string statusText: stockValue <= 0 ? "Stok Habis" : (stockValue < 10 ? "Stok Sedikit" : "Masih Ada")
                    property string statusColor: stockValue <= 0 ? "#EF4444" : (stockValue < 10 ? "#F59E0B" : "#10B981")

                    Row {
                        anchors.fill: parent                        // ID Column
                        Rectangle {
                            width: parent.width * 0.05
                            height: parent.height
                            color: "transparent"

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 16
                                text: model.id
                                font.pixelSize: 14
                                color: "#1F2937"
                            }
                        }

                        // Name Column
                        Rectangle {
                            width: parent.width * 0.2
                            height: parent.height
                            color: "transparent"

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 16
                                text: model.name
                                font.pixelSize: 14
                                color: "#1F2937"
                            }
                        }

                        // Category Column
                        Rectangle {
                            width: parent.width * 0.15
                            height: parent.height
                            color: "transparent"

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 16
                                text: model.category
                                font.pixelSize: 14
                                color: "#1F2937"
                            }
                        }

                        // Stock Column
                        Rectangle {
                            width: parent.width * 0.1
                            height: parent.height
                            color: "transparent"

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 16
                                text: model.stock
                                font.pixelSize: 14
                                color: "#1F2937"
                            }
                        }

                        // Status Column
                        Rectangle {
                            width: parent.width * 0.15
                            height: parent.height
                            color: "transparent"

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 16
                                width: 90
                                height: 24
                                radius: 12
                                color: statusColor + "20"

                                Text {
                                    anchors.centerIn: parent
                                    text: statusText
                                    font.pixelSize: 12
                                    color: statusColor
                                }
                            }
                        }                        // Price Column
                        Rectangle {
                            width: parent.width * 0.15
                            height: parent.height
                            color: "transparent"
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 16
                                text: "Rp " + (database ? database.formatRupiah(model.price) : model.price.toLocaleString(Qt.locale("id_ID")))
                                font.pixelSize: 14
                                color: "#1F2937"
                                elide: Text.ElideRight
                                width: parent.width - anchors.leftMargin * 2
                            }
                        }                        // Actions Column
                        Rectangle {
                            width: parent.width * 0.17
                            height: parent.height
                            color: "transparent"

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 16
                                spacing: 8

                                // Edit Button
                                Rectangle {
                                    width: 70
                                    height: 30
                                    radius: 4
                                    color: "#F3F4F6"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "Edit"
                                        font.pixelSize: 12
                                        color: "#1F2937"
                                    }                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            mainWindow.selectedProduct = {
                                                id: model.id,
                                                name: model.name,
                                                category: model.category,
                                                stock: model.stock,
                                                price: model.price,
                                                image_path: model.image_path || ""
                                            };
                                            mainWindow.navigateToPage("overview");
                                        }
                                    }
                                }

                                // Delete Button
                                Rectangle {
                                    width: 70
                                    height: 30
                                    radius: 4
                                    color: "#FEE2E2"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "Hapus"
                                        font.pixelSize: 12
                                        color: "#B91C1C"
                                    }                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            deleteConfirmDialog.productToDelete = model
                                            deleteConfirmDialog.open()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }    // Tambah Produk Popup
    property bool showAddProductPopup: false
    property string selectedImagePath: ""    // FileDialog untuk memilih foto
    FileDialog {
        id: fileDialog
        fileMode: FileDialog.OpenFile
        nameFilters: ["Image files (*.jpg *.jpeg *.png *.bmp *.gif)"]
        onAccepted: {
            selectedImagePath = fileDialog.selectedFile.toString()
            console.log("Selected image:", selectedImagePath)
        }
    }

    Popup {
        id: addProductPopup
        modal: true
        focus: true
        visible: root.showAddProductPopup
        onVisibleChanged: if (!visible) root.showAddProductPopup = false
        width: 420
        height: 540
        background: Rectangle {
            color: "white"
            radius: 15
        }

        x: (parent.width - width) / 2
        y: (parent.height - height) / 2

        // Rectangle utama sebagai background popup
        Rectangle {
            id: popupBg
            anchors.fill: parent
            color: "#FFFFFF"
            radius: 15
            border.width: 0
            // border.color: "transparent" // opsional, jika ingin pastikan tidak ada warna border

            Column {
                anchors.fill: parent
                anchors.margins: 0
                spacing: 0

                Rectangle {
                    width: parent.width
                    height: 120
                    color: "white"
                    antialiasing: true
                    // Hanya sudut atas membulat
                    radius: Qt.vector4d(24, 24, 0, 0)                    // Icon bulat putih dengan plus biru dan judul di bawahnya
                    Column {
                        width: parent.width
                        anchors.horizontalCenter: parent.horizontalCenter
                        topPadding: 24
                        spacing: 12
                        Item { height: 24 } // Spacer diperbesar agar tidak terlalu rapat ke atas
                        
                        // Row untuk persegi dan text "Unggah Foto Disini"
                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 16
                              // Persegi putih dengan border putus-putus dan sudut radius 20
                            Rectangle {
                                id: dashedRect
                                width: 64
                                height: 64
                                radius: 20
                                color: "#FFFFFF"
                                border.width: 0

                                // Border dashed pakai Canvas overlay
                                Canvas {
                                    anchors.fill: parent
                                    visible: selectedImagePath === ""
                                    onPaint: {
                                        var ctx = getContext("2d");
                                        ctx.clearRect(0, 0, width, height);
                                        ctx.save();
                                        ctx.setLineDash([5, 4]);
                                        ctx.strokeStyle = "#E5E7EB";
                                        ctx.lineWidth = 1.5;
                                        // Rounded rect path
                                        var r = 20;
                                        ctx.beginPath();
                                        ctx.moveTo(r, 0);
                                        ctx.lineTo(width - r, 0);
                                        ctx.quadraticCurveTo(width, 0, width, r);
                                        ctx.lineTo(width, height - r);
                                        ctx.quadraticCurveTo(width, height, width - r, height);
                                        ctx.lineTo(r, height);
                                        ctx.quadraticCurveTo(0, height, 0, height - r);
                                        ctx.lineTo(0, r);
                                        ctx.quadraticCurveTo(0, 0, r, 0);
                                        ctx.closePath();
                                        ctx.stroke();
                                        ctx.restore();
                                    }
                                }
                                
                                // Preview image when selected
                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 2
                                    source: selectedImagePath
                                    fillMode: Image.PreserveAspectCrop
                                    visible: selectedImagePath !== ""
                                    
                                    // Using Rectangle with radius for rounded corners
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 18
                                        color: "transparent"
                                        clip: true
                                        
                                        Image {
                                            anchors.fill: parent
                                            source: parent.parent.source
                                            fillMode: Image.PreserveAspectCrop
                                        }
                                    }
                                }
                                
                                // Icon plus biru di tengah persegi (only when no image)
                                Canvas {
                                    anchors.centerIn: parent
                                    width: 32
                                    height: 32
                                    visible: selectedImagePath === ""
                                    onPaint: {
                                        var ctx = getContext("2d");
                                        ctx.clearRect(0, 0, width, height);
                                        ctx.strokeStyle = "#1366D9";
                                        ctx.lineWidth = 4;
                                        ctx.beginPath();
                                        ctx.moveTo(width/2, 6);
                                        ctx.lineTo(width/2, height-6);
                                        ctx.moveTo(6, height/2);
                                        ctx.lineTo(width-6, height/2);
                                        ctx.stroke();
                                    }
                                }
                                
                                // MouseArea untuk membuka file dialog
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        fileDialog.open()
                                    }
                                }
                            }
                            
                            // Text "Unggah Foto Disini" di samping kanan kotak
                            Text {
                                text: "Unggah Foto Disini"
                                font.pixelSize: 14
                                color: "#6B7280"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                        
                        // Judul di bawah row
                        Text {
                            text: "Tambah Produk"
                            font.pixelSize: 20
                            font.bold: true
                            color: "#1A1A1A"
                            anchors.horizontalCenter: parent.horizontalCenter // Center the text
                        }
                    }
                }

                // Form
                Column {
                    spacing: 12
                    width: parent.width - 64
                    anchors.horizontalCenter: parent.horizontalCenter
                    topPadding: 10
                    // Spacer agar form turun ke bawah (mengganti anchors.topMargin: 140)
                    Item { height: 20 }
                    // Nama Produk
                    Text {
                        text: "Nama Produk"
                        font.pixelSize: 14
                        color: "#374151" // abu-abu gelap
                    }
                    TextField {
                        id: tfNamaProduk
                        width: parent.width
                        height: 36
                        placeholderText: "Masukkan nama produk"
                        font.pixelSize: 14
                        leftPadding: 8
                        background: Rectangle {
                            color: "#F3F4F6"
                            radius: 6
                        }
                        // Atur warna text input dan placeholder
                        color: "#374151"
                        placeholderTextColor: "#9CA3AF"
                    }
                    // Kategori
                    Text {
                        text: "Kategori"
                        font.pixelSize: 14
                        color: "#374151"
                    }
                    ComboBox {
                        id: cbKategori
                        width: parent.width
                        height: 36
                        model: ["Material", "Perkakas", "Lainnya"]
                        font.pixelSize: 14
                        background: Rectangle {
                            color: "#F3F4F6"
                            radius: 6
                        }
                        contentItem: Text {
                            text: cbKategori.displayText
                            color: "#9CA3AF"
                            font.pixelSize: 14
                            verticalAlignment: Text.AlignVCenter
                            leftPadding: 8 // Tambahkan padding kiri agar teks tidak terlalu rapat
                        }
                    }
                    // Stok
                    Text {
                        text: "Stok"
                        font.pixelSize: 14
                        color: "#374151"
                    }                    TextField {
                        id: tfStok
                        width: parent.width
                        height: 36
                        placeholderText: "Masukkan jumlah stok"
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
                    // Harga
                    Text {
                        text: "Harga"
                        font.pixelSize: 14
                        color: "#374151"
                    }
                    TextField {
                        id: tfHarga
                        width: parent.width
                        height: 36
                        placeholderText: "Masukkan harga (cth: 1000000)"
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
                    // Tombol Batal & Simpan di dalam form
                    Item { height: 24 }
                    Row {
                        spacing: 16
                        anchors.horizontalCenter: parent.horizontalCenter
                        topPadding: 10
                        Rectangle {
                            width: 100
                            height: 36
                            radius: 8
                            color: mouseAreaCancel.containsMouse ? Qt.darker("#F3F4F6", 1.15) : "#F3F4F6"
                            // Hover effect: warna lebih gelap saat hover
                            Text {
                                anchors.centerIn: parent
                                text: "Batal"
                                font.pixelSize: 14
                                color: "#1F2937"
                            }

                            MouseArea {
                                id: mouseAreaCancel
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    selectedImagePath = ""
                                    root.showAddProductPopup = false
                                }
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                        Rectangle {
                            width: 100
                            height: 36
                            radius: 8
                            color: mouseAreaSave.containsMouse ? Qt.darker("#1366D9", 1.2) : "#1366D9"
                            // Hover effect: warna lebih gelap saat hover
                            Text {
                                anchors.centerIn: parent
                                text: "Simpan"
                                font.pixelSize: 14
                                color: "#FFFFFF"
                            }
                            MouseArea {
                                id: mouseAreaSave
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    // Validate inputs
                                    if (tfNamaProduk.text.trim() === "") {
                                        // Show error (we'll add proper error handling later)
                                        console.log("Nama produk tidak boleh kosong")
                                        return
                                    }

                                    // Save to database with image path
                                    var success = database.addProduct(
                                        tfNamaProduk.text.trim(),
                                        cbKategori.currentText,
                                        parseInt(tfStok.text) || 0,
                                        parseFloat(tfHarga.text) || 0,
                                        selectedImagePath
                                    )
                                    if (success) {
                                        // Refresh products list and summary statistics
                                        refreshProducts()
                                        refreshSummaryStats()

                                        // Clear form
                                        tfNamaProduk.text = ""
                                        cbKategori.currentIndex = 0
                                        tfStok.text = ""
                                        tfHarga.text = ""
                                        selectedImagePath = ""

                                        // Close popup
                                        addProductPopup.close()
                                    } else {
                                        console.log("Gagal menyimpan produk")
                                    }
                                }
                            }
                        }
                    }                }
            }
        }
    }

    // Delete Confirmation Dialog
    Popup {
        id: deleteConfirmDialog
        modal: true
        focus: true
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        width: 400
        height: 250

        property var productToDelete: null
        background: Rectangle {
            color: "white"
            radius: 12
            border.width: 1
            border.color: "#E5E7EB"
        }

        Column {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 20

            Text {
                text: "Hapus Produk"
                font.pixelSize: 18
                font.bold: true
                color: "#1A1A1A"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: deleteConfirmDialog.productToDelete ?
                      "Apakah Anda yakin ingin menghapus produk \"" + deleteConfirmDialog.productToDelete.name + "\"?\n\nSemua data pembelian terkait produk ini juga akan dihapus." :
                      "Apakah Anda yakin ingin menghapus produk ini?"
                font.pixelSize: 14
                color: "#374151"
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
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
                        onClicked: deleteConfirmDialog.close()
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
                            if (deleteConfirmDialog.productToDelete) {
                                var success = database.deleteProduct(parseInt(deleteConfirmDialog.productToDelete.id))
                                if (success) {
                                    refreshProducts()
                                    refreshSummaryStats()
                                    console.log("Product deleted successfully")
                                } else {
                                    console.log("Failed to delete product")
                                }
                            }
                            deleteConfirmDialog.close()
                        }
                    }
                }
            }
        }
    }    // Filter Dropdown - positioned as overlay to appear above all content
    Rectangle {
        id: filterDropdown
        visible: showFilterDropdown
        // Posisi dropdown tepat di bawah tombol filter (dari kanan ke kiri)
        x: {
            // Calculate position relative to the right edge of the data table
            var dataTableRight = dataTable.x + dataTable.width;
            var filterButtonRight = dataTableRight - 32; // rightMargin of the action buttons row
            var dropdownX = filterButtonRight - width; // Align dropdown right edge with filter button right edge
            var minX = 32; // Minimum distance from left edge
            return Math.max(dropdownX, minX);
        }
        y: {
            var desiredY = btnFilter.y + btnFilter.height + 8 + summaryCards.y + summaryCards.height + 30 + 70;
            var maxY = root.height - height - 32;
            return Math.min(desiredY, maxY);
        }width: 200
        height: Math.min(filterColumn.height + 16, 400) // Max height 400px
        color: "#FFFFFF"
        radius: 8
        border.width: 1
        border.color: "#E5E7EB"
        z: 99999  // Maximum z-index to appear above everything

        // Shadow effect
        Rectangle {
            anchors.fill: parent
            anchors.margins: -2
            color: "transparent"
            radius: 8
            border.width: 1
            border.color: "#00000010"
            z: -1
        }        ScrollView {
            anchors.fill: parent
            anchors.margins: 8
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            ScrollBar.vertical.policy: ScrollBar.AsNeeded
            
            Column {
                id: filterColumn
                width: parent.width
                spacing: 4
                
                // Calculate explicit height to ensure proper sizing
                height: childrenRect.height

            // All Products
            Rectangle {
                width: parent.width
                height: 36
                color: currentFilter === "all" ? "#F3F4F6" : (filterAllMouseArea.containsMouse ? "#F9FAFB" : "transparent")
                radius: 4

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: "#6B7280"
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Semua Produk"
                        font.pixelSize: 14
                        color: currentFilter === "all" ? "#1366D9" : "#374151"
                        font.bold: currentFilter === "all"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: filterAllMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: setFilter("all")
                    cursorShape: Qt.PointingHandCursor
                }
            }

            // Stock Status Filters
            Rectangle {
                width: parent.width
                height: 36
                color: currentFilter === "in_stock" ? "#F3F4F6" : (filterInStockMouseArea.containsMouse ? "#F9FAFB" : "transparent")
                radius: 4

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: "#10B981"
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Stok Tersedia"
                        font.pixelSize: 14
                        color: currentFilter === "in_stock" ? "#1366D9" : "#374151"
                        font.bold: currentFilter === "in_stock"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: filterInStockMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: setFilter("in_stock")
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Rectangle {
                width: parent.width
                height: 36
                color: currentFilter === "low_stock" ? "#F3F4F6" : (filterLowStockMouseArea.containsMouse ? "#F9FAFB" : "transparent")
                radius: 4

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: "#F59E0B"
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Stok Menipis"
                        font.pixelSize: 14
                        color: currentFilter === "low_stock" ? "#1366D9" : "#374151"
                        font.bold: currentFilter === "low_stock"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: filterLowStockMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: setFilter("low_stock")
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Rectangle {
                width: parent.width
                height: 36
                color: currentFilter === "out_of_stock" ? "#F3F4F6" : (filterOutStockMouseArea.containsMouse ? "#F9FAFB" : "transparent")
                radius: 4

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: "#EF4444"
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Stok Habis"
                        font.pixelSize: 14
                        color: currentFilter === "out_of_stock" ? "#1366D9" : "#374151"
                        font.bold: currentFilter === "out_of_stock"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: filterOutStockMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: setFilter("out_of_stock")
                    cursorShape: Qt.PointingHandCursor
                }
            }

            // Separator
            Rectangle {
                width: parent.width
                height: 1
                color: "#E5E7EB"
                anchors.margins: 4
            }

            // Category Filters
            Rectangle {
                width: parent.width
                height: 36
                color: currentFilter === "material" ? "#F3F4F6" : (filterMaterialMouseArea.containsMouse ? "#F9FAFB" : "transparent")
                radius: 4

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: "#3B82F6"
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Material"
                        font.pixelSize: 14
                        color: currentFilter === "material" ? "#1366D9" : "#374151"
                        font.bold: currentFilter === "material"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: filterMaterialMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: setFilter("material")
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Rectangle {
                width: parent.width
                height: 36
                color: currentFilter === "perkakas" ? "#F3F4F6" : (filterPerkakasMouseArea.containsMouse ? "#F9FAFB" : "transparent")
                radius: 4

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: "#8B5CF6"
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Perkakas"
                        font.pixelSize: 14
                        color: currentFilter === "perkakas" ? "#1366D9" : "#374151"
                        font.bold: currentFilter === "perkakas"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: filterPerkakasMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: setFilter("perkakas")
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Rectangle {
                width: parent.width
                height: 36
                color: currentFilter === "lainnya" ? "#F3F4F6" : (filterLainnyaMouseArea.containsMouse ? "#F9FAFB" : "transparent")
                radius: 4

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: "#F59E0B"
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Lainnya"
                        font.pixelSize: 14
                        color: currentFilter === "lainnya" ? "#1366D9" : "#374151"
                        font.bold: currentFilter === "lainnya"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: filterLainnyaMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: setFilter("lainnya")
                    cursorShape: Qt.PointingHandCursor
                }
            }
        }        }  // Close ScrollView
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
