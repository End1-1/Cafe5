#include "dlggoodsproplog.h"
#include "ui_dlggoodsproplog.h"
#include "c5message.h"
#include <QJsonArray>
#include <QJsonObject>
#include <QTableWidgetItem>

DlgGoodsPropLog::DlgGoodsPropLog(QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgGoodsPropLog)
{
    ui->setupUi(this);
    ui->tbl->setColumnCount(5);
    ui->tbl->setHorizontalHeaderLabels({
        tr("Date"),
        tr("User"),
        tr("Goods"),
        tr("Properties"),
        tr("Status"),
    });
    ui->tbl->horizontalHeader()->setStretchLastSection(true);
    ui->tbl->setColumnWidth(2, 70);
    connect(ui->btnRollback, &QPushButton::clicked, this, &DlgGoodsPropLog::tryRollback);
    connect(ui->btnClose, &QPushButton::clicked, this, &QDialog::reject);
}

DlgGoodsPropLog::~DlgGoodsPropLog()
{
    delete ui;
}

void DlgGoodsPropLog::setRows(const QJsonArray &rows)
{
    ui->tbl->setRowCount(rows.size());
    for (int i = 0; i < rows.size(); ++i) {
        const QJsonObject row = rows.at(i).toObject();
        const bool rolled = row.value(QStringLiteral("f_rolled")).toInt() == 1;
        QStringList titles;
        const QJsonArray fields = row.value(QStringLiteral("f_fields")).toArray();
        for (const QJsonValue &field : fields) {
            titles.append(fieldTitle(field.toString()));
        }
        const QStringList cells = {
            row.value(QStringLiteral("f_date")).toString(),
            row.value(QStringLiteral("f_user_name")).toString(),
            QString::number(row.value(QStringLiteral("f_count")).toInt()),
            titles.join(QStringLiteral(", ")),
            rolled ? tr("Rolled back") : tr("Active"),
        };
        for (int c = 0; c < cells.size(); ++c) {
            auto *item = new QTableWidgetItem(cells.at(c));
            if (c == 0) {
                item->setData(Qt::UserRole, row.value(QStringLiteral("f_id")).toInt());
                item->setData(Qt::UserRole + 1, rolled);
            }
            if (rolled) {
                item->setForeground(Qt::gray);
            }
            ui->tbl->setItem(i, c, item);
        }
    }
    ui->tbl->resizeColumnsToContents();
}

int DlgGoodsPropLog::selectedId() const
{
    return mSelectedId;
}

void DlgGoodsPropLog::tryRollback()
{
    const int row = ui->tbl->currentRow();
    if (row < 0 || !ui->tbl->item(row, 0)) {
        C5Message::info(tr("Select an assignment"));
        return;
    }
    if (ui->tbl->item(row, 0)->data(Qt::UserRole + 1).toBool()) {
        C5Message::info(tr("This assignment is already rolled back"));
        return;
    }
    if (C5Message::question(tr("Roll back this assignment?")) != QDialog::Accepted) {
        return;
    }
    mSelectedId = ui->tbl->item(row, 0)->data(Qt::UserRole).toInt();
    accept();
}

QString DlgGoodsPropLog::fieldTitle(const QString &key) const
{
    if (key == QLatin1String("f_group")) {
        return tr("Group");
    }
    if (key == QLatin1String("f_unit")) {
        return tr("Unit");
    }
    if (key == QLatin1String("f_supplier")) {
        return tr("Partner");
    }
    if (key == QLatin1String("f_price1")) {
        return tr("Retail price");
    }
    if (key == QLatin1String("f_price2")) {
        return tr("Wholesale price");
    }
    if (key == QLatin1String("f_price1disc")) {
        return tr("Retail discounted");
    }
    if (key == QLatin1String("f_price2disc")) {
        return tr("Wholesale discounted");
    }
    return key;
}
