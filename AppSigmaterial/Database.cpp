#include "Database.h"
#include <QCryptographicHash>
#include <QDateTime>
#include <QRegularExpression>
#include <QLocale>

Database::Database(QObject *parent) : QObject(parent), currentUserId(-1)
{
}

Database::~Database()
{
    if (db.isOpen())
        db.close();
}

bool Database::initDatabase()
{
    db = QSqlDatabase::addDatabase("QSQLITE");
    db.setDatabaseName("sigmaterial.db");

    if (!db.open()) {
        qDebug() << "Error: Failed to connect to database" << db.lastError().text();
        return false;
    }

    return createTables();
}

bool Database::createTables()
{
    QSqlQuery query;
      // Create users table first
    bool success = query.exec(
        "CREATE TABLE IF NOT EXISTS users ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "username TEXT UNIQUE NOT NULL,"
        "password_hash TEXT NOT NULL,"
        "full_name TEXT,"
        "created_at DATETIME DEFAULT CURRENT_TIMESTAMP"
        ")"
    );

    if (!success) {
        qDebug() << "Error creating users table:" << query.lastError().text();
        return false;
    }

    // Create products table with user_id
    success = query.exec(
        "CREATE TABLE IF NOT EXISTS products ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "user_id INTEGER NOT NULL,"
        "name TEXT NOT NULL,"
        "category TEXT NOT NULL,"
        "stock INTEGER NOT NULL,"
        "price REAL NOT NULL,"
        "image_path TEXT,"
        "created_at DATETIME DEFAULT CURRENT_TIMESTAMP,"
        "FOREIGN KEY (user_id) REFERENCES users (id)"
        ")"
    );    if (!success) {
        qDebug() << "Error creating products table:" << query.lastError().text();
        return false;
    }

    // Check and add user_id column to products table if it doesn't exist (migration)
    QSqlQuery checkProductsUserColumn;
    checkProductsUserColumn.exec("PRAGMA table_info(products)");
    bool hasProductsUserId = false;
    while (checkProductsUserColumn.next()) {
        if (checkProductsUserColumn.value("name").toString() == "user_id") {
            hasProductsUserId = true;
            break;
        }
    }

    if (!hasProductsUserId) {
        QSqlQuery addProductsUserColumn;
        bool addSuccess = addProductsUserColumn.exec("ALTER TABLE products ADD COLUMN user_id INTEGER DEFAULT 1");
        if (!addSuccess) {
            qDebug() << "Error adding user_id column to products:" << addProductsUserColumn.lastError().text();
        }
    }

    // Check if image_path column exists, if not add it (migration)
    QSqlQuery checkColumn;
    checkColumn.exec("PRAGMA table_info(products)");
    bool hasImagePath = false;
    while (checkColumn.next()) {
        if (checkColumn.value("name").toString() == "image_path") {
            hasImagePath = true;
            break;
        }
    }    if (!hasImagePath) {
        QSqlQuery addColumn;
        bool addSuccess = addColumn.exec("ALTER TABLE products ADD COLUMN image_path TEXT");        if (!addSuccess) {
            qDebug() << "Error adding image_path column:" << addColumn.lastError().text();
        }
    }

    // Check and add recovery_key column to users table if it doesn't exist (migration)
    QSqlQuery checkRecoveryKey;
    checkRecoveryKey.exec("PRAGMA table_info(users)");
    bool hasRecoveryKey = false;
    while (checkRecoveryKey.next()) {
        if (checkRecoveryKey.value("name").toString() == "recovery_key") {
            hasRecoveryKey = true;
            break;
        }
    }
    
    if (!hasRecoveryKey) {
        QSqlQuery addRecoveryKey;
        if (!addRecoveryKey.exec("ALTER TABLE users ADD COLUMN recovery_key TEXT")) {
            qDebug() << "Error adding recovery_key column:" << addRecoveryKey.lastError().text();
        } else {
            qDebug() << "Added recovery_key column to users table";
        }
    }

    // Check if profile_photo column exists in users table, if not add it (migration)
    QSqlQuery checkProfilePhotoColumn;
    checkProfilePhotoColumn.exec("PRAGMA table_info(users)");
    bool hasProfilePhoto = false;
    while (checkProfilePhotoColumn.next()) {
        if (checkProfilePhotoColumn.value("name").toString() == "profile_photo") {
            hasProfilePhoto = true;
            break;
        }
    }

    if (!hasProfilePhoto) {
        QSqlQuery addProfilePhotoColumn;
        bool addSuccess = addProfilePhotoColumn.exec("ALTER TABLE users ADD COLUMN profile_photo TEXT");        if (!addSuccess) {
            qDebug() << "Error adding profile_photo column to users:" << addProfilePhotoColumn.lastError().text();
        }
    }

    // Migrations will be done after all tables are created

    success = query.exec(
        "CREATE TABLE IF NOT EXISTS pemasukan ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "user_id INTEGER NOT NULL,"
        "nominal TEXT,"
        "keterangan TEXT,"
        "tanggal TEXT,"
        "jam TEXT,"
        "purchase_id INTEGER,"
        "FOREIGN KEY (user_id) REFERENCES users (id),"
        "FOREIGN KEY (purchase_id) REFERENCES purchases (id)"
        ")"
    );

    if (!success) {
        qDebug() << "Error creating pemasukan table:" << query.lastError().text();
        return false;
    }

    // Check and add user_id column to pemasukan table if it doesn't exist (migration)
    QSqlQuery checkPemasukanUserColumn;
    checkPemasukanUserColumn.exec("PRAGMA table_info(pemasukan)");
    bool hasPemasukanUserId = false;
    while (checkPemasukanUserColumn.next()) {
        if (checkPemasukanUserColumn.value("name").toString() == "user_id") {
            hasPemasukanUserId = true;
            break;
        }
    }

    if (!hasPemasukanUserId) {
        QSqlQuery addPemasukanUserColumn;
        bool addSuccess = addPemasukanUserColumn.exec("ALTER TABLE pemasukan ADD COLUMN user_id INTEGER DEFAULT 1");
        if (!addSuccess) {
            qDebug() << "Error adding user_id column to pemasukan:" << addPemasukanUserColumn.lastError().text();
        }
    }    success = query.exec(
        "CREATE TABLE IF NOT EXISTS pengeluaran ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "user_id INTEGER NOT NULL,"
        "nominal TEXT,"
        "keterangan TEXT,"
        "tanggal TEXT,"
        "jam TEXT,"
        "FOREIGN KEY (user_id) REFERENCES users (id)"
        ")"
    );

    if (!success) {
        qDebug() << "Error creating pengeluaran table:" << query.lastError().text();
        return false;
    }

    // Check and add user_id column to pengeluaran table if it doesn't exist (migration)
    QSqlQuery checkPengeluaranUserColumn;
    checkPengeluaranUserColumn.exec("PRAGMA table_info(pengeluaran)");
    bool hasPengeluaranUserId = false;
    while (checkPengeluaranUserColumn.next()) {
        if (checkPengeluaranUserColumn.value("name").toString() == "user_id") {
            hasPengeluaranUserId = true;
            break;
        }
    }

    if (!hasPengeluaranUserId) {
        QSqlQuery addPengeluaranUserColumn;
        bool addSuccess = addPengeluaranUserColumn.exec("ALTER TABLE pengeluaran ADD COLUMN user_id INTEGER DEFAULT 1");
        if (!addSuccess) {
            qDebug() << "Error adding user_id column to pengeluaran:" << addPengeluaranUserColumn.lastError().text();
        }
    }    // Create purchases table with user_id
    success = query.exec(
        "CREATE TABLE IF NOT EXISTS purchases ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "user_id INTEGER NOT NULL,"
        "product_id INTEGER NOT NULL,"
        "customer_name TEXT NOT NULL,"
        "quantity INTEGER NOT NULL,"
        "total_price REAL NOT NULL,"
        "notes TEXT,"
        "income_id INTEGER,"
        "created_at DATETIME DEFAULT CURRENT_TIMESTAMP,"
        "FOREIGN KEY (user_id) REFERENCES users (id),"
        "FOREIGN KEY (product_id) REFERENCES products (id),"
        "FOREIGN KEY (income_id) REFERENCES pemasukan (id)"
        ")"
    );

    if (!success) {
        qDebug() << "Error creating purchases table:" << query.lastError().text();
        return false;
    }

    // Check and add user_id column to purchases table if it doesn't exist (migration)
    QSqlQuery checkPurchasesUserColumn;
    checkPurchasesUserColumn.exec("PRAGMA table_info(purchases)");
    bool hasPurchasesUserId = false;
    while (checkPurchasesUserColumn.next()) {
        if (checkPurchasesUserColumn.value("name").toString() == "user_id") {
            hasPurchasesUserId = true;
            break;
        }
    }

    if (!hasPurchasesUserId) {
        QSqlQuery addPurchasesUserColumn;
        bool addSuccess = addPurchasesUserColumn.exec("ALTER TABLE purchases ADD COLUMN user_id INTEGER DEFAULT 1");
        if (!addSuccess) {
            qDebug() << "Error adding user_id column to purchases:" << addPurchasesUserColumn.lastError().text();
        }
    }    // Create default admin user if no users exist
    QSqlQuery checkUsers;
    checkUsers.exec("SELECT COUNT(*) FROM users");
    if (checkUsers.next() && checkUsers.value(0).toInt() == 0) {
        QSqlQuery createDefaultUser;
        createDefaultUser.prepare("INSERT INTO users (username, password_hash, full_name) VALUES (?, ?, ?)");
        createDefaultUser.addBindValue("admin");
        createDefaultUser.addBindValue(hashPassword("admin123"));
        createDefaultUser.addBindValue("Administrator");
        
        if (!createDefaultUser.exec()) {
            qDebug() << "Error creating default user:" << createDefaultUser.lastError().text();        } else {
            qDebug() << "Default admin user created (username: admin, password: admin123)";
        }
    }

    // Perform migrations after all tables are created
    // Add purchase_id column to pemasukan table if it doesn't exist
    QSqlQuery checkPemasukanColumn;
    checkPemasukanColumn.exec("PRAGMA table_info(pemasukan)");
    bool hasPurchaseId = false;
    while (checkPemasukanColumn.next()) {
        if (checkPemasukanColumn.value("name").toString() == "purchase_id") {
            hasPurchaseId = true;
            break;
        }
    }

    if (!hasPurchaseId) {
        QSqlQuery addPurchaseIdColumn;
        bool addSuccess = addPurchaseIdColumn.exec("ALTER TABLE pemasukan ADD COLUMN purchase_id INTEGER");
        if (!addSuccess) {
            qDebug() << "Error adding purchase_id column to pemasukan:" << addPurchaseIdColumn.lastError().text();
        }
    }

    // Add income_id column to purchases table if it doesn't exist
    QSqlQuery checkPurchasesColumn;
    checkPurchasesColumn.exec("PRAGMA table_info(purchases)");
    bool hasIncomeId = false;
    while (checkPurchasesColumn.next()) {
        if (checkPurchasesColumn.value("name").toString() == "income_id") {
            hasIncomeId = true;
            break;
        }
    }

    if (!hasIncomeId) {
        QSqlQuery addIncomeIdColumn;
        bool addSuccess = addIncomeIdColumn.exec("ALTER TABLE purchases ADD COLUMN income_id INTEGER");
        if (!addSuccess) {
            qDebug() << "Error adding income_id column to purchases:" << addIncomeIdColumn.lastError().text();
        }
    }

    return true;
}

bool Database::addProduct(const QString &name, const QString &category, int stock, double price, const QString &imagePath)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("INSERT INTO products (user_id, name, category, stock, price, image_path) VALUES (?, ?, ?, ?, ?, ?)");
    query.addBindValue(currentUserId);
    query.addBindValue(name);
    query.addBindValue(category);
    query.addBindValue(stock);
    query.addBindValue(price);
    query.addBindValue(imagePath);

    if (!query.exec()) {
        qDebug() << "Error adding product:" << query.lastError().text();
        return false;
    }

    // Log initial stock as a stock addition if stock > 0
    if (stock > 0) {
        int productId = query.lastInsertId().toInt();
        createStockMovementsTable(); // Ensure table exists
        logStockMovement(productId, stock, "ADD", QString("Initial stock for new product: %1").arg(name));
    }

    return true;
}

QVariantList Database::getAllProducts()
{
    QVariantList products;
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return products;
    }
    
    QSqlQuery query;
    query.prepare("SELECT * FROM products WHERE user_id = ? ORDER BY id DESC");
    query.addBindValue(currentUserId);

    if (!query.exec()) {
        qDebug() << "Error getting products:" << query.lastError().text();
        return products;
    }

    while (query.next()) {
        QVariantMap product;
        product.insert("id", query.value("id").toString());
        product.insert("name", query.value("name").toString());
        product.insert("category", query.value("category").toString());
        product.insert("stock", query.value("stock").toInt());
        product.insert("price", query.value("price").toDouble());
        product.insert("image_path", query.value("image_path").toString());
        products.append(product);
    }

    return products;
}

QString Database::formatRupiah(const QString &angka) {
    static const QRegularExpression re("[^0-9]");
    QString numberString = angka;
    numberString.remove(re);
    if (numberString.isEmpty()) return "";
    QLocale locale(QLocale::Indonesian, QLocale::Indonesia);
    qlonglong value = numberString.toLongLong();
    return locale.toString(value);
}

bool Database::insertPemasukan(const QString &nominal, const QString &keterangan, const QString &tanggal, const QString &jam) {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("INSERT INTO pemasukan (user_id, nominal, keterangan, tanggal, jam) VALUES (?, ?, ?, ?, ?)");
    query.addBindValue(currentUserId);
    query.addBindValue(nominal);
    query.addBindValue(keterangan);
    query.addBindValue(tanggal);
    query.addBindValue(jam);
    return query.exec();
}

int Database::insertPemasukanWithReturn(const QString &nominal, const QString &keterangan, const QString &tanggal, const QString &jam, int purchaseId) {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return -1;
    }
    
    QSqlQuery query;
    query.prepare("INSERT INTO pemasukan (user_id, nominal, keterangan, tanggal, jam, purchase_id) VALUES (?, ?, ?, ?, ?, ?)");
    query.addBindValue(currentUserId);
    query.addBindValue(nominal);
    query.addBindValue(keterangan);
    query.addBindValue(tanggal);
    query.addBindValue(jam);
    query.addBindValue(purchaseId == -1 ? QVariant() : purchaseId);
    
    if (query.exec()) {
        return query.lastInsertId().toInt();
    }
    return -1;
}

bool Database::insertPengeluaran(const QString &nominal, const QString &keterangan, const QString &tanggal, const QString &jam) {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("INSERT INTO pengeluaran (user_id, nominal, keterangan, tanggal, jam) VALUES (?, ?, ?, ?, ?)");
    query.addBindValue(currentUserId);
    query.addBindValue(nominal);
    query.addBindValue(keterangan);
    query.addBindValue(tanggal);
    query.addBindValue(jam);
    return query.exec();
}

QVariantList Database::loadPemasukan() {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return QVariantList();
    }
    
    QVariantList result;
    QSqlQuery query;
    query.prepare("SELECT * FROM pemasukan WHERE user_id = ? ORDER BY id DESC");
    query.addBindValue(currentUserId);
    
    if (query.exec()) {
        while (query.next()) {
            QVariantMap row;
            row.insert("id", query.value("id").toString());
            row.insert("nominal", formatRupiah(query.value("nominal").toString()));
            row.insert("keterangan", query.value("keterangan").toString());
            row.insert("tanggal", query.value("tanggal").toString());
            row.insert("jam", query.value("jam").toString());
            row.insert("purchase_id", query.value("purchase_id").toString());
            result.append(row);
        }
    }
    return result;
}

QVariantList Database::loadPengeluaran() {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return QVariantList();
    }
    
    QVariantList result;
    QSqlQuery query;
    query.prepare("SELECT * FROM pengeluaran WHERE user_id = ? ORDER BY id DESC");
    query.addBindValue(currentUserId);
    
    if (query.exec()) {
        while (query.next()) {
            QVariantMap row;
            row.insert("id", query.value("id").toString());
            row.insert("nominal", formatRupiah(query.value("nominal").toString()));
            row.insert("keterangan", query.value("keterangan").toString());
            row.insert("tanggal", query.value("tanggal").toString());
            row.insert("jam", query.value("jam").toString());
            result.append(row);
        }
    }
    return result;
}

bool Database::updatePemasukan(const QString &id, const QString &nominal, const QString &keterangan) {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlDatabase::database().transaction();
    
    // Get the linked purchase ID first (only for current user)
    QSqlQuery getPurchaseId;
    getPurchaseId.prepare("SELECT purchase_id FROM pemasukan WHERE id = ? AND user_id = ?");
    getPurchaseId.addBindValue(id);
    getPurchaseId.addBindValue(currentUserId);
    
    int purchaseId = -1;
    if (getPurchaseId.exec() && getPurchaseId.next()) {
        purchaseId = getPurchaseId.value("purchase_id").toInt();
    }
    
    // Update the pemasukan (only if owned by current user)
    QSqlQuery updateIncomeQuery;
    updateIncomeQuery.prepare("UPDATE pemasukan SET nominal = ?, keterangan = ? WHERE id = ? AND user_id = ?");
    updateIncomeQuery.addBindValue(nominal);
    updateIncomeQuery.addBindValue(keterangan);
    updateIncomeQuery.addBindValue(id);
    updateIncomeQuery.addBindValue(currentUserId);
    
    if (!updateIncomeQuery.exec()) {
        qDebug() << "Error updating pemasukan:" << updateIncomeQuery.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // If there's a linked purchase, update it as well
    if (purchaseId > 0) {
        // Parse the description to get customer name and quantity
        // Format is: ProductName-CustomerName-Quantity
        QStringList descParts = keterangan.split("-");
        if (descParts.size() >= 3) {
            QString customerName = descParts[1];
            int quantity = descParts[2].toInt();
            
            // Parse nominal to get total price (remove "Rp " and format)
            QString cleanNominal = nominal;
            cleanNominal.remove("Rp ");
            cleanNominal.replace(".", "");
            cleanNominal.replace(",", "");
            double totalPrice = cleanNominal.toDouble();
            
            // Get current notes from purchase
            QSqlQuery getCurrentNotes;
            getCurrentNotes.prepare("SELECT notes FROM purchases WHERE id = ?");
            getCurrentNotes.addBindValue(purchaseId);
            
            QString currentNotes = "";
            if (getCurrentNotes.exec() && getCurrentNotes.next()) {
                currentNotes = getCurrentNotes.value("notes").toString();
            }
              // Update the linked purchase (only if owned by current user)
            QSqlQuery updatePurchaseQuery;
            updatePurchaseQuery.prepare("UPDATE purchases SET customer_name = ?, quantity = ?, total_price = ? WHERE id = ? AND user_id = ?");
            updatePurchaseQuery.addBindValue(customerName);
            updatePurchaseQuery.addBindValue(quantity);
            updatePurchaseQuery.addBindValue(totalPrice);
            updatePurchaseQuery.addBindValue(purchaseId);
            updatePurchaseQuery.addBindValue(currentUserId);
            
            if (!updatePurchaseQuery.exec()) {
                qDebug() << "Error updating linked purchase:" << updatePurchaseQuery.lastError().text();
                QSqlDatabase::database().rollback();
                return false;
            }
        }
    }
    
    QSqlDatabase::database().commit();
    return true;
}
bool Database::updatePengeluaran(const QString &id, const QString &nominal, const QString &keterangan) {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("UPDATE pengeluaran SET nominal = ?, keterangan = ? WHERE id = ? AND user_id = ?");
    query.addBindValue(nominal);    query.addBindValue(keterangan);
    query.addBindValue(id);
    query.addBindValue(currentUserId);
    return query.exec();
}

bool Database::deletePemasukanById(const QString &id) {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlDatabase::database().transaction();
    
    // Get the linked purchase ID first (only for current user)
    QSqlQuery getPurchaseId;
    getPurchaseId.prepare("SELECT purchase_id FROM pemasukan WHERE id = ? AND user_id = ?");
    getPurchaseId.addBindValue(id);
    getPurchaseId.addBindValue(currentUserId);
    
    int purchaseId = -1;
    if (getPurchaseId.exec() && getPurchaseId.next()) {
        purchaseId = getPurchaseId.value("purchase_id").toInt();
    }
    
    // Delete the pemasukan (only if owned by current user)
    QSqlQuery deleteIncomeQuery;
    deleteIncomeQuery.prepare("DELETE FROM pemasukan WHERE id = ? AND user_id = ?");
    deleteIncomeQuery.addBindValue(id);
    deleteIncomeQuery.addBindValue(currentUserId);
    
    if (!deleteIncomeQuery.exec()) {
        qDebug() << "Error deleting pemasukan:" << deleteIncomeQuery.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // If there's a linked purchase, delete it as well (only if owned by current user)
    if (purchaseId > 0) {
        QSqlQuery deletePurchaseQuery;
        deletePurchaseQuery.prepare("DELETE FROM purchases WHERE id = ? AND user_id = ?");
        deletePurchaseQuery.addBindValue(purchaseId);
        deletePurchaseQuery.addBindValue(currentUserId);
          if (!deletePurchaseQuery.exec()) {
            qDebug() << "Error deleting linked purchase:" << deletePurchaseQuery.lastError().text();
            QSqlDatabase::database().rollback();
            return false;
        }
    }
    
    QSqlDatabase::database().commit();
    return true;
}

bool Database::deletePengeluaranById(const QString &id) {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("DELETE FROM pengeluaran WHERE id = ? AND user_id = ?");
    query.addBindValue(id);
    query.addBindValue(currentUserId);
    return query.exec();
}

bool Database::linkPurchaseToIncome(int purchaseId, int incomeId) {
    QSqlDatabase::database().transaction();
    
    // Update purchase to link to income
    QSqlQuery updatePurchase;
    updatePurchase.prepare("UPDATE purchases SET income_id = ? WHERE id = ?");
    updatePurchase.addBindValue(incomeId);
    updatePurchase.addBindValue(purchaseId);
    
    if (!updatePurchase.exec()) {
        qDebug() << "Error linking purchase to income:" << updatePurchase.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // Update income to link to purchase
    QSqlQuery updateIncome;
    updateIncome.prepare("UPDATE pemasukan SET purchase_id = ? WHERE id = ?");
    updateIncome.addBindValue(purchaseId);
    updateIncome.addBindValue(incomeId);
    
    if (!updateIncome.exec()) {
        qDebug() << "Error linking income to purchase:" << updateIncome.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    QSqlDatabase::database().commit();
    return true;
}

bool Database::unlinkPurchaseFromIncome(int purchaseId) {
    QSqlDatabase::database().transaction();
    
    // Get the linked income ID first
    QSqlQuery getIncomeId;
    getIncomeId.prepare("SELECT income_id FROM purchases WHERE id = ?");
    getIncomeId.addBindValue(purchaseId);
    
    int incomeId = -1;
    if (getIncomeId.exec() && getIncomeId.next()) {
        incomeId = getIncomeId.value("income_id").toInt();
    }
    
    // Update purchase to unlink from income
    QSqlQuery updatePurchase;
    updatePurchase.prepare("UPDATE purchases SET income_id = NULL WHERE id = ?");
    updatePurchase.addBindValue(purchaseId);
    
    if (!updatePurchase.exec()) {
        qDebug() << "Error unlinking purchase from income:" << updatePurchase.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // Update income to unlink from purchase if income exists
    if (incomeId > 0) {
        QSqlQuery updateIncome;
        updateIncome.prepare("UPDATE pemasukan SET purchase_id = NULL WHERE id = ?");
        updateIncome.addBindValue(incomeId);
        
        if (!updateIncome.exec()) {
            qDebug() << "Error unlinking income from purchase:" << updateIncome.lastError().text();
            QSqlDatabase::database().rollback();
            return false;
        }    }
    
    QSqlDatabase::database().commit();
    return true;
}

bool Database::syncExistingPurchasesToIncome() {
    QSqlDatabase::database().transaction();
    
    // Get all purchases that don't have income records yet, including product information
    QSqlQuery getPurchases;
    getPurchases.exec("SELECT p.id, p.customer_name, p.quantity, p.total_price, p.created_at, pr.name as product_name "
                     "FROM purchases p "
                     "JOIN products pr ON p.product_id = pr.id "
                     "LEFT JOIN pemasukan pm ON p.id = pm.purchase_id "
                     "WHERE pm.id IS NULL AND p.income_id IS NULL");
    
    int syncedCount = 0;
    
    while (getPurchases.next()) {
        int purchaseId = getPurchases.value("id").toInt();
        QString customerName = getPurchases.value("customer_name").toString();
        int quantity = getPurchases.value("quantity").toInt();
        double totalPrice = getPurchases.value("total_price").toDouble();
        QString createdAt = getPurchases.value("created_at").toString();
        QString productName = getPurchases.value("product_name").toString();
        
        // Parse date and time from created_at (assuming format: "yyyy-MM-dd hh:mm:ss")
        QDateTime dateTime = QDateTime::fromString(createdAt, "yyyy-MM-dd hh:mm:ss");
        QString tanggal = dateTime.toString("yyyy-MM-dd");
        QString jam = dateTime.toString("hh:mm:ss");
        
        // Create income record with the same amount and link it to purchase
        // Format: NamaBarang-NamaPembeli-KuantitasPembelian
        QString nominal = QString::number(totalPrice, 'f', 0);
        QString keterangan = QString("%1-%2-%3").arg(productName, customerName, QString::number(quantity));
        
        // Insert income record
        int incomeId = insertPemasukanWithReturn(nominal, keterangan, tanggal, jam, purchaseId);
        
        if (incomeId > 0) {
            // Update purchase record to link to income
            QSqlQuery updatePurchase;
            updatePurchase.prepare("UPDATE purchases SET income_id = ? WHERE id = ?");
            updatePurchase.addBindValue(incomeId);
            updatePurchase.addBindValue(purchaseId);
            
            if (updatePurchase.exec()) {
                syncedCount++;
                qDebug() << "Synced purchase" << purchaseId << "with income" << incomeId;
            } else {
                qDebug() << "Error updating purchase with income ID:" << updatePurchase.lastError().text();
            }
        } else {
            qDebug() << "Error creating income record for purchase" << purchaseId;
        }
    }
    
    if (syncedCount > 0) {
        QSqlDatabase::database().commit();        qDebug() << "Successfully synced" << syncedCount << "existing purchases to income records";
        return true;
    } else {
        QSqlDatabase::database().rollback();
        qDebug() << "No purchases to sync or sync failed";
        return false;
    }
}

bool Database::updateIncomeDescriptionFormat()
{
    QSqlDatabase::database().transaction();
    
    // Find all income records with old format that have purchase_id
    QSqlQuery getOldFormatIncome;
    getOldFormatIncome.exec("SELECT pm.id, pm.purchase_id, p.customer_name, p.quantity, pr.name as product_name "
                           "FROM pemasukan pm "
                           "JOIN purchases p ON pm.purchase_id = p.id "
                           "JOIN products pr ON p.product_id = pr.id "
                           "WHERE pm.keterangan LIKE 'Penjualan kepada%' OR pm.keterangan LIKE '%Auto Sync%'");
    
    int updatedCount = 0;
    
    while (getOldFormatIncome.next()) {
        int incomeId = getOldFormatIncome.value("id").toInt();
        QString customerName = getOldFormatIncome.value("customer_name").toString();
        int quantity = getOldFormatIncome.value("quantity").toInt();
        QString productName = getOldFormatIncome.value("product_name").toString();
        
        // Create new format: NamaBarang-NamaPembeli-KuantitasPembelian
        QString newKeterangan = QString("%1-%2-%3").arg(productName, customerName, QString::number(quantity));
        
        // Update the income record
        QSqlQuery updateIncome;
        updateIncome.prepare("UPDATE pemasukan SET keterangan = ? WHERE id = ?");
        updateIncome.addBindValue(newKeterangan);
        updateIncome.addBindValue(incomeId);
        
        if (updateIncome.exec()) {
            updatedCount++;
            qDebug() << "Updated income record" << incomeId << "with new format:" << newKeterangan;
        } else {
            qDebug() << "Error updating income record" << incomeId << ":" << updateIncome.lastError().text();
        }
    }
    
    if (updatedCount > 0) {
        QSqlDatabase::database().commit();
        qDebug() << "Successfully updated" << updatedCount << "income records to new format";
        return true;
    } else {
        QSqlDatabase::database().rollback();
        qDebug() << "No income records to update or update failed";
        return false;
    }
}

bool Database::updateProductStock(int productId, int newStock)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    // First, get current stock to calculate the difference
    QSqlQuery getCurrentStock;
    getCurrentStock.prepare("SELECT stock FROM products WHERE id = ? AND user_id = ?");
    getCurrentStock.addBindValue(productId);
    getCurrentStock.addBindValue(currentUserId);
    
    int currentStock = 0;
    if (getCurrentStock.exec() && getCurrentStock.next()) {
        currentStock = getCurrentStock.value("stock").toInt();
    }
    
    // Update the product stock
    QSqlQuery query;
    query.prepare("UPDATE products SET stock = ? WHERE id = ? AND user_id = ?");
    query.addBindValue(newStock);
    query.addBindValue(productId);
    query.addBindValue(currentUserId);

    if (!query.exec()) {
        qDebug() << "Error updating product stock:" << query.lastError().text();
        return false;
    }

    // Track stock movement if this is an addition (newStock > currentStock)
    int stockDifference = newStock - currentStock;
    if (stockDifference > 0) {
        // This is a stock addition, log it
        createStockMovementsTable(); // Ensure table exists
        logStockMovement(productId, stockDifference, "ADD", "Stock addition via interface");
    }

    return true;
}

bool Database::updateProduct(int productId, const QString &name, const QString &category, double price)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("UPDATE products SET name = ?, category = ?, price = ? WHERE id = ? AND user_id = ?");
    query.addBindValue(name);
    query.addBindValue(category);
    query.addBindValue(price);
    query.addBindValue(productId);
    query.addBindValue(currentUserId);

    if (!query.exec()) {
        qDebug() << "Error updating product:" << query.lastError().text();
        return false;
    }

    return true;
}

bool Database::updateProductWithImage(int productId, const QString &name, const QString &category, double price, const QString &imagePath)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("UPDATE products SET name = ?, category = ?, price = ?, image_path = ? WHERE id = ? AND user_id = ?");
    query.addBindValue(name);
    query.addBindValue(category);
    query.addBindValue(price);
    query.addBindValue(imagePath);
    query.addBindValue(productId);
    query.addBindValue(currentUserId);

    if (!query.exec()) {
        qDebug() << "Error updating product with image:" << query.lastError().text();
        return false;
    }

    return true;
}

QVariantMap Database::getProductById(int productId)
{
    QVariantMap product;
    QSqlQuery query;
    query.prepare("SELECT * FROM products WHERE id = ?");
    query.addBindValue(productId);    if (query.exec() && query.next()) {
        product.insert("id", query.value("id").toString());
        product.insert("name", query.value("name").toString());
        product.insert("category", query.value("category").toString());
        product.insert("stock", query.value("stock").toInt());        product.insert("price", query.value("price").toDouble());
        product.insert("image_path", query.value("image_path").toString());
    }
    
    return product;
}

bool Database::deleteProduct(int productId)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlDatabase::database().transaction();
    
    // First, delete all related purchases (only for current user's products)
    QSqlQuery deletePurchasesQuery;
    deletePurchasesQuery.prepare("DELETE FROM purchases WHERE product_id = ? AND user_id = ?");
    deletePurchasesQuery.addBindValue(productId);
    deletePurchasesQuery.addBindValue(currentUserId);
    
    if (!deletePurchasesQuery.exec()) {
        qDebug() << "Error deleting related purchases:" << deletePurchasesQuery.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // Then delete the product (only if owned by current user)
    QSqlQuery deleteProductQuery;
    deleteProductQuery.prepare("DELETE FROM products WHERE id = ? AND user_id = ?");
    deleteProductQuery.addBindValue(productId);
    deleteProductQuery.addBindValue(currentUserId);
    
    if (!deleteProductQuery.exec()) {
        qDebug() << "Error deleting product:" << deleteProductQuery.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    QSqlDatabase::database().commit();
    return true;
}

// Purchase functions
bool Database::addPurchase(int productId, const QString &customerName, int quantity, double totalPrice, const QString &notes)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("INSERT INTO purchases (user_id, product_id, customer_name, quantity, total_price, notes) VALUES (?, ?, ?, ?, ?, ?)");
    query.addBindValue(currentUserId);
    query.addBindValue(productId);
    query.addBindValue(customerName);
    query.addBindValue(quantity);
    query.addBindValue(totalPrice);
    query.addBindValue(notes);

    if (!query.exec()) {
        qDebug() << "Error adding purchase:" << query.lastError().text();
        return false;
    }

    return true;
}

int Database::addPurchaseWithReturn(int productId, const QString &customerName, int quantity, double totalPrice, const QString &notes)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return -1;
    }
    
    QSqlQuery query;
    query.prepare("INSERT INTO purchases (user_id, product_id, customer_name, quantity, total_price, notes) VALUES (?, ?, ?, ?, ?, ?)");
    query.addBindValue(currentUserId);
    query.addBindValue(productId);
    query.addBindValue(customerName);
    query.addBindValue(quantity);
    query.addBindValue(totalPrice);
    query.addBindValue(notes);

    if (!query.exec()) {
        qDebug() << "Error adding purchase:" << query.lastError().text();
        return -1;
    }

    return query.lastInsertId().toInt();
}

bool Database::updatePurchase(int purchaseId, const QString &customerName, int quantity, double totalPrice, const QString &notes)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlDatabase::database().transaction();
    
    // Get the linked income ID first
    QSqlQuery getIncomeId;
    getIncomeId.prepare("SELECT income_id FROM purchases WHERE id = ? AND user_id = ?");
    getIncomeId.addBindValue(purchaseId);
    getIncomeId.addBindValue(currentUserId);
    
    int incomeId = -1;
    if (getIncomeId.exec() && getIncomeId.next()) {
        incomeId = getIncomeId.value("income_id").toInt();
    }
    
    // Update the purchase (only if owned by current user)
    QSqlQuery updatePurchaseQuery;
    updatePurchaseQuery.prepare("UPDATE purchases SET customer_name = ?, quantity = ?, total_price = ?, notes = ? WHERE id = ? AND user_id = ?");
    updatePurchaseQuery.addBindValue(customerName);
    updatePurchaseQuery.addBindValue(quantity);
    updatePurchaseQuery.addBindValue(totalPrice);
    updatePurchaseQuery.addBindValue(notes);
    updatePurchaseQuery.addBindValue(purchaseId);
    updatePurchaseQuery.addBindValue(currentUserId);

    if (!updatePurchaseQuery.exec()) {
        qDebug() << "Error updating purchase:" << updatePurchaseQuery.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // If there's a linked income, update it as well
    if (incomeId > 0) {
        // Get product name for the new description
        QSqlQuery getProductName;
        getProductName.prepare("SELECT pr.name FROM purchases p JOIN products pr ON p.product_id = pr.id WHERE p.id = ? AND p.user_id = ?");
        getProductName.addBindValue(purchaseId);
        getProductName.addBindValue(currentUserId);
        
        QString productName = "";
        if (getProductName.exec() && getProductName.next()) {
            productName = getProductName.value("name").toString();
        }
        
        // Format the new description and nominal
        QString newDescription = productName + "-" + customerName + "-" + QString::number(quantity);
        QString newNominal = "Rp " + formatRupiah(QString::number(totalPrice));
        
        QSqlQuery updateIncomeQuery;
        updateIncomeQuery.prepare("UPDATE pemasukan SET nominal = ?, keterangan = ? WHERE id = ? AND user_id = ?");
        updateIncomeQuery.addBindValue(newNominal);
        updateIncomeQuery.addBindValue(newDescription);
        updateIncomeQuery.addBindValue(incomeId);
        updateIncomeQuery.addBindValue(currentUserId);
        
        if (!updateIncomeQuery.exec()) {
            qDebug() << "Error updating linked income:" << updateIncomeQuery.lastError().text();
            QSqlDatabase::database().rollback();
            return false;
        }
    }

    QSqlDatabase::database().commit();
    return true;
}

bool Database::deletePurchase(int purchaseId)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlDatabase::database().transaction();
    
    // Get the linked income ID first (only for current user's purchases)
    QSqlQuery getIncomeId;
    getIncomeId.prepare("SELECT income_id FROM purchases WHERE id = ? AND user_id = ?");
    getIncomeId.addBindValue(purchaseId);
    getIncomeId.addBindValue(currentUserId);
    
    int incomeId = -1;
    if (getIncomeId.exec() && getIncomeId.next()) {
        incomeId = getIncomeId.value("income_id").toInt();
    }
    
    // Delete the purchase (only if owned by current user)
    QSqlQuery deletePurchaseQuery;
    deletePurchaseQuery.prepare("DELETE FROM purchases WHERE id = ? AND user_id = ?");
    deletePurchaseQuery.addBindValue(purchaseId);
    deletePurchaseQuery.addBindValue(currentUserId);

    if (!deletePurchaseQuery.exec()) {
        qDebug() << "Error deleting purchase:" << deletePurchaseQuery.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // If there's a linked income, delete it as well (only if owned by current user)
    if (incomeId > 0) {
        QSqlQuery deleteIncomeQuery;
        deleteIncomeQuery.prepare("DELETE FROM pemasukan WHERE id = ? AND user_id = ?");
        deleteIncomeQuery.addBindValue(incomeId);
        deleteIncomeQuery.addBindValue(currentUserId);
        
        if (!deleteIncomeQuery.exec()) {
            qDebug() << "Error deleting linked income:" << deleteIncomeQuery.lastError().text();
            QSqlDatabase::database().rollback();
            return false;
        }
    }

    QSqlDatabase::database().commit();
    return true;
}

QVariantList Database::getPurchasesByProduct(int productId)
{
    QVariantList purchases;
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return purchases;
    }
    
    QSqlQuery query;
    query.prepare("SELECT p.*, pr.name as product_name FROM purchases p "
                  "JOIN products pr ON p.product_id = pr.id "
                  "WHERE p.product_id = ? AND p.user_id = ? ORDER BY p.created_at DESC");
    query.addBindValue(productId);
    query.addBindValue(currentUserId);

    if (query.exec()) {
        while (query.next()) {
            QVariantMap purchase;
            purchase.insert("id", query.value("id").toInt());
            purchase.insert("product_id", query.value("product_id").toInt());
            purchase.insert("product_name", query.value("product_name").toString());
            purchase.insert("customer_name", query.value("customer_name").toString());
            purchase.insert("quantity", query.value("quantity").toInt());
            purchase.insert("total_price", query.value("total_price").toDouble());
            purchase.insert("notes", query.value("notes").toString());
            purchase.insert("created_at", query.value("created_at").toString());
            purchase.insert("income_id", query.value("income_id").toString());
            purchases.append(purchase);
        }
    } else {
        qDebug() << "Error getting purchases by product:" << query.lastError().text();
    }

    return purchases;
}

QVariantList Database::getAllPurchases()
{
    QVariantList purchases;
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return purchases;
    }
    
    QSqlQuery query;
    query.prepare("SELECT p.*, pr.name as product_name FROM purchases p "
                  "JOIN products pr ON p.product_id = pr.id "
                  "WHERE p.user_id = ? ORDER BY p.created_at DESC");
    query.addBindValue(currentUserId);    if (query.exec()) {
        while (query.next()) {
            QVariantMap purchase;
            purchase.insert("id", query.value("id").toInt());
            purchase.insert("product_id", query.value("product_id").toInt());
            purchase.insert("product_name", query.value("product_name").toString());
            purchase.insert("customer_name", query.value("customer_name").toString());
            purchase.insert("quantity", query.value("quantity").toInt());
            purchase.insert("total_price", query.value("total_price").toDouble());
            purchase.insert("notes", query.value("notes").toString());
            purchase.insert("created_at", query.value("created_at").toString());
            purchases.append(purchase);
        }
    }
    
    return purchases;
}

// Summary statistics implementations
int Database::getTotalStock()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return 0;
    }
    
    QSqlQuery query;
    query.prepare("SELECT SUM(stock) FROM products WHERE user_id = ?");
    query.addBindValue(currentUserId);
    
    if (query.exec() && query.next()) {
        return query.value(0).toInt();
    }
    return 0;
}

int Database::getLowStockCount(int threshold)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return 0;
    }
    
    QSqlQuery query;
    query.prepare("SELECT COUNT(*) FROM products WHERE user_id = ? AND stock <= ? AND stock > 0");
    query.addBindValue(currentUserId);
    query.addBindValue(threshold);
    
    if (query.exec() && query.next()) {
        return query.value(0).toInt();
    }
    return 0;
}

int Database::getOutOfStockCount()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return 0;
    }
    
    QSqlQuery query;
    query.prepare("SELECT COUNT(*) FROM products WHERE user_id = ? AND stock = 0");
    query.addBindValue(currentUserId);
    
    if (query.exec() && query.next()) {
        return query.value(0).toInt();
    }
    return 0;
}

QString Database::getMostPopularProduct()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return "";
    }
    
    QSqlQuery query;
    query.prepare("SELECT pr.name, SUM(p.quantity) as total_sold "
                  "FROM purchases p "
                  "JOIN products pr ON p.product_id = pr.id "
                  "WHERE p.user_id = ? "
                  "GROUP BY p.product_id "
                  "ORDER BY total_sold DESC "
                  "LIMIT 1");
    query.addBindValue(currentUserId);
    
    if (query.exec() && query.next()) {
        return query.value("name").toString();
    }
    return "No sales data";
}

int Database::getMostPopularProductSoldCount()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return 0;
    }
    
    QSqlQuery query;
    query.prepare("SELECT SUM(p.quantity) as total_sold "
                  "FROM purchases p "
                  "JOIN products pr ON p.product_id = pr.id "
                  "WHERE p.user_id = ? "
                  "GROUP BY p.product_id "
                  "ORDER BY total_sold DESC "
                  "LIMIT 1");
    query.addBindValue(currentUserId);
    
    if (query.exec() && query.next()) {
        return query.value("total_sold").toInt();
    }
    return 0;
}

QVariantMap Database::getStockStatistics()
{
    QVariantMap stats;
    stats.insert("totalStock", getTotalStock());
    stats.insert("lowStockCount", getLowStockCount());
    stats.insert("outOfStockCount", getOutOfStockCount());
    stats.insert("mostPopularProduct", getMostPopularProduct());
    stats.insert("mostPopularProductSoldCount", getMostPopularProductSoldCount());
    return stats;
}

// Financial calculation methods for dashboard
double Database::getTotalPemasukan()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return 0.0;
    }
    
    QSqlQuery query;
    query.prepare("SELECT SUM(CAST(REPLACE(REPLACE(nominal, 'Rp ', ''), '.', '') AS REAL)) FROM pemasukan WHERE user_id = ?");
    query.addBindValue(currentUserId);
    
    if (query.exec() && query.next()) {
        return query.value(0).toDouble();
    }
    return 0.0;
}

double Database::getTotalPengeluaran()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return 0.0;
    }
    
    QSqlQuery query;
    query.prepare("SELECT SUM(CAST(REPLACE(REPLACE(nominal, 'Rp ', ''), '.', '') AS REAL)) FROM pengeluaran WHERE user_id = ?");
    query.addBindValue(currentUserId);
    
    if (query.exec() && query.next()) {
        return query.value(0).toDouble();
    }
    return 0.0;
}

double Database::getNetProfit()
{
    return getTotalPemasukan() - getTotalPengeluaran();
}

double Database::getProfitMargin()
{
    double totalIncome = getTotalPemasukan();
    if (totalIncome == 0) return 0.0;
    return (getNetProfit() / totalIncome) * 100.0;
}

QString Database::formatCurrency(double amount)
{
    QLocale locale(QLocale::Indonesian, QLocale::Indonesia);
    return "Rp " + locale.toString(static_cast<qlonglong>(amount));
}

// Product analytics methods for dashboard
QVariantList Database::getTopSellingProducts(int limit)
{
    QVariantList products;
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return products;
    }
    
    QSqlQuery query;
    query.prepare("SELECT pr.name, pr.category, pr.stock, SUM(p.quantity) as total_sold, pr.price "
                  "FROM purchases p "
                  "JOIN products pr ON p.product_id = pr.id "
                  "WHERE p.user_id = ? "
                  "GROUP BY p.product_id "
                  "ORDER BY total_sold DESC "
                  "LIMIT ?");
    query.addBindValue(currentUserId);
    query.addBindValue(limit);
    
    if (query.exec()) {
        while (query.next()) {
            QVariantMap product;
            product.insert("name", query.value("name").toString());
            product.insert("category", query.value("category").toString());
            product.insert("stock", query.value("stock").toInt());
            product.insert("totalSold", query.value("total_sold").toInt());
            product.insert("price", query.value("price").toDouble());
            products.append(product);
        }
    }
    
    return products;
}

int Database::getTotalSoldQuantity(int productId)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return 0;
    }
    
    QSqlQuery query;
    query.prepare("SELECT SUM(quantity) FROM purchases WHERE product_id = ? AND user_id = ?");
    query.addBindValue(productId);
    query.addBindValue(currentUserId);
    
    if (query.exec() && query.next()) {
        return query.value(0).toInt();
    }
    return 0;
}

// Stock information methods for dashboard
QVariantList Database::getLowStockProducts(int threshold)
{
    QVariantList products;
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return products;
    }
    
    QSqlQuery query;
    query.prepare("SELECT id, name, category, stock, price FROM products WHERE user_id = ? AND stock <= ? AND stock > 0 ORDER BY stock ASC");
    query.addBindValue(currentUserId);
    query.addBindValue(threshold);
    
    if (query.exec()) {
        while (query.next()) {
            QVariantMap product;
            product.insert("id", query.value("id").toString());
            product.insert("name", query.value("name").toString());
            product.insert("category", query.value("category").toString());
            product.insert("stock", query.value("stock").toInt());
            product.insert("price", query.value("price").toDouble());
            products.append(product);
        }
    }
    
    return products;
}

QVariantList Database::getOutOfStockProducts()
{
    QVariantList products;
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return products;
    }
    
    QSqlQuery query;
    query.prepare("SELECT id, name, category, stock, price FROM products WHERE user_id = ? AND stock = 0");
    query.addBindValue(currentUserId);
    
    if (query.exec()) {
        while (query.next()) {
            QVariantMap product;
            product.insert("id", query.value("id").toString());
            product.insert("name", query.value("name").toString());
            product.insert("category", query.value("category").toString());
            product.insert("stock", query.value("stock").toInt());
            product.insert("price", query.value("price").toDouble());
            products.append(product);
        }
    }
    
    return products;
}

QVariantList Database::getLowStockProductNames(int threshold)
{
    QVariantList names;
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return names;
    }
    
    QSqlQuery query;
    query.prepare("SELECT name FROM products WHERE user_id = ? AND stock <= ? AND stock > 0 ORDER BY stock ASC");
    query.addBindValue(currentUserId);
    query.addBindValue(threshold);
    
    if (query.exec()) {
        while (query.next()) {
            names.append(query.value("name").toString());
        }
    }
    
    return names;
}

QVariantList Database::getOutOfStockProductNames()
{
    QVariantList names;
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return names;
    }
    
    QSqlQuery query;
    query.prepare("SELECT name FROM products WHERE user_id = ? AND stock = 0");
    query.addBindValue(currentUserId);
    
    if (query.exec()) {
        while (query.next()) {
            names.append(query.value("name").toString());
        }
    }
    
    return names;
}

// Material movement methods for dashboard
int Database::getTotalItemsAddedThisWeek()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return 0;
    }
    
    // First, ensure stock_movements table exists
    createStockMovementsTable();
    
    QSqlQuery query;
    // Query actual stock additions from stock_movements table for the last 7 days
    query.prepare("SELECT SUM(quantity_added) FROM stock_movements WHERE user_id = ? AND movement_type = 'ADD' AND created_at >= date('now', '-7 days')");
    query.addBindValue(currentUserId);
    
    if (query.exec() && query.next()) {
        int result = query.value(0).toInt();
        qDebug() << "Total items added this week:" << result;
        return result;
    }
    return 0;
}

int Database::getTotalItemsSoldThisWeek()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return 0;
    }
    
    QSqlQuery query;
    query.prepare("SELECT SUM(quantity) FROM purchases WHERE user_id = ? AND created_at >= date('now', '-7 days')");
    query.addBindValue(currentUserId);
    
    if (query.exec() && query.next()) {
        return query.value(0).toInt();
    }
    return 0;
}

QVariantList Database::getRecentStockMovements(int limit)
{
    QVariantList movements;
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return movements;
    }
    
    QSqlQuery query;
    query.prepare("SELECT p.customer_name, pr.name as product_name, p.quantity, p.created_at "
                  "FROM purchases p "
                  "JOIN products pr ON p.product_id = pr.id "
                  "WHERE p.user_id = ? "
                  "ORDER BY p.created_at DESC "
                  "LIMIT ?");
    query.addBindValue(currentUserId);
    query.addBindValue(limit);
    
    if (query.exec()) {
        while (query.next()) {
            QVariantMap movement;
            movement.insert("customerName", query.value("customer_name").toString());
            movement.insert("productName", query.value("product_name").toString());
            movement.insert("quantity", query.value("quantity").toInt());
            movement.insert("createdAt", query.value("created_at").toString());
            movements.append(movement);
        }
    }
    
    return movements;
}

// Change calculation methods for dashboard statistics
QString Database::calculateStockChange()
{
    // Simplified calculation - compare current week vs previous week
    int currentWeek = getTotalItemsAddedThisWeek();
    // For demo purposes, assume a 5% increase
    return "+5%";
}

QString Database::calculateLowStockChange()
{
    // Simplified calculation
    return "-2%";
}

QString Database::calculateOutOfStockChange()
{
    // Simplified calculation
    return "+1%";
}

QString Database::calculatePopularProductChange()
{
    // Simplified calculation
    return "+10%";
}

// Financial trend calculation methods for dashboard cards
QString Database::calculateRevenueChange()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return "0%";
    }
    
    // Calculate current week and previous week dates
    QDate today = QDate::currentDate();
    QDate currentWeekStart = today.addDays(-7);
    QDate previousWeekStart = today.addDays(-14);
    QDate previousWeekEnd = today.addDays(-7);
    
    // Get all revenue data for this user
    QSqlQuery allRevenueQuery;
    allRevenueQuery.prepare("SELECT nominal, tanggal FROM pemasukan WHERE user_id = ?");
    allRevenueQuery.addBindValue(currentUserId);
    
    double currentWeekRevenue = 0.0;
    double previousWeekRevenue = 0.0;
    
    if (allRevenueQuery.exec()) {
        while (allRevenueQuery.next()) {
            QString nominal = allRevenueQuery.value("nominal").toString();
            QString tanggal = allRevenueQuery.value("tanggal").toString();
            
            // Parse nominal value
            QString cleanNominal = nominal;
            cleanNominal.remove("Rp ");
            cleanNominal.remove(".");
            double value = cleanNominal.toDouble();
            
            // Convert date and check which week this data belongs to
            QDate dateEntry = parseDate(tanggal);
            if (dateEntry.isValid()) {
                if (dateEntry >= currentWeekStart && dateEntry <= today) {
                    currentWeekRevenue += value;
                } else if (dateEntry >= previousWeekStart && dateEntry < previousWeekEnd) {
                    previousWeekRevenue += value;
                }
            }
        }
    }
    
    qDebug() << "Revenue Change - Current:" << currentWeekRevenue << "Previous:" << previousWeekRevenue;
    
    // Enhanced logic for better percentage calculation
    if (previousWeekRevenue == 0 && currentWeekRevenue == 0) {
        return "0%"; // No data in both periods
    } else if (previousWeekRevenue == 0 && currentWeekRevenue > 0) {
        return "Baru"; // New data this week
    } else if (previousWeekRevenue > 0 && currentWeekRevenue == 0) {
        return "-100%"; // No revenue this week but had revenue last week
    }
    
    double changePercent = ((currentWeekRevenue - previousWeekRevenue) / previousWeekRevenue) * 100.0;
    QString sign = changePercent >= 0 ? "+" : "";
    return QString("%1%2%").arg(sign).arg(QString::number(changePercent, 'f', 0));
}

QString Database::calculateExpenseChange()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return "0%";
    }
    
    // Calculate current week and previous week dates
    QDate today = QDate::currentDate();
    QDate currentWeekStart = today.addDays(-7);
    QDate previousWeekStart = today.addDays(-14);
    QDate previousWeekEnd = today.addDays(-7);
    
    // Get all expense data for this user
    QSqlQuery allExpenseQuery;
    allExpenseQuery.prepare("SELECT nominal, tanggal FROM pengeluaran WHERE user_id = ?");
    allExpenseQuery.addBindValue(currentUserId);
    
    double currentWeekExpense = 0.0;
    double previousWeekExpense = 0.0;
    
    if (allExpenseQuery.exec()) {
        while (allExpenseQuery.next()) {
            QString nominal = allExpenseQuery.value("nominal").toString();
            QString tanggal = allExpenseQuery.value("tanggal").toString();
            
            // Parse nominal value
            QString cleanNominal = nominal;
            cleanNominal.remove("Rp ");
            cleanNominal.remove(".");
            double value = cleanNominal.toDouble();
            
            // Convert date and check which week this data belongs to
            QDate dateEntry = parseDate(tanggal);
            if (dateEntry.isValid()) {
                if (dateEntry >= currentWeekStart && dateEntry <= today) {
                    currentWeekExpense += value;
                } else if (dateEntry >= previousWeekStart && dateEntry < previousWeekEnd) {
                    previousWeekExpense += value;
                }
            }
        }
    }
    
    qDebug() << "Expense Change - Current:" << currentWeekExpense << "Previous:" << previousWeekExpense;
    
    // Enhanced logic for better percentage calculation
    if (previousWeekExpense == 0 && currentWeekExpense == 0) {
        return "0%"; // No data in both periods
    } else if (previousWeekExpense == 0 && currentWeekExpense > 0) {
        return "Baru"; // New expenses this week
    } else if (previousWeekExpense > 0 && currentWeekExpense == 0) {
        return "-100%"; // No expenses this week but had expenses last week
    }
    
    double changePercent = ((currentWeekExpense - previousWeekExpense) / previousWeekExpense) * 100.0;
    QString sign = changePercent >= 0 ? "+" : "";
    return QString("%1%2%").arg(sign).arg(QString::number(changePercent, 'f', 0));
}

QString Database::calculateNetProfitChange()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return "0%";
    }
    
    // Calculate current week and previous week dates
    QDate today = QDate::currentDate();
    QDate currentWeekStart = today.addDays(-7);
    QDate previousWeekStart = today.addDays(-14);
    QDate previousWeekEnd = today.addDays(-7);
    
    // Get all financial data for this user
    QSqlQuery allRevenueQuery, allExpenseQuery;
    allRevenueQuery.prepare("SELECT nominal, tanggal FROM pemasukan WHERE user_id = ?");
    allRevenueQuery.addBindValue(currentUserId);
    
    allExpenseQuery.prepare("SELECT nominal, tanggal FROM pengeluaran WHERE user_id = ?");
    allExpenseQuery.addBindValue(currentUserId);
    
    double currentRevenue = 0.0, currentExpense = 0.0;
    double previousRevenue = 0.0, previousExpense = 0.0;
    
    // Process revenue data
    if (allRevenueQuery.exec()) {
        while (allRevenueQuery.next()) {
            QString nominal = allRevenueQuery.value("nominal").toString();
            QString tanggal = allRevenueQuery.value("tanggal").toString();
            
            QString cleanNominal = nominal;
            cleanNominal.remove("Rp ");
            cleanNominal.remove(".");
            double value = cleanNominal.toDouble();
            
            QDate dateEntry = parseDate(tanggal);
            if (dateEntry.isValid()) {
                if (dateEntry >= currentWeekStart && dateEntry <= today) {
                    currentRevenue += value;
                } else if (dateEntry >= previousWeekStart && dateEntry < previousWeekEnd) {
                    previousRevenue += value;
                }
            }
        }
    }
    
    // Process expense data
    if (allExpenseQuery.exec()) {
        while (allExpenseQuery.next()) {
            QString nominal = allExpenseQuery.value("nominal").toString();
            QString tanggal = allExpenseQuery.value("tanggal").toString();
            
            QString cleanNominal = nominal;
            cleanNominal.remove("Rp ");
            cleanNominal.remove(".");
            double value = cleanNominal.toDouble();
            
            QDate dateEntry = parseDate(tanggal);
            if (dateEntry.isValid()) {
                if (dateEntry >= currentWeekStart && dateEntry <= today) {
                    currentExpense += value;
                } else if (dateEntry >= previousWeekStart && dateEntry < previousWeekEnd) {
                    previousExpense += value;
                }
            }
        }
    }
    
    double currentNetProfit = currentRevenue - currentExpense;
    double previousNetProfit = previousRevenue - previousExpense;
    
    qDebug() << "Net Profit Change - Current:" << currentNetProfit << "Previous:" << previousNetProfit;
    
    // Enhanced logic for net profit change
    if (previousNetProfit == 0 && currentNetProfit == 0) {
        return "0%"; // No data in both periods
    } else if (previousNetProfit == 0 && currentNetProfit != 0) {
        return "Baru"; // New profit/loss data this week
    } else if (previousNetProfit != 0 && currentNetProfit == 0) {
        return previousNetProfit > 0 ? "-100%" : "+100%"; // Lost all profit or eliminated all loss
    }
    
    double changePercent = ((currentNetProfit - previousNetProfit) / qAbs(previousNetProfit)) * 100.0;
    QString sign = changePercent >= 0 ? "+" : "";
    return QString("%1%2%").arg(sign).arg(QString::number(changePercent, 'f', 0));
}

QString Database::calculateProfitMarginChange()
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return "0%";
    }
    
    // Calculate current week and previous week dates
    QDate today = QDate::currentDate();
    QDate currentWeekStart = today.addDays(-7);
    QDate previousWeekStart = today.addDays(-14);
    QDate previousWeekEnd = today.addDays(-7);
    
    // Get all financial data for this user
    QSqlQuery allRevenueQuery, allExpenseQuery;
    allRevenueQuery.prepare("SELECT nominal, tanggal FROM pemasukan WHERE user_id = ?");
    allRevenueQuery.addBindValue(currentUserId);
    
    allExpenseQuery.prepare("SELECT nominal, tanggal FROM pengeluaran WHERE user_id = ?");
    allExpenseQuery.addBindValue(currentUserId);
    
    double currentRevenue = 0.0, currentExpense = 0.0;
    double previousRevenue = 0.0, previousExpense = 0.0;
    
    // Process revenue data
    if (allRevenueQuery.exec()) {
        while (allRevenueQuery.next()) {
            QString nominal = allRevenueQuery.value("nominal").toString();
            QString tanggal = allRevenueQuery.value("tanggal").toString();
            
            QString cleanNominal = nominal;
            cleanNominal.remove("Rp ");
            cleanNominal.remove(".");
            double value = cleanNominal.toDouble();
            
            QDate dateEntry = parseDate(tanggal);
            if (dateEntry.isValid()) {
                if (dateEntry >= currentWeekStart && dateEntry <= today) {
                    currentRevenue += value;
                } else if (dateEntry >= previousWeekStart && dateEntry < previousWeekEnd) {
                    previousRevenue += value;
                }
            }
        }
    }
    
    // Process expense data
    if (allExpenseQuery.exec()) {
        while (allExpenseQuery.next()) {
            QString nominal = allExpenseQuery.value("nominal").toString();
            QString tanggal = allExpenseQuery.value("tanggal").toString();
            
            QString cleanNominal = nominal;
            cleanNominal.remove("Rp ");
            cleanNominal.remove(".");
            double value = cleanNominal.toDouble();
            
            QDate dateEntry = parseDate(tanggal);
            if (dateEntry.isValid()) {
                if (dateEntry >= currentWeekStart && dateEntry <= today) {
                    currentExpense += value;
                } else if (dateEntry >= previousWeekStart && dateEntry < previousWeekEnd) {
                    previousExpense += value;
                }
            }
        }
    }
    
    double currentProfitMargin = currentRevenue > 0 ? ((currentRevenue - currentExpense) / currentRevenue) * 100.0 : 0.0;
    double previousProfitMargin = previousRevenue > 0 ? ((previousRevenue - previousExpense) / previousRevenue) * 100.0 : 0.0;
    
    qDebug() << "Profit Margin Change - Current:" << currentProfitMargin << "% Previous:" << previousProfitMargin << "%";
    
    // Enhanced logic for profit margin change
    if (previousRevenue == 0 && currentRevenue == 0) {
        return "0%"; // No revenue data in both periods
    } else if (previousRevenue == 0 && currentRevenue > 0) {
        return "Baru"; // New revenue data this week
    } else if (previousRevenue > 0 && currentRevenue == 0) {
        return "-100%"; // No revenue this week but had revenue last week
    }
    
    // Calculate percentage point change in profit margin
    double marginChange = currentProfitMargin - previousProfitMargin;
    QString sign = marginChange >= 0 ? "+" : "";
    return QString("%1%2").arg(sign).arg(QString::number(marginChange, 'f', 1));
}

// Recovery password methods
bool Database::setRecoveryKey(const QString &recoveryKey)
{
    if (!isUserLoggedIn() || recoveryKey.trimmed().isEmpty()) {
        qDebug() << "Error: User not logged in or recovery key is empty";
        return false;
    }
    
    if (recoveryKey.trimmed().length() < 6) {
        qDebug() << "Error: Recovery key must be at least 6 characters";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("UPDATE users SET recovery_key = ? WHERE id = ?");
    query.addBindValue(hashPassword(recoveryKey.trimmed()));
    query.addBindValue(currentUserId);
    
    bool success = query.exec();
    if (!success) {
        qDebug() << "Error setting recovery key:" << query.lastError().text();
    } else {
        qDebug() << "Recovery key set successfully for user ID:" << currentUserId;
    }
    return success;
}

bool Database::verifyRecoveryKey(const QString &username, const QString &recoveryKey)
{
    if (username.trimmed().isEmpty() || recoveryKey.trimmed().isEmpty()) {
        qDebug() << "Error: Username or recovery key is empty";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("SELECT recovery_key FROM users WHERE username = ?");
    query.addBindValue(username.trimmed());
    
    if (query.exec() && query.next()) {
        QString storedHash = query.value("recovery_key").toString();
        if (storedHash.isEmpty()) {
            qDebug() << "Error: No recovery key set for user:" << username;
            return false;
        }
        bool isValid = verifyPassword(recoveryKey.trimmed(), storedHash);
        qDebug() << "Recovery key verification for user" << username << ":" << (isValid ? "success" : "failed");
        return isValid;
    }
    qDebug() << "Error: User not found:" << username;
    return false;
}

bool Database::resetPasswordWithRecovery(const QString &username, const QString &recoveryKey, const QString &newPassword)
{
    if (!verifyRecoveryKey(username, recoveryKey)) {
        qDebug() << "Error: Invalid recovery key for user:" << username;
        return false;
    }
    
    if (newPassword.length() < 6) {
        qDebug() << "Error: New password too short (minimum 6 characters)";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("UPDATE users SET password_hash = ? WHERE username = ?");
    query.addBindValue(hashPassword(newPassword));
    query.addBindValue(username.trimmed());
    
    bool success = query.exec();
    if (!success) {
        qDebug() << "Error resetting password:" << query.lastError().text();
    } else {
        qDebug() << "Password reset successfully for user:" << username;
    }
    return success;
}

bool Database::hasRecoveryKey(const QString &username)
{
    if (username.trimmed().isEmpty()) {
        qDebug() << "Error: Username is empty";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("SELECT recovery_key FROM users WHERE username = ?");
    query.addBindValue(username.trimmed());
    
    if (query.exec() && query.next()) {
        QString recoveryKey = query.value("recovery_key").toString();
        bool hasKey = !recoveryKey.isEmpty();
        qDebug() << "User" << username << (hasKey ? "has" : "does not have") << "recovery key";
        return hasKey;
    }
    qDebug() << "Error: User not found:" << username;
   
    return false;
}

bool Database::currentUserHasRecoveryKey()
{
    if (!isUserLoggedIn()) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("SELECT recovery_key FROM users WHERE id = ?");
    query.addBindValue(currentUserId);
    
    if (query.exec() && query.next()) {
        QString recoveryKey = query.value("recovery_key").toString();
        bool hasKey = !recoveryKey.isEmpty();
        qDebug() << "Current user" << (hasKey ? "has" : "does not have") << "recovery key";
        return hasKey;
    }
    qDebug() << "Error: Could not check recovery key for current user";
    return false;
}

// Password hashing and verification methods
QString Database::hashPassword(const QString &password)
{
    QCryptographicHash hash(QCryptographicHash::Sha256);
    hash.addData(password.toUtf8());
    return hash.result().toHex();
}

bool Database::verifyPassword(const QString &password, const QString &hashedPassword)
{
    return hashPassword(password) == hashedPassword;
}

bool Database::createUser(const QString &username, const QString &password, const QString &fullName)
{
    if (username.trimmed().isEmpty() || password.isEmpty()) {
        qDebug() << "Error: Username and password cannot be empty";
        return false;
    }
      // Check if username already exists
    if (!getUserByUsername(username).isEmpty()) {
        qDebug() << "Error: Username already exists";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("INSERT INTO users (username, password_hash, full_name, created_at) VALUES (?, ?, ?, ?)");
    query.addBindValue(username.trimmed());
    query.addBindValue(hashPassword(password));
    query.addBindValue(fullName.trimmed().isEmpty() ? username.trimmed() : fullName.trimmed());
    query.addBindValue(QDateTime::currentDateTime().toString(Qt::ISODate));
    
    if (!query.exec()) {
        qDebug() << "Error creating user:" << query.lastError().text();
        return false;
    }
    
    qDebug() << "User created successfully:" << username;
    return true;
}

bool Database::authenticateUser(const QString &username, const QString &password)
{
    if (username.trimmed().isEmpty() || password.isEmpty()) {
        qDebug() << "Error: Username and password cannot be empty";
        return false;
    }
      QVariantMap user = getUserByUsername(username.trimmed());
    if (user.isEmpty()) {
        qDebug() << "Error: User not found";
        return false;
    }
    
    QString storedHash = user.value("password_hash").toString();
    if (verifyPassword(password, storedHash)) {
        // Set current user session
        currentUserId = user.value("id").toInt();
        currentUsername = user.value("username").toString();
        qDebug() << "User authenticated successfully:" << currentUsername;
        return true;
    }
    
    qDebug() << "Error: Invalid password";
    return false;
}

QVariantMap Database::getUserByUsername(const QString &username)
{
    QVariantMap user;
    if (username.trimmed().isEmpty()) {
        return user;
    }
    
    QSqlQuery query;
    query.prepare("SELECT id, username, password_hash, full_name, created_at FROM users WHERE username = ?");
    query.addBindValue(username.trimmed());
    
    if (query.exec() && query.next()) {
        user.insert("id", query.value("id"));
        user.insert("username", query.value("username"));
        user.insert("password_hash", query.value("password_hash"));
        user.insert("full_name", query.value("full_name"));
        user.insert("created_at", query.value("created_at"));
    }
    
    return user;
}

QVariantMap Database::getUserById(int userId)
{
    QVariantMap user;
    if (userId <= 0) {
        qDebug() << "Error: Invalid user ID";
        return user;
    }
    
    QSqlQuery query;
    query.prepare("SELECT id, username, full_name, created_at FROM users WHERE id = ?");
    query.addBindValue(userId);
    
    if (query.exec() && query.next()) {
        user.insert("id", query.value("id"));
        user.insert("username", query.value("username"));
        user.insert("full_name", query.value("full_name"));
        user.insert("created_at", query.value("created_at"));
    }
    
    return user;
}

QVariantMap Database::getCurrentUser()
{
    if (currentUserId <= 0) {
        return QVariantMap();
    }
      QSqlQuery query;
    query.prepare("SELECT id, username, full_name, profile_photo, created_at FROM users WHERE id = ?");
    query.addBindValue(currentUserId);
    
    QVariantMap user;
    if (query.exec() && query.next()) {
        user.insert("id", query.value("id"));
        user.insert("username", query.value("username"));
        user.insert("full_name", query.value("full_name"));
        user.insert("profile_photo", query.value("profile_photo"));
        user.insert("created_at", query.value("created_at"));
    }
    
    return user;
}

bool Database::updateUserProfile(const QString &fullName)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("UPDATE users SET full_name = ? WHERE id = ?");
    query.addBindValue(fullName.trimmed());
    query.addBindValue(currentUserId);
      if (!query.exec()) {
        qDebug() << "Error updating user profile:" << query.lastError().text();
        return false;
    }
      return true;
}

bool Database::updateUserProfileWithPhoto(const QString &fullName, const QString &profilePhotoPath)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("UPDATE users SET full_name = ?, profile_photo = ? WHERE id = ?");
    query.addBindValue(fullName.trimmed());
    query.addBindValue(profilePhotoPath.trimmed());
    query.addBindValue(currentUserId);
    
    if (!query.exec()) {
        qDebug() << "Error updating user profile with photo:" << query.lastError().text();
        return false;
    }
    
    return true;
}

bool Database::changePassword(const QString &currentPassword, const QString &newPassword)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    if (currentPassword.isEmpty() || newPassword.isEmpty()) {
        qDebug() << "Error: Passwords cannot be empty";
        return false;
    }
    
    // Verify current password
    QVariantMap user = getCurrentUser();
    if (user.isEmpty()) {
        qDebug() << "Error: Could not retrieve current user";
        return false;
    }
    
    QSqlQuery getPasswordQuery;
    getPasswordQuery.prepare("SELECT password_hash FROM users WHERE id = ?");
    getPasswordQuery.addBindValue(currentUserId);
    
    if (!getPasswordQuery.exec() || !getPasswordQuery.next()) {
        qDebug() << "Error retrieving user password";
        return false;
    }
    
    QString storedHash = getPasswordQuery.value("password_hash").toString();
    if (!verifyPassword(currentPassword, storedHash)) {
        qDebug() << "Error: Current password is incorrect";
        return false;
    }
    
    // Update password
    QSqlQuery updateQuery;
    updateQuery.prepare("UPDATE users SET password_hash = ? WHERE id = ?");
    updateQuery.addBindValue(hashPassword(newPassword));
    updateQuery.addBindValue(currentUserId);
    
    if (!updateQuery.exec()) {
        qDebug() << "Error updating password:" << updateQuery.lastError().text();
        return false;
    }
    
    qDebug() << "Password updated successfully";
    return true;
}

void Database::logoutUser()
{
    currentUserId = -1;
    currentUsername.clear();
    qDebug() << "User logged out successfully";
}

bool Database::isUserLoggedIn() const
{
    return currentUserId > 0;
}

bool Database::updateUserPassword(int userId, const QString &newPassword)
{
    if (userId <= 0) {
        qDebug() << "Error: Invalid user ID";
        return false;
    }
    
    if (newPassword.isEmpty()) {
        qDebug() << "Error: New password cannot be empty";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("UPDATE users SET password_hash = ? WHERE id = ?");
    query.addBindValue(hashPassword(newPassword));
    query.addBindValue(userId);
    
    if (!query.exec()) {
        qDebug() << "Error updating user password:" << query.lastError().text();
        return false;
    }
    
    qDebug() << "User password updated successfully for user ID:" << userId;
    return true;
}

QVariantList Database::getAllUsers()
{
    QVariantList users;
    QSqlQuery query;
    query.prepare("SELECT id, username, full_name, created_at FROM users ORDER BY id ASC");
    
    if (query.exec()) {
        while (query.next()) {
            QVariantMap user;
            user.insert("id", query.value("id"));
            user.insert("username", query.value("username"));
            user.insert("full_name", query.value("full_name"));
            user.insert("created_at", query.value("created_at"));
            users.append(user);
        }
    } else {
        qDebug() << "Error getting all users:" << query.lastError().text();
    }
    
    return users;
}

bool Database::deleteUser(int userId)
{
    if (userId <= 0) {
        qDebug() << "Error: Invalid user ID";
        return false;
    }
    
    // Prevent deleting currently logged in user
    if (userId == currentUserId) {
        qDebug() << "Error: Cannot delete currently logged in user";
        return false;
    }
    
    QSqlDatabase::database().transaction();
    
    // Delete all user-related data (cascade delete)
    QSqlQuery deleteProducts, deletePurchases, deletePemasukan, deletePengeluaran, deleteUser;
    
    // Delete products
    deleteProducts.prepare("DELETE FROM products WHERE user_id = ?");
    deleteProducts.addBindValue(userId);
    if (!deleteProducts.exec()) {
        qDebug() << "Error deleting user products:" << deleteProducts.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // Delete purchases
    deletePurchases.prepare("DELETE FROM purchases WHERE user_id = ?");
    deletePurchases.addBindValue(userId);
    if (!deletePurchases.exec()) {
        qDebug() << "Error deleting user purchases:" << deletePurchases.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // Delete pemasukan
    deletePemasukan.prepare("DELETE FROM pemasukan WHERE user_id = ?");
    deletePemasukan.addBindValue(userId);
    if (!deletePemasukan.exec()) {
        qDebug() << "Error deleting user pemasukan:" << deletePemasukan.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // Delete pengeluaran
    deletePengeluaran.prepare("DELETE FROM pengeluaran WHERE user_id = ?");
    deletePengeluaran.addBindValue(userId);
    if (!deletePengeluaran.exec()) {
        qDebug() << "Error deleting user pengeluaran:" << deletePengeluaran.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    // Finally delete the user
    deleteUser.prepare("DELETE FROM users WHERE id = ?");
    deleteUser.addBindValue(userId);
    if (!deleteUser.exec()) {
        qDebug() << "Error deleting user:" << deleteUser.lastError().text();
        QSqlDatabase::database().rollback();
        return false;
    }
    
    QSqlDatabase::database().commit();
    qDebug() << "User and all related data deleted successfully for user ID:" << userId;
    return true;
}

bool Database::setCurrentUser(int userId)
{
    if (userId <= 0) {
        qDebug() << "Error: Invalid user ID";
        return false;
    }
    
    QVariantMap user = getUserById(userId);
    if (user.isEmpty()) {
        qDebug() << "Error: User not found with ID:" << userId;
        return false;
    }
    
    currentUserId = userId;
    currentUsername = user.value("username").toString();
    qDebug() << "Current user set to:" << currentUsername << "(ID:" << userId << ")";
    return true;
}

int Database::getCurrentUserId() const
{
    return currentUserId;
}

QString Database::getCurrentUsername() const
{
    return currentUsername;
}

// Test methods for weekly trend calculation
bool Database::addTestPemasukanWithDate(const QString &nominal, const QString &keterangan, const QString &tanggal, const QString &jam) {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("INSERT INTO pemasukan (user_id, nominal, keterangan, tanggal, jam) VALUES (?, ?, ?, ?, ?)");
    query.addBindValue(currentUserId);
    query.addBindValue(nominal);
    query.addBindValue(keterangan + " (TEST DATA)");
    query.addBindValue(tanggal);
    query.addBindValue(jam);
    
    bool success = query.exec();
    if (success) {
        qDebug() << "Added test pemasukan:" << nominal << "on" << tanggal;
    } else {
        qDebug() << "Failed to add test pemasukan:" << query.lastError().text();
    }
    return success;
}

bool Database::addTestPengeluaranWithDate(const QString &nominal, const QString &keterangan, const QString &tanggal, const QString &jam) {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("INSERT INTO pengeluaran (user_id, nominal, keterangan, tanggal, jam) VALUES (?, ?, ?, ?, ?)");
    query.addBindValue(currentUserId);
    query.addBindValue(nominal);
    query.addBindValue(keterangan + " (TEST DATA)");
    query.addBindValue(tanggal);
    query.addBindValue(jam);
    
    bool success = query.exec();
    if (success) {
        qDebug() << "Added test pengeluaran:" << nominal << "on" << tanggal;
    } else {
        qDebug() << "Failed to add test pengeluaran:" << query.lastError().text();
    }
    return success;
}

bool Database::clearTestData() {
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlDatabase::database().transaction();
    
    QSqlQuery deletePemasukanTest;
    deletePemasukanTest.prepare("DELETE FROM pemasukan WHERE user_id = ? AND keterangan LIKE '%(TEST DATA)'");
    deletePemasukanTest.addBindValue(currentUserId);
    
    QSqlQuery deletePengeluaranTest;
    deletePengeluaranTest.prepare("DELETE FROM pengeluaran WHERE user_id = ? AND keterangan LIKE '%(TEST DATA)'");
    deletePengeluaranTest.addBindValue(currentUserId);
    
    bool success = deletePemasukanTest.exec() && deletePengeluaranTest.exec();
    
    if (success) {
        QSqlDatabase::database().commit();
        qDebug() << "Test data cleared successfully";
    } else {
        QSqlDatabase::database().rollback();
        qDebug() << "Failed to clear test data";
    }
    
    return success;
}

QVariantMap Database::getWeeklyTrendDebugInfo() {
    QVariantMap result;
    
    if (currentUserId <= 0) {
        result["error"] = "No user logged in";
        return result;
    }
    
    // Calculate current week and previous week dates
    QDate today = QDate::currentDate();
    QDate currentWeekStart = today.addDays(-7);
    QDate previousWeekStart = today.addDays(-14);
    QDate previousWeekEnd = today.addDays(-7);
    
    // Get all financial data for this user
    QSqlQuery allRevenueQuery, allExpenseQuery;
    allRevenueQuery.prepare("SELECT nominal, tanggal FROM pemasukan WHERE user_id = ?");
    allRevenueQuery.addBindValue(currentUserId);
    
    allExpenseQuery.prepare("SELECT nominal, tanggal FROM pengeluaran WHERE user_id = ?");
    allExpenseQuery.addBindValue(currentUserId);
    
    double currentRevenue = 0.0, currentExpense = 0.0;
    double previousRevenue = 0.0, previousExpense = 0.0;
    
    // Process revenue data
    if (allRevenueQuery.exec()) {
        while (allRevenueQuery.next()) {
            QString nominal = allRevenueQuery.value("nominal").toString();
            QString tanggal = allRevenueQuery.value("tanggal").toString();
            
            QString cleanNominal = nominal;
            cleanNominal.remove("Rp ");
            cleanNominal.remove(".");
            double value = cleanNominal.toDouble();
            
            QDate dateEntry = parseDate(tanggal);
            if (dateEntry.isValid()) {
                if (dateEntry >= currentWeekStart && dateEntry <= today) {
                    currentRevenue += value;
                } else if (dateEntry >= previousWeekStart && dateEntry < previousWeekEnd) {
                    previousRevenue += value;
                }
            }
        }
    }
    
    // Process expense data
    if (allExpenseQuery.exec()) {
        while (allExpenseQuery.next()) {
            QString nominal = allExpenseQuery.value("nominal").toString();
            QString tanggal = allExpenseQuery.value("tanggal").toString();
            
            QString cleanNominal = nominal;
            cleanNominal.remove("Rp ");
            cleanNominal.remove(".");
            double value = cleanNominal.toDouble();
            
            QDate dateEntry = parseDate(tanggal);
            if (dateEntry.isValid()) {
                if (dateEntry >= currentWeekStart && dateEntry <= today) {
                    currentExpense += value;
                } else if (dateEntry >= previousWeekStart && dateEntry < previousWeekEnd) {
                    previousExpense += value;
                }
            }
        }
    }
    
    result["currentWeekRevenue"] = currentRevenue;
    result["currentWeekExpense"] = currentExpense;
    result["previousWeekRevenue"] = previousRevenue;
    result["previousWeekExpense"] = previousExpense;
    result["currentWeekProfit"] = currentRevenue - currentExpense;
    result["previousWeekProfit"] = previousRevenue - previousExpense;
    
    // Date ranges for reference
    result["currentWeekRange"] = QString("From %1 to %2").arg(currentWeekStart.toString("yyyy-MM-dd"), today.toString("yyyy-MM-dd"));
    result["previousWeekRange"] = QString("From %1 to %2").arg(previousWeekStart.toString("yyyy-MM-dd"), previousWeekEnd.addDays(-1).toString("yyyy-MM-dd"));
    
    return result;
}

// Helper function to parse date from both DD MMM YYYY and YYYY-MM-DD formats
QDate Database::parseDate(const QString &dateStr) {
    // Try to parse DD MMM YYYY format first (e.g., "18 Des 2024")
    if (dateStr.contains(" ")) {
        QStringList parts = dateStr.split(" ");
        if (parts.size() == 3) {
            int day = parts[0].toInt();
            QString monthStr = parts[1];
            int year = parts[2].toInt();
            
            QStringList monthNames = {"Jan", "Feb", "Mar", "Apr", "Mei", "Jun", 
                                      "Jul", "Agu", "Sep", "Okt", "Nov", "Des"};
            int month = monthNames.indexOf(monthStr) + 1;
            
            if (month > 0 && day > 0 && year > 0) {
                return QDate(year, month, day);
            }
        }
    } else if (dateStr.contains("-")) {
        // Parse YYYY-MM-DD format
        return QDate::fromString(dateStr, "yyyy-MM-dd");
    }
    
    return QDate(); // Invalid date
}

// Helper function to convert DD MMM YYYY format to YYYY-MM-DD
QString Database::convertDateToISO(const QString &dateStr) {
    QDate date = parseDate(dateStr);
    if (date.isValid()) {
        return date.toString("yyyy-MM-dd");
    }
    
    // Default fallback - return current date
    QDate today = QDate::currentDate();
    return today.toString("yyyy-MM-dd");
}

// Helper function to create stock_movements table if it doesn't exist
bool Database::createStockMovementsTable()
{
    QSqlQuery query;
    bool success = query.exec(
        "CREATE TABLE IF NOT EXISTS stock_movements ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT, "
        "user_id INTEGER NOT NULL, "
        "product_id INTEGER NOT NULL, "
        "quantity_added INTEGER NOT NULL, "
        "movement_type TEXT NOT NULL, "
        "description TEXT, "
        "created_at DATETIME DEFAULT CURRENT_TIMESTAMP, "
        "FOREIGN KEY (user_id) REFERENCES users(id), "
        "FOREIGN KEY (product_id) REFERENCES products(id)"
        ");"
    );

    if (!success) {
        qDebug() << "Error creating stock_movements table:" << query.lastError().text();
        return false;
    }
    
    return true;
}

// Helper function to log stock movements
bool Database::logStockMovement(int productId, int quantity, const QString &movementType, const QString &description)
{
    if (currentUserId <= 0) {
        qDebug() << "Error: No user logged in";
        return false;
    }
    
    QSqlQuery query;
    query.prepare("INSERT INTO stock_movements (user_id, product_id, quantity_added, movement_type, description) VALUES (?, ?, ?, ?, ?)");
    query.addBindValue(currentUserId);
    query.addBindValue(productId);
    query.addBindValue(quantity);
    query.addBindValue(movementType);
    query.addBindValue(description);

    if (!query.exec()) {
        qDebug() << "Error logging stock movement:" << query.lastError().text();
        return false;
    }

    qDebug() << "Logged stock movement: Product" << productId << "Quantity" << quantity << "Type" << movementType;
    return true;
}
