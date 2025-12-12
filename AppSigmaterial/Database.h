#ifndef DATABASE_H
#define DATABASE_H

#include <QObject>
#include <QtSql>
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>
#include <QVariant>
#include <QDate>

class Database : public QObject
{
    Q_OBJECT

public:
    explicit Database(QObject *parent = nullptr);
    ~Database();

    Q_INVOKABLE bool initDatabase();
    
    // User authentication methods
    Q_INVOKABLE bool createUser(const QString &username, const QString &password, const QString &fullName = "");
    Q_INVOKABLE bool authenticateUser(const QString &username, const QString &password);
    Q_INVOKABLE QVariantMap getUserByUsername(const QString &username);    Q_INVOKABLE QVariantMap getCurrentUser();
    Q_INVOKABLE bool updateUserProfile(const QString &fullName);
    Q_INVOKABLE bool updateUserProfileWithPhoto(const QString &fullName, const QString &profilePhotoPath);
    Q_INVOKABLE bool changePassword(const QString &currentPassword, const QString &newPassword);
    Q_INVOKABLE void logoutUser();
    Q_INVOKABLE bool isUserLoggedIn() const;
    Q_INVOKABLE QVariantMap getUserById(int userId);
    Q_INVOKABLE bool updateUserPassword(int userId, const QString &newPassword);
    Q_INVOKABLE QVariantList getAllUsers();
    Q_INVOKABLE bool deleteUser(int userId);
    Q_INVOKABLE bool setCurrentUser(int userId);
    Q_INVOKABLE int getCurrentUserId() const;
    Q_INVOKABLE QString getCurrentUsername() const;
    
    // Products
    Q_INVOKABLE bool addProduct(const QString &name, const QString &category, int stock, double price, const QString &imagePath = "");
    Q_INVOKABLE QVariantList getAllProducts();
    Q_INVOKABLE bool updateProductStock(int productId, int newStock);
    Q_INVOKABLE bool updateProduct(int productId, const QString &name, const QString &category, double price);
    Q_INVOKABLE bool updateProductWithImage(int productId, const QString &name, const QString &category, double price, const QString &imagePath);
    Q_INVOKABLE QVariantMap getProductById(int productId);
    Q_INVOKABLE bool deleteProduct(int productId);
      // Purchases
    Q_INVOKABLE bool addPurchase(int productId, const QString &customerName, int quantity, double totalPrice, const QString &notes);
    Q_INVOKABLE int addPurchaseWithReturn(int productId, const QString &customerName, int quantity, double totalPrice, const QString &notes);
    Q_INVOKABLE bool updatePurchase(int purchaseId, const QString &customerName, int quantity, double totalPrice, const QString &notes);
    Q_INVOKABLE bool deletePurchase(int purchaseId);
    Q_INVOKABLE QVariantList getPurchasesByProduct(int productId);    Q_INVOKABLE QVariantList getAllPurchases();
    
    // Financial transactions
    Q_INVOKABLE bool insertPemasukan(const QString &nominal, const QString &keterangan, const QString &tanggal, const QString &jam);
    Q_INVOKABLE bool insertPengeluaran(const QString &nominal, const QString &keterangan, const QString &tanggal, const QString &jam);
    Q_INVOKABLE int insertPemasukanWithReturn(const QString &nominal, const QString &keterangan, const QString &tanggal, const QString &jam, int purchaseId = -1);
    Q_INVOKABLE QVariantList loadPemasukan();
    Q_INVOKABLE QVariantList loadPengeluaran();
    Q_INVOKABLE bool updatePemasukan(const QString &id, const QString &nominal, const QString &keterangan);
    Q_INVOKABLE bool updatePengeluaran(const QString &id, const QString &nominal, const QString &keterangan);
    Q_INVOKABLE bool deletePemasukanById(const QString &id);
    Q_INVOKABLE bool deletePengeluaranById(const QString &id);    Q_INVOKABLE bool linkPurchaseToIncome(int purchaseId, int incomeId);
    Q_INVOKABLE bool unlinkPurchaseFromIncome(int purchaseId);
    Q_INVOKABLE bool syncExistingPurchasesToIncome();
    Q_INVOKABLE bool updateIncomeDescriptionFormat();
    
    // Summary statistics methods
    Q_INVOKABLE int getTotalStock();
    Q_INVOKABLE int getLowStockCount(int threshold = 10);
    Q_INVOKABLE int getOutOfStockCount();
    Q_INVOKABLE QString getMostPopularProduct();
    Q_INVOKABLE int getMostPopularProductSoldCount(); // New method
    Q_INVOKABLE QVariantMap getStockStatistics();
    
    // Financial calculation methods for dashboard
    Q_INVOKABLE double getTotalPemasukan();
    Q_INVOKABLE double getTotalPengeluaran(); 
    Q_INVOKABLE double getNetProfit();
    Q_INVOKABLE double getProfitMargin();
    Q_INVOKABLE QString formatCurrency(double amount);
    
    // Product analytics methods for dashboard
    Q_INVOKABLE QVariantList getTopSellingProducts(int limit = 5);
    Q_INVOKABLE int getTotalSoldQuantity(int productId);
    
    // Stock information methods for dashboard
    Q_INVOKABLE QVariantList getLowStockProducts(int threshold = 10);
    Q_INVOKABLE QVariantList getOutOfStockProducts();
    Q_INVOKABLE QVariantList getLowStockProductNames(int threshold = 10);
    Q_INVOKABLE QVariantList getOutOfStockProductNames();
    
    // Material movement methods for dashboard
    Q_INVOKABLE int getTotalItemsAddedThisWeek();
    Q_INVOKABLE int getTotalItemsSoldThisWeek();
    Q_INVOKABLE QVariantList getRecentStockMovements(int limit = 10);
      // Change calculation methods for dashboard statistics
    Q_INVOKABLE QString calculateStockChange();
    Q_INVOKABLE QString calculateLowStockChange();
    Q_INVOKABLE QString calculateOutOfStockChange();
    Q_INVOKABLE QString calculatePopularProductChange();
      // Test methods for weekly trend calculation
    Q_INVOKABLE bool addTestPemasukanWithDate(const QString &nominal, const QString &keterangan, const QString &tanggal, const QString &jam);
    Q_INVOKABLE bool addTestPengeluaranWithDate(const QString &nominal, const QString &keterangan, const QString &tanggal, const QString &jam);
    Q_INVOKABLE bool clearTestData();
    Q_INVOKABLE QVariantMap getWeeklyTrendDebugInfo();

    // Financial trend calculation methods for dashboard cards
    Q_INVOKABLE QString calculateRevenueChange();
    Q_INVOKABLE QString calculateExpenseChange();
    Q_INVOKABLE QString calculateNetProfitChange();
    Q_INVOKABLE QString calculateProfitMarginChange();
      // Recovery password methods
    Q_INVOKABLE bool setRecoveryKey(const QString &recoveryKey);
    Q_INVOKABLE bool verifyRecoveryKey(const QString &username, const QString &recoveryKey);
    Q_INVOKABLE bool resetPasswordWithRecovery(const QString &username, const QString &recoveryKey, const QString &newPassword);
    Q_INVOKABLE bool hasRecoveryKey(const QString &username);
    Q_INVOKABLE bool currentUserHasRecoveryKey();
    
    // Helper function for date conversion
    Q_INVOKABLE QString convertDateToISO(const QString &dateStr);
    // Helper function for date parsing
    Q_INVOKABLE QDate parseDate(const QString &dateStr);

private:
    QSqlDatabase db;
    int currentUserId;
    QString currentUsername;
    bool createTables();
    bool createStockMovementsTable();
    bool logStockMovement(int productId, int quantity, const QString &movementType, const QString &description);
    QString hashPassword(const QString &password);
    bool verifyPassword(const QString &password, const QString &hashedPassword);

public slots:
    QString formatRupiah(const QString &angka);
};

#endif // DATABASE_H
