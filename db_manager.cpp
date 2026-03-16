#include "Db_manager.h"
#include <QSqlQuery>
#include <QSqlError>
#include "QCoreApplication"
#include <QDebug>

DBManager::DBManager(QObject *parent) : QObject(parent) {}

void DBManager::init()
{
    if (!db.isOpen()) {

           if (dbpath.isEmpty()) {
               dbpath ="C:/QT programs/Server_client/products404.db";
               qDebug() << "Creating default DB:" << dbpath;
           }

           if (!db.isValid())
               db = QSqlDatabase::addDatabase("QSQLITE");
           db.setDatabaseName(dbpath);
    }


    if(!db.open())
        qDebug() << "DB open error";

    QSqlQuery q;
    q.exec("CREATE TABLE IF NOT EXISTS products("
           "id INTEGER PRIMARY KEY AUTOINCREMENT,"
           "name TEXT,"
           "volume TEXT,"
           "market TEXT,"
           "credit TEXT)");
}

void DBManager::addProduct(QString n, QString v, QString m, QString c)
{
    QSqlQuery q;
    q.prepare("INSERT INTO products(name,volume,market,credit)"
              "VALUES(?,?,?,?)");
    q.addBindValue(n);
    q.addBindValue(v);
    q.addBindValue(m);
    q.addBindValue(c);
    q.exec();
    emit dataChanged();
}

bool DBManager::openDatabase(QString path)
{
    if(db.isOpen())
        db.close();

    dbpath = path;

       if (!db.isValid())
           db = QSqlDatabase::addDatabase("QSQLITE");


    db.setDatabaseName(dbpath);

    if(!db.open()) {
        qDebug() << "DB open error:" << db.lastError();
        return false;
    }

    return true;
}

QVariantList DBManager::getProducts()
{
    QVariantList list;

    QSqlQuery q(db);   // IMPORTANT: pass db here

    if(!q.exec("SELECT name, volume, market, credit FROM products")) {
        qDebug() << "Select error:" << q.lastError();
        return list;
    }

    while(q.next()) {
        QVariantMap row;
        row["name"] = q.value(0).toString();
        row["volume"] = q.value(1).toString();
        row["market"] = q.value(2).toString();
        row["credit"] = q.value(3).toString();
        list.append(row);
    }

    return list;
}



void DBManager::clearTable()
{
    QSqlQuery q;
    if(!q.exec("DELETE FROM products"))
        qDebug() << "Delete error:" << q.lastError();
}

void DBManager::closeDatabase()
{
    if (db.isOpen())
            db.close();

        QString connName = db.connectionName();
        db = QSqlDatabase();        // release object first

        QSqlDatabase::removeDatabase(connName);   // ⭐ remove connection

        dbpath.clear();

        qDebug() << "Database fully closed and path cleared";
}


