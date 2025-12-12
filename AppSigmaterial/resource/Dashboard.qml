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
    readonly property real sidebarWidth: 280      // Search functionality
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
    
    // Financial data properties
    property double totalPemasukan: 0
    property double totalPengeluaran: 0
    property double netProfit: 0
    property double profitMargin: 0    // Product data properties
    property var topSellingProducts: []
    property var allProducts: []
    property bool showAllProductsDialog: false
    
    // Stock information properties
    property var lowStockProducts: []
    property var outOfStockProducts: []
    property var lowStockNames: []
    property var outOfStockNames: []
    
    // Material movement properties
    property int totalItemsAdded: 0
    property int totalItemsSold: 0
    property var recentMovements: []

    // Function to load financial data
    function loadFinancialData() {
        if (database) {
            totalPemasukan = database.getTotalPemasukan()
            totalPengeluaran = database.getTotalPengeluaran()
            netProfit = database.getNetProfit()
            profitMargin = database.getProfitMargin()
        }
    }    // Function to load top selling products
    function loadTopSellingProducts() {
        if (database) {
            topSellingProducts = database.getTopSellingProducts(5)
        }
    }

    // Function to load all products for dialog
    function loadAllProducts() {
        if (database) {
            allProducts = database.getTopSellingProducts(50) // Get more products for the dialog
        }
    }

    // Function to load stock data
    function loadStockData() {
        if (database) {
            lowStockProducts = database.getLowStockProducts(10)
            outOfStockProducts = database.getOutOfStockProducts()
            lowStockNames = database.getLowStockProductNames(10)
            outOfStockNames = database.getOutOfStockProductNames()
        }
    }

    // Function to load material movement data
    function loadMovementData() {
        if (database) {
            totalItemsAdded = database.getTotalItemsAddedThisWeek()
            totalItemsSold = database.getTotalItemsSoldThisWeek()
            recentMovements = database.getRecentStockMovements(10)
        }
    }    // Function to perform search in dashboard data
    function performSearch(text) {
        // Store search text for debounced search
        searchText = text
        searchTimer.restart()
    }
    
    // Function to perform actual search with timer debouncing
    function performSearchWithTimer(text) {
        var searchQuery = text.toLowerCase().trim()
        isSearching = searchQuery !== ""
        
        // Filter top selling products based on search
        if (database) {
            if (searchQuery !== "") {
                // Get more products for searching
                var allProducts = database.getTopSellingProducts(100)
                var filteredProducts = allProducts.filter(function(product) {
                    var nameMatch = product.name.toLowerCase().indexOf(searchQuery) !== -1
                    var categoryMatch = product.category && product.category.toLowerCase().indexOf(searchQuery) !== -1
                    var idMatch = product.id && product.id.toString().indexOf(searchQuery) !== -1
                    return nameMatch || categoryMatch || idMatch
                })
                
                topSellingProducts = filteredProducts
                searchResultCount = filteredProducts.length
            } else {
                // Reset to default view
                loadTopSellingProducts()
                searchResultCount = 0
            }
        }
    }
    
    // Function to clear search
    function clearSearch() {
        searchText = ""
        isSearching = false
        searchResultCount = 0
        loadTopSellingProducts()
    }

    // Function to format currency for display
    function formatCurrency(amount) {
        if (database) {
            return database.formatCurrency(amount)
        }
        return "Rp 0"
    }

    // Function to format rupiah for prices
    function formatRupiah(amount) {
        if (database) {
            return database.formatRupiah(amount.toString())
        }
        return amount.toString()
    }    // Function to refresh all dashboard data
    function refreshDashboardData() {
        loadFinancialData()
        loadTopSellingProducts()
        loadStockData()
        loadMovementData()
        if (showAllProductsDialog) {
            loadAllProducts()
        }
    }    // Component.onCompleted to load initial data
    Component.onCompleted: {
        loadFinancialData()
        loadTopSellingProducts()
        loadStockData()
        loadMovementData()
    }

    // Listen for when the item becomes visible to refresh data
    onVisibleChanged: {
        if (visible) {
            refreshDashboardData()
        }
    }

    // Timer to periodically refresh data
    Timer {
        id: refreshTimer
        interval: 30000  // Refresh every 30 seconds
        running: visible
        repeat: true
        onTriggered: {
            refreshDashboardData()
        }
    }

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
            spacing: 10            // Dashboard (highlighted)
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
                        source: "../assets/Home.png"
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        text: "Dashboard"
                        font.pixelSize: 16
                        font.bold: true
                        color: "#1A1A1A"
                    }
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

    // Top Header
    Rectangle {
        id: header
        anchors {
            left: sidebar.right
            right: parent.right
            top: parent.top
        }
        height: 100
        color: "#FFFFFF"        // Search Bar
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
                        text: "Cari produk, kategori..."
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
        }        // Debug Button dan User Profile
        Row {
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 32
            spacing: 16

            // Debug Button
            Rectangle {
                width: 40
                height: 40
                radius: 20
                color: debugMouseArea.containsMouse ? "#FEF3C7" : "#F3F4F6"
                border.width: 1
                border.color: debugMouseArea.containsMouse ? "#F59E0B" : "#E5E7EB"
                
                Text {
                    anchors.centerIn: parent
                    text: "🔧"
                    font.pixelSize: 16
                }
                
                MouseArea {
                    id: debugMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        debugDialog.open();
                    }
                }
                
                // Tooltip
                Rectangle {
                    visible: debugMouseArea.containsMouse
                    width: tooltipText.width + 16
                    height: 30
                    color: "#1F2937"
                    radius: 6
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.top
                    anchors.bottomMargin: 8
                    
                    Text {
                        id: tooltipText
                        anchors.centerIn: parent
                        text: "Debug Weekly Trend"
                        color: "#FFFFFF"
                        font.pixelSize: 12
                    }
                    
                    // Arrow
                    Rectangle {
                        width: 8
                        height: 8
                        color: "#1F2937"
                        rotation: 45
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.bottom
                        anchors.topMargin: -4
                    }
                }
            }

            // User Name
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

    // Summary Cards Container
    Rectangle {
        id: summaryCards
        x: sidebar.width + 32
        y: header.height + 22
        width: parent.width - sidebar.width - 64
        height: 188
        color: "#FFFFFF"
        radius: 20

        Row {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 24

            // Card 1: Total Penjualan
            Rectangle {
                width: (parent.width - 72) / 4
                height: parent.height
                color: "transparent"

                Column {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Total Pemasukan"
                        font.pixelSize: 16
                        color: "#6B7280"
                    }                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: formatCurrency(totalPemasukan)
                        font.pixelSize: 32
                        font.bold: true
                        color: "#1A1A1A"
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 4
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: (database ? database.calculateRevenueChange() : "+0%") + " minggu ini"
                            font.pixelSize: 14
                            color: {
                                var changeText = database ? database.calculateRevenueChange() : "+0%"
                                if (changeText === "Baru") return "#3B82F6" // Blue for new data
                                return changeText.startsWith("+") ? "#10B981" : "#EF4444"
                            }
                        }
                    }
                }
            }

            // Card 2: Total Pembelian
            Rectangle {
                width: (parent.width - 72) / 4
                height: parent.height
                color: "transparent"

                Column {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Total Pengeluaran"
                        font.pixelSize: 16
                        color: "#6B7280"
                    }                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: formatCurrency(totalPengeluaran)
                        font.pixelSize: 32
                        font.bold: true
                        color: "#1A1A1A"
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 4
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: (database ? database.calculateExpenseChange() : "+0%") + " minggu ini"
                            font.pixelSize: 14
                            color: {
                                var changeText = database ? database.calculateExpenseChange() : "+0%"
                                if (changeText === "Baru") return "#3B82F6" // Blue for new data
                                return changeText.startsWith("+") ? "#EF4444" : "#10B981"
                            }
                        }
                    }
                }
            }

            // Card 3: Pendapatan Bersih
            Rectangle {
                width: (parent.width - 72) / 4
                height: parent.height
                color: "transparent"

                Column {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Pendapatan Bersih"
                        font.pixelSize: 16
                        color: "#6B7280"
                    }                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: formatCurrency(netProfit)
                        font.pixelSize: 32
                        font.bold: true
                        color: "#1A1A1A"
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 4
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: (database ? database.calculateNetProfitChange() : "+0%") + " minggu ini"
                            font.pixelSize: 14
                            color: {
                                var changeText = database ? database.calculateNetProfitChange() : "+0%"
                                if (changeText === "Baru") return "#3B82F6" // Blue for new data
                                return changeText.startsWith("+") ? "#10B981" : "#EF4444"
                            }
                        }
                    }
                }
            }

            // Card 4: Margin Keuntungan
            Rectangle {
                width: (parent.width - 72) / 4
                height: parent.height
                color: "transparent"

                Column {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Margin Keuntungan"
                        font.pixelSize: 16
                        color: "#6B7280"
                    }                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: profitMargin.toFixed(1) + "%"
                        font.pixelSize: 32
                        font.bold: true
                        color: "#1A1A1A"
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 4
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: (database ? database.calculateProfitMarginChange() : "+0%") + " minggu ini"
                            font.pixelSize: 14
                            color: {
                                var changeText = database ? database.calculateProfitMarginChange() : "+0%"
                                if (changeText === "Baru") return "#3B82F6" // Blue for new data
                                return changeText.startsWith("+") ? "#10B981" : "#EF4444"
                            }
                        }
                    }
                }
            }
        }
    }
    // Produk Paling Laris Section
    Rectangle {
        id: topProducts
        x: sidebar.width + 32
        y: summaryCards.y + summaryCards.height + 20
        width: (parent.width - sidebar.width - 96) / 2  // Half of the summaryCards width with spacing consideration
        height: 300
        color: "#FFFFFF"
        radius: 20

        // Header section
        Rectangle {
            id: topProductsHeader
            width: parent.width
            height: 60
            color: "transparent"

            Text {
                text: "Produk Paling Laris"
                font.pixelSize: 18
                font.bold: true
                color: "#1A1A1A"
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.verticalCenter: parent.verticalCenter
            }            Rectangle {
                id: btnLihatSemua
                width: 120
                height: 40
                radius: 5
                color: mouseAreaLihatSemua.containsMouse ? "#E6F3FF" : "transparent"
                anchors.right: parent.right
                anchors.rightMargin: 24
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: "Lihat Semua"
                    color: "#0F50AA"
                    font.pixelSize: 14
                }

                MouseArea {
                    id: mouseAreaLihatSemua
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        loadAllProducts()
                        showAllProductsDialog = true
                    }
                }
            }
        }        // Column Headers
        Rectangle {
            id: columnHeaders
            anchors.top: topProductsHeader.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            height: 40
            color: "#FFFFFF"

            Row {
                anchors.fill: parent
                spacing: 16
                
                // Product Name Header
                Rectangle {
                    width: parent.width * 0.32
                    height: parent.height
                    color: "transparent"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Nama Produk"
                        font.pixelSize: 12
                        font.bold: true
                        color: "#1A1A1A"
                    }
                }

                // Stock Header
                Rectangle {
                    width: parent.width * 0.15
                    height: parent.height
                    color: "transparent"

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Sisa"
                        font.pixelSize: 12
                        font.bold: true
                        color: "#1A1A1A"
                    }
                }

                // Sales Header
                Rectangle {
                    width: parent.width * 0.25
                    height: parent.height
                    color: "transparent"

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Total Penjualan"
                        font.pixelSize: 12
                        font.bold: true
                        color: "#1A1A1A"
                    }
                }

                // Price Header
                Rectangle {
                    width: parent.width * 0.3
                    height: parent.height
                    color: "transparent"

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Harga"
                        font.pixelSize: 12
                        font.bold: true
                        color: "#1A1A1A"
                    }
                }
            }
        }        // Product List
        ListView {
            anchors.top: columnHeaders.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 24
            spacing: 6
            clip: true
            model: topSellingProducts
            delegate: Rectangle {
                width: parent.width
                height: 48
                color: "transparent"

                Row {
                    anchors.fill: parent
                    spacing: 10
                    
                    // Product Name
                    Rectangle {
                        width: parent.width * 0.35
                        height: parent.height
                        color: "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.name || "Tidak ada data"
                            font.pixelSize: 14
                            color: "#4A4A4A"
                        }
                    }

                    // Stock Info
                    Rectangle {
                        width: parent.width * 0.2
                        height: parent.height
                        color: "transparent"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.stock !== undefined ? modelData.stock.toString() : "0"
                            font.pixelSize: 14
                            color: "#4A4A4A"
                        }
                    }

                    // Sales Info (Total Sold)
                    Rectangle {
                        width: parent.width * 0.2
                        height: parent.height
                        color: "transparent"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.totalSold !== undefined ? modelData.totalSold.toString() : "0"
                            font.pixelSize: 14
                            color: "#4A4A4A"
                        }
                    }

                    // Price Info
                    Rectangle {
                        width: parent.width * 0.25
                        height: parent.height
                        color: "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.price !== undefined ? ("Rp " + formatRupiah(modelData.price)) : "Rp 0"
                            font.pixelSize: 14
                            color: "#4A4A4A"
                        }
                    }
                }

                // Separator line
                Rectangle {
                    width: parent.width
                    height: 1
                    color: "#E5E7EB"
                    anchors.bottom: parent.bottom
                }
            }

            // Show message when no data available
            Rectangle {
                visible: topSellingProducts.length === 0
                anchors.centerIn: parent
                width: parent.width
                height: 100
                color: "transparent"
                
                Text {
                    anchors.centerIn: parent
                    text: "Belum ada data penjualan"
                    font.pixelSize: 16
                    color: "#6B7280"
                    font.italic: true
                }
            }
        }
    }

    // Info Stok Section
    Rectangle {
        id: stockInfo
        x: topProducts.x + topProducts.width + 32
        y: summaryCards.y + summaryCards.height + 20
        width: (parent.width - sidebar.width - 96) / 2
        height: 140
        color: "#FFFFFF"
        radius: 20

        // Header
        Text {
            id: stockInfoHeader
            text: "Info Stok"
            font.pixelSize: 18
            font.bold: true
            color: "#1A1A1A"
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: 24
            anchors.topMargin: 20
        }

        // Content
        Column {
            anchors.top: stockInfoHeader.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 24
            spacing: 16            // Stok Hampir Habis
            Row {
                spacing: 8
                Text {
                    text: "Stok Hampir Habis:"
                    font.pixelSize: 14
                    color: "#4A4A4A"
                }
                Text {
                    text: lowStockProducts.length + " Jenis Material"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#EF4444"
                }
            }
            
            // Material Kosong
            Row {
                spacing: 8
                
                Text {
                    text: "Material Kosong:"
                    font.pixelSize: 14
                    color: "#4A4A4A"
                }
                Text {
                    text: outOfStockNames.length > 0 ? outOfStockNames.join(", ") : "Tidak ada"
                    font.pixelSize: 14
                    color: outOfStockNames.length > 0 ? "#EF4444" : "#10B981"
                    wrapMode: Text.WordWrap
                    width: parent.parent.width - 200
                }
            }
        }
    }

    // Pergerakan Material Section
    Rectangle {
        id: materialMovement
        x: topProducts.x + topProducts.width + 32
        y: stockInfo.y + stockInfo.height + 20
        width: (parent.width - sidebar.width - 96) / 2
        height: 140
        color: "#FFFFFF"
        radius: 20

        // Header
        Text {
            id: movementHeader
            text: "Pergerakan Material Minggu Ini"
            font.pixelSize: 18
            font.bold: true
            color: "#1A1A1A"
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: 24
            anchors.topMargin: 15
        }
        // Content
        Row {
            anchors.top: movementHeader.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 24
            anchors.topMargin: 16
            spacing: 32            // Barang Masuk
            Column {
                spacing: 8
                Text {
                    text: "Barang Masuk"
                    font.pixelSize: 14
                    color: "#4A4A4A"
                }
                Text {
                    text: totalItemsAdded + " Item"
                    font.pixelSize: 24
                    font.bold: true
                    color: "#10B981"
                }
            }

            // Barang Keluar
            Column {
                spacing: 8
                Text {
                    text: "Barang Keluar"
                    font.pixelSize: 14
                    color: "#4A4A4A"
                }
                Text {
                    text: totalItemsSold + " Item"
                    font.pixelSize: 24
                    font.bold: true
                    color: "#EF4444"
                }
            }
        }
    }

    // All Products Dialog
    Rectangle {
        id: allProductsDialog
        visible: showAllProductsDialog
        anchors.fill: parent
        color: "black"
        opacity: 0.8
        z: 1000

        MouseArea {
            anchors.fill: parent
            onClicked: showAllProductsDialog = false
        }

        Rectangle {
            id: dialogContent
            width: Math.min(parent.width * 0.8, 800)
            height: Math.min(parent.height * 0.8, 600)
            anchors.centerIn: parent
            color: "#FFFFFF"
            radius: 15
            border.width: 1
            border.color: "#E5E7EB"

            MouseArea {
                anchors.fill: parent
                onClicked: {} // Prevent closing when clicking inside dialog
            }

            // Dialog Header
            Rectangle {
                id: dialogHeader
                width: parent.width
                height: 70
                color: "#F9FAFB"
                radius: 15
                border.width: 1
                border.color: "#E5E7EB"

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: parent.radius
                    color: parent.color
                }

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 24
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 16

                    Text {
                        text: "📊"
                        font.pixelSize: 24
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Semua Produk (Berdasarkan Penjualan)"
                        font.pixelSize: 20
                        font.bold: true
                        color: "#1A1A1A"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                // Close button
                Rectangle {
                    width: 40
                    height: 40
                    radius: 20
                    color: closeMouseArea.containsMouse ? "#FEE2E2" : "transparent"
                    anchors.right: parent.right
                    anchors.rightMargin: 24
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        font.pixelSize: 18
                        color: "#EF4444"
                    }

                    MouseArea {
                        id: closeMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: showAllProductsDialog = false
                    }
                }
            }

            // Column Headers for Dialog
            Rectangle {
                id: dialogColumnHeaders
                anchors.top: dialogHeader.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                anchors.topMargin: 20
                height: 40
                color: "#F9FAFB"
                radius: 8

                Row {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 16
                    
                    // Ranking Header
                    Rectangle {
                        width: parent.width * 0.1
                        height: parent.height
                        color: "transparent"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Rank"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#374151"
                        }
                    }

                    // Product Name Header
                    Rectangle {
                        width: parent.width * 0.3
                        height: parent.height
                        color: "transparent"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Nama Produk"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#374151"
                        }
                    }

                    // Stock Header
                    Rectangle {
                        width: parent.width * 0.15
                        height: parent.height
                        color: "transparent"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Stok"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#374151"
                        }
                    }

                    // Sales Header
                    Rectangle {
                        width: parent.width * 0.2
                        height: parent.height
                        color: "transparent"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Total Terjual"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#374151"
                        }
                    }

                    // Price Header
                    Rectangle {
                        width: parent.width * 0.25
                        height: parent.height
                        color: "transparent"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Harga"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#374151"
                        }
                    }
                }
            }

            // Products List in Dialog
            ListView {
                id: allProductsList
                anchors.top: dialogColumnHeaders.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 24
                anchors.topMargin: 12
                spacing: 2
                clip: true
                model: allProducts

                delegate: Rectangle {
                    width: parent.width
                    height: 56
                    color: index % 2 === 0 ? "#FFFFFF" : "#F9FAFB"
                    radius: 6

                    // Highlight for top 3
                    Rectangle {
                        visible: index < 3
                        width: 4
                        height: parent.height
                        color: index === 0 ? "#FFD700" : index === 1 ? "#C0C0C0" : "#CD7F32"
                        anchors.left: parent.left
                        radius: 2
                    }

                    Row {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 16
                        
                        // Ranking
                        Rectangle {
                            width: parent.width * 0.1
                            height: parent.height
                            color: "transparent"

                            Rectangle {
                                width: 30
                                height: 30
                                radius: 15
                                color: index < 3 ? (index === 0 ? "#FEF3C7" : index === 1 ? "#F3F4F6" : "#FED7AA") : "#EFF6FF"
                                anchors.verticalCenter: parent.verticalCenter

                                Text {
                                    anchors.centerIn: parent
                                    text: (index + 1).toString()
                                    font.pixelSize: 14
                                    font.bold: index < 3
                                    color: index < 3 ? (index === 0 ? "#92400E" : index === 1 ? "#374151" : "#C2410C") : "#1E40AF"
                                }
                            }
                        }

                        // Product Name
                        Rectangle {
                            width: parent.width * 0.3
                            height: parent.height
                            color: "transparent"

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.name || "Tidak ada data"
                                font.pixelSize: 14
                                color: "#1F2937"
                                font.weight: index < 3 ? Font.Medium : Font.Normal
                            }
                        }

                        // Stock
                        Rectangle {
                            width: parent.width * 0.15
                            height: parent.height
                            color: "transparent"

                            Rectangle {
                                width: Math.min(parent.width - 8, stockText.width + 16)
                                height: 28
                                radius: 14
                                color: {
                                    var stock = modelData.stock || 0
                                    return stock === 0 ? "#FEE2E2" : stock < 10 ? "#FEF3C7" : "#DCFCE7"
                                }
                                anchors.verticalCenter: parent.verticalCenter

                                Text {
                                    id: stockText
                                    anchors.centerIn: parent
                                    text: modelData.stock !== undefined ? modelData.stock.toString() : "0"
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: {
                                        var stock = modelData.stock || 0
                                        return stock === 0 ? "#DC2626" : stock < 10 ? "#D97706" : "#16A34A"
                                    }
                                }
                            }
                        }

                        // Total Sold
                        Rectangle {
                            width: parent.width * 0.2
                            height: parent.height
                            color: "transparent"

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: (modelData.totalSold !== undefined ? modelData.totalSold.toString() : "0") + " unit"
                                font.pixelSize: 14
                                color: "#374151"
                                font.bold: modelData.totalSold > 0
                            }
                        }

                        // Price
                        Rectangle {
                            width: parent.width * 0.25
                            height: parent.height
                            color: "transparent"

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.price !== undefined ? ("Rp " + formatRupiah(modelData.price)) : "Rp 0"
                                font.pixelSize: 14
                                color: "#059669"
                                font.bold: true
                            }
                        }
                    }

                    // Separator line
                    Rectangle {
                        width: parent.width - 24
                        height: 1
                        color: "#E5E7EB"
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: index < allProducts.length - 1
                    }
                }

                // Show message when no data available
                Rectangle {
                    visible: allProducts.length === 0
                    anchors.centerIn: parent
                    width: parent.width
                    height: 200
                    color: "transparent"
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: 12
                        
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "📊"
                            font.pixelSize: 48
                            color: "#9CA3AF"
                        }
                        
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "Belum ada data penjualan"
                            font.pixelSize: 18
                            color: "#6B7280"
                            font.weight: Font.Medium
                        }
                        
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "Mulai tambahkan produk dan lakukan penjualan untuk melihat statistik"
                            font.pixelSize: 14
                            color: "#9CA3AF"
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            // Footer info
            Rectangle {
                width: parent.width
                height: 50
                color: "#F9FAFB"
                radius: 15
                anchors.bottom: parent.bottom
                border.width: 1
                border.color: "#E5E7EB"

                Rectangle {
                    anchors.top: parent.top
                    width: parent.width
                    height: parent.radius
                    color: parent.color
                }

                Text {
                    anchors.centerIn: parent
                    text: "Total " + allProducts.length + " produk • Diurutkan berdasarkan total penjualan"
                    font.pixelSize: 12
                    color: "#6B7280"
                    font.italic: true
                }
            }
        }
    }    // Function to highlight search terms in text
    function highlightSearchTerm(text, searchTerm) {
        if (!searchTerm || searchTerm === "" || !text) {
            return text
        }
        
        var regex = new RegExp("(" + searchTerm.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + ")", "gi")
        return text.replace(regex, "<span style='background-color: #FEF3C7; color: #92400E; font-weight: bold;'>$1</span>")
    }    // Settings Popup
    SettingsPopup {
        id: settingsPopup
        onProfileUpdated: {
            // Refresh user profile display
            // The header will automatically update through binding
        }
    }

    // Debug Dialog
    Dialog {
        id: debugDialog
        width: 900
        height: 700
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        modal: true
        title: "Weekly Trend Debug Tool"

        Loader {
            id: debugLoader
            anchors.fill: parent
            source: "qrc:/debug_weekly_trend.qml"
            active: debugDialog.visible
        }
    }
}
