import QtQuick 2.12
import QtQuick.Controls 1.4
import QtQuick.Controls.Styles 1.4
import QtQml 2.3
import QtQuick.Dialogs 1.3


ApplicationWindow {
    visible: true
    width: 700
    height: 520
    title: "Dolat Product Manager"
    color: "#e6e2d3"

    Component.onCompleted:
        client.connectToServer("127.0.0.1",1234)

    property int selectedRow: -1

    ListModel { id: productModel }
    FileDialog {
        id: openDialog
        title: "Open Database"
        nameFilters: ["Database files (*.db *.sqlite)"]

        onAccepted: {
            var path = fileUrl.toString().replace("file:///", "")

            if (dbManager.openDatabase(path)) {
                loadFromDB()
            }
        }
    }
    Menu {
        id: deleteMenu

        MenuItem {
            text: "Delete Product"
            onTriggered: {
                if (selectedRow >= 0) {
                    productModel.remove(selectedRow)
                    selectedRow = -1

                    name.text = ""
                    vol.text = ""
                    market.text = ""
                    credit.text = ""


                    mystatus.text="Add"
                }
            }
        }
    }

    function loadFromDB() {
        productModel.clear()

        var data = dbManager.getProducts()

        for (var i = 0; i < data.length; i++)
            productModel.append(data[i])
        selectedRow=-1
    }



    Column {
        anchors.fill: parent
        spacing: 8
        padding: 10

        // INPUT ROW
        Row {
            spacing: 6
            width: parent.width-50

            TextField {
                id:name
                validator: RegExpValidator{ regExp: /^[A-Z]+$/ }
                focus: true
                width:parent.width/5
                placeholderText:"Product Name"
            }
            TextField {
                id:vol
                width:parent.width/5
                placeholderText:"Volume"
                validator: IntValidator{}
            }
            TextField {
                id:market
                width:parent.width/5
                placeholderText:"Market Cap"
                validator: DoubleValidator{}
            }
            TextField {
                id:credit
                width:parent.width/5
                placeholderText:"Credit Rating"
                validator: DoubleValidator{}
            }

            Button {
                id:mystatus
                text: "Add"
                width:parent.width/5
                onClicked: {
                    if(mystatus.text==="Add")
                    {
                    if(name.text === "") return
                    if(vol.text === "") return
                    if(market.text === "") return
                    if(credit.text === "") return

                    productModel.append({
                        name: name.text,
                        volume: vol.text,
                        market: market.text,
                        credit: credit.text
                    })

                }

                else
                    {

                        productModel.set(selectedRow, {
                                       name: name.text,
                                       volume: vol.text,
                                       market: market.text,
                                       credit: credit.text
                                   })
                      selectedRow=-1
                        mystatus.text="Add"
                    }
                    name.text = ""
                    vol.text = ""
                    market.text = ""
                    credit.text = ""
            }
            }
        }

        // TABLE TAKES REMAINING SPACE
        TableView {
            id: table
            width: parent.width-20
            height: parent.height - 180
            model: productModel

            sortIndicatorVisible: true

            style: TableViewStyle {
                headerDelegate: Rectangle {
                    height: 45
                    color: "#d8d8d8"
                    border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: styleData.value
                        font.pixelSize: 10
                        font.bold: true
                    }
                }
                rowDelegate: Rectangle {
                    height:30
                    color: styleData.row % 2 === 0 ? "#f4f4f4" : "white"
                }
            }

            itemDelegate: Rectangle {
                implicitHeight: 80
                border.width: 1
                border.color: "#444444"
                color: styleData.row === selectedRow ? "#c6dcff" :
                       (styleData.row % 2 === 0 ? "#f4f4f4" : "white")

                Text {
                    anchors.centerIn: parent
                    text: styleData.value
                    font.pixelSize: 10
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (selectedRow === styleData.row) {
                            selectedRow = -1
                            name.text = ""
                            vol.text = ""
                            market.text = ""
                            credit.text = ""
                        } else {
                            selectedRow = styleData.row
                            var p = productModel.get(styleData.row)
                            name.text = p.name
                            vol.text = p.volume
                            market.text = p.market
                            credit.text = p.credit
                            mystatus.text="Update"
                        }
                    }
                    onDoubleClicked: {
                           selectedRow = styleData.row
                           deleteMenu.popup()
                       }
                }
            }

            TableViewColumn { role: "name"; title: "Product Name"; width: table.width/4 }
            TableViewColumn { role: "volume"; title: "Volume"; width: table.width/4 }
            TableViewColumn { role: "market"; title: "Market Capital"; width: table.width/4 }
            TableViewColumn { role: "credit"; title: "Credit Rating"; width: table.width/4 }

            onSortIndicatorOrderChanged: {

                var role = ""

                if (sortIndicatorColumn === 0) role = "name"
                else if (sortIndicatorColumn === 1) role = "volume"
                else if (sortIndicatorColumn === 2) role = "market"
                else if (sortIndicatorColumn === 3) role = "credit"

                sortProductModel(role, sortIndicatorOrder)
            }
            onSortIndicatorColumnChanged: {

                    var role = ""

                    if (sortIndicatorColumn === 0) role = "name"
                    else if (sortIndicatorColumn === 1) role = "volume"
                    else if (sortIndicatorColumn === 2) role = "market"
                    else if (sortIndicatorColumn === 3) role = "credit"

                    sortProductModel(role, sortIndicatorOrder)
                }


        }

        // PUSH BUTTONS TO RIGHT
        Row {
            spacing: 10
            anchors.right: parent.right
            anchors.rightMargin: 10

            Button {
                id: myopen
                text: "Open"
                onClicked: openDialog.open()

            }
            Button {
                id: mysend;
                text: "Send"

                onClicked: {


                        var tableData = dbManager.getProducts()
                        client.sendData(tableData)
                    }
            }
            Button {
                id: mysave
                text: "Save"
                onClicked: {
                   dbManager.init();
                    dbManager.clearTable();
                for (var i = 0; i < productModel.count; i++) {
                            var p = productModel.get(i)

                            dbManager.addProduct(
                                        p.name,
                                        p.volume,
                                        p.market,
                                        p.credit)
                        }

                        console.log("Saved to database")
                }
            }

            Button{
                id:myclose
                text: "Close"
                onClicked: {
                       dbManager.closeDatabase()
                       productModel.clear()
                       selectedRow = -1
                       console.log("Database closed")
                   }
            }
        }
    }

    function sortProductModel(role, order) {

        var temp = []

        for (var i = 0; i < productModel.count; i++) {
                var r = productModel.get(i)

                temp.push({
                    name: r.name,
                    volume: r.volume,
                    market: r.market,
                    credit: r.credit
                })
            }

        temp.sort(function(a,b) {

            var x = a[role]
            var y = b[role]

            // decide sorting type based on column
            if (role === "name") {
                x = x.toString().toLowerCase()
                y = y.toString().toLowerCase()
            }
            else if (role === "volume") {
                x = parseInt(x)
                y = parseInt(y)
            }
            else if (role === "market" || role === "credit") {
                x = parseFloat(x)
                y = parseFloat(y)
            }

            if (order === Qt.AscendingOrder)
                return x > y ? 1 : -1
            else
                return x < y ? 1 : -1
        })

        productModel.clear()

        for ( i = 0; i < temp.length; i++)
            productModel.append(temp[i])
    }


}
