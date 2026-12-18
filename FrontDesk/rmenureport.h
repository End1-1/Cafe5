#pragma once

#include "c5widget.h"
#include <QSet>

namespace Ui
{
class RMenuReport;
}

class RMenuReviewReport;
class RMenuNamesReport;

class RMenuReport : public C5Widget
{
    Q_OBJECT

public:
    RMenuReport(C5User *user, const QString &title, QIcon icon);

    ~RMenuReport() override;

    QToolBar *toolBar() override;

    void hotKey(const QString &key) override;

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

    Ui::RMenuReport *ui = nullptr;
    RMenuReviewReport *mMenuReview = nullptr;
    RMenuNamesReport *mMenuNames = nullptr;
    QSet<int> mLoadedTabIndexes;
};
