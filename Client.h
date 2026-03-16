#ifndef CLIENT_H
#define CLIENT_H
#include <QObject>
#include <QTcpSocket>

class Client : public QObject
{
    Q_OBJECT
public:
    explicit Client(QObject *parent = nullptr);

    Q_INVOKABLE void connectToServer(QString host, int port);
    Q_INVOKABLE void sendData(QVariantList msg);

signals:
    void connected();
    void error(QString msg);

private:
    QTcpSocket *socket;
};

#endif // CLIENT_H
