#include "rtotalreviewreport.h"
#include "rcashmovement.h"
#include "rconsumedgoods.h"
#include "rsalary.h"
#include "rsolditemsreport.h"
#include "rstoredocumentsreport.h"
#include "ui_rabstracteditorreport.h"
#include <QJsonDocument>
#include "c5config.h"
#include "c5mainwindow.h"

namespace {

void openDrillDownReport(C5User *user,
                         const QString &editorName,
                         const QString &title,
                         const QIcon &icon,
                         const QJsonArray &filterValues)
{
    if(editorName == QLatin1String("form_consumed_goods")) {
        auto *shell = new RConsumedGoods(user, title, icon);
        __mainWindow->addWidget(shell);
        shell->openOnlyConsumedWithFilter(filterValues);
        return;
    }

    const QString key = QStringLiteral("filter_values_") + editorName;
    const QString prevFilter = __c5config.getRegValue(key, QString()).toString();
    __c5config.setRegValue(key, QJsonDocument(filterValues).toJson(QJsonDocument::Compact));

    RAbstractEditorReport *report = nullptr;
    if(editorName == QLatin1String("form_revenue")) {
        report = new RCashMovement(title, icon, editorName);
    } else if(editorName == QLatin1String("form_sold_items")) {
        report = new RSoldItemsReport(title, icon, editorName);
    } else if(editorName == QLatin1String("form_salary")) {
        report = new RSalary(title, icon, editorName);
    } else if(editorName == QLatin1String("form_store_documents")) {
        report = new RStoreDocumentsReport(title, icon, editorName);
    } else {
        report = new RAbstractEditorReport(title, icon, editorName);
    }

    report->overrideFilterValues(filterValues);
    __c5config.setRegValue(key, prevFilter);
    __mainWindow->addWidget(report);
}

} // namespace

RTotalReviewReport::RTotalReviewReport(const QString &title, QIcon icon, const QString &editorName)
    : RAbstractEditorReport(title, icon, editorName)
{
    connect(ui->tblTotal, &QTableWidget::cellDoubleClicked,
            this, &RTotalReviewReport::onTotalCellDoubleClicked);
}

void RTotalReviewReport::on_tbl_doubleClicked(const QModelIndex &index)
{
    if(!index.isValid()) {
        return;
    }

    const QString date = index.siblingAtColumn(0).data(Qt::DisplayRole).toString().trimmed();
    if(date.isEmpty()) {
        return;
    }

    openColumnDrillDown(index.column(), date, date);
}

void RTotalReviewReport::onTotalCellDoubleClicked(int row, int column)
{
    Q_UNUSED(row);

    const QString date1 = filterObject(QStringLiteral("date1")).value(QStringLiteral("date1")).toString().trimmed();
    const QString date2 = filterObject(QStringLiteral("date2")).value(QStringLiteral("date2")).toString().trimmed();
    if(date1.isEmpty() || date2.isEmpty()) {
        return;
    }

    openColumnDrillDown(column, date1, date2);
}

void RTotalReviewReport::openColumnDrillDown(int column, const QString &date1, const QString &date2)
{
    if(column <= 0) {
        return;
    }

    const int colCost = reportColumnFromEnd(-5);
    const int colSalary = reportColumnFromEnd(-4);
    const int colProcurement = reportColumnFromEnd(-3);
    const int colOther = reportColumnFromEnd(-2);
    const int colProfit = reportColumnFromEnd(-1);

    QString editorName;
    QString title;
    QJsonArray filterValues;

    // Same journals as WDashboard::createForm — only dates/filters are pre-filled.
    if(column == 1 || (column > 1 && column < colCost)) {
        editorName = QStringLiteral("form_cashsessions");
        title = tr("Sales by receipts");
        filterValues = QJsonArray{
            QJsonObject{{QStringLiteral("datemode"), 1}},
            QJsonObject{{QStringLiteral("date1"), date1}},
            QJsonObject{{QStringLiteral("date2"), date2}}
        };
    } else if(column == colCost) {
        editorName = QStringLiteral("form_consumed_goods");
        title = tr("Consumed goods");
        filterValues = QJsonArray{
            QJsonObject{{QStringLiteral("summarize"), 2}},
            QJsonObject{{QStringLiteral("date1"), date1}},
            QJsonObject{{QStringLiteral("date2"), date2}}
        };
    } else if(column == colSalary) {
        editorName = QStringLiteral("form_salary");
        title = tr("Salary");
        filterValues = QJsonArray{
            QJsonObject{{QStringLiteral("viewmode"), 3}},
            QJsonObject{{QStringLiteral("date1"), date1}},
            QJsonObject{{QStringLiteral("date2"), date2}},
            QJsonObject{{QStringLiteral("show_inactive"), 1}}
        };
    } else if(column == colProcurement) {
        editorName = QStringLiteral("form_store_documents");
        title = tr("Store documents");
        filterValues = QJsonArray{
            QJsonObject{{QStringLiteral("date1"), date1}},
            QJsonObject{{QStringLiteral("date2"), date2}},
            QJsonObject{{QStringLiteral("type_id"), 1}},
            QJsonObject{{QStringLiteral("status_id"), 1}}
        };
    } else if(column == colOther) {
        editorName = QStringLiteral("form_revenue");
        title = tr("Revenue");
        filterValues = QJsonArray{
            QJsonObject{{QStringLiteral("viewmode"), 2}},
            QJsonObject{{QStringLiteral("date1"), date1}},
            QJsonObject{{QStringLiteral("date2"), date2}},
            QJsonObject{{QStringLiteral("currency"), 1}},
            QJsonObject{{QStringLiteral("other_expenses"), 1}}
        };
    } else if(column == colProfit) {
        return;
    } else {
        return;
    }

    openDrillDownReport(mUser, editorName, title, fIcon, filterValues);
}
