#pragma once

#include <QDialog>
#include <QJsonArray>
#include <QJsonObject>
#include <QString>

class C5User;

namespace Ui
{
class DlgSoldItemCorrectCogs;
}

class DlgSoldItemCorrectCogs : public QDialog
{
    Q_OBJECT

public:
    explicit DlgSoldItemCorrectCogs(C5User *user,
                                    const QString &date1,
                                    const QString &date2,
                                    int groupId,
                                    int fiscalReceipt,
                                    int viewMode,
                                    int goodsId = 0,
                                    const QString &goodsName = QString(),
                                    QWidget *parent = nullptr);
    ~DlgSoldItemCorrectCogs() override;

    bool applied() const { return mApplied; }

private slots:
    void onApply();

private:
    void loadPreview();
    void fillTable();
    void refreshSummary();
    QJsonObject baseParams() const;
    bool syncQuery(const QString &route, const QJsonObject &params, QJsonObject &response, QString &error);

    Ui::DlgSoldItemCorrectCogs *ui = nullptr;
    C5User *mUser = nullptr;
    QString mDate1;
    QString mDate2;
    int mGroupId = 0;
    int mFiscalReceipt = 0;
    int mViewMode = 1;
    int mGoodsId = 0;
    QString mGoodsName;
    bool mApplied = false;
    QJsonArray mPlanRows;
};
