#pragma once

#include "c5widget.h"
#include <QSet>

namespace Ui
{
class RGoodsReport;
}

class CR5Goods;
class RGoodsCommentsReport;

class RGoodsReport : public C5Widget
{
    Q_OBJECT

public:
    RGoodsReport(const QString &title, QIcon icon, const QString &editorName);

    ~RGoodsReport() override;

    QToolBar *toolBar() override;

    void hotKey(const QString &key) override;

    void postProcess() override;

    void filterByGroup(int groupId);

protected:
    void showEvent(QShowEvent *e) override;

private slots:
    void onTabChanged(int index);

private:
    void setupTabs();
    void propagateUserToReports();
    void ensureTabLoaded(int index);
    void syncToolbarFromActiveReport();

    C5Widget *activeChildWidget() const;

    Ui::RGoodsReport *ui = nullptr;
    CR5Goods *mGoodsReport = nullptr;
    RGoodsCommentsReport *mCommentsReport = nullptr;
    QSet<int> mLoadedTabIndexes;
};
