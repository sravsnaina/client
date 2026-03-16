#include "Client.h"
#include <QDebug>
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>

Client::Client(QObject *parent) : QObject(parent)
{
    socket = new QTcpSocket(this);
}

void Client::connectToServer(QString host, int port)
{
    socket->connectToHost(host, port);
}

void Client::sendData(QVariantList msg)
{
    QJsonArray arr;
   for (int i = 0; i < msg.size(); i++)
    {
        QVariantMap m=msg[i].toMap();
        QJsonObject obj= QJsonObject::fromVariantMap(m);
        arr.append(obj);
    }

    QJsonDocument doc(arr);
    socket->write(doc.toJson());

}
