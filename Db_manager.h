#ifndef DB_MANAGER_H
#define DB_MANAGER_H
#include <QObject>
#include <QSqlDatabase>
#include <QVariant>
#include <QVariantList>
#include <QVariantMap>

class  DBManager : public QObject
{
    Q_OBJECT
public:
    explicit DBManager(QObject *parent = nullptr);

       Q_INVOKABLE void init();
       Q_INVOKABLE void addProduct(QString name, QString volume,
                                   QString market, QString credit);
//       Q_INVOKABLE void updateProduct(int id, QString name,
//                                      QString volume, QString market, QString credit);
//       Q_INVOKABLE void deleteProduct(int id);
      Q_INVOKABLE void clearTable();
    Q_INVOKABLE bool openDatabase(QString path);
    Q_INVOKABLE QVariantList getProducts();

    Q_INVOKABLE void closeDatabase();

signals:
    void dataChanged();

private:
    QSqlDatabase db;
    QString dbpath;
};



#endif // DB_MANAGER_H
