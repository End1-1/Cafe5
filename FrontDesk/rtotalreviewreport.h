#ifndef RTOTALREVIEWREPORT_H
#define RTOTALREVIEWREPORT_H

#include "rabstracteditorreport.h"

class RTotalReviewReport : public RAbstractEditorReport
{
    Q_OBJECT
public:
    RTotalReviewReport(const QString &title, QIcon icon, const QString &editorName);

protected slots:
    virtual void on_tbl_doubleClicked(const QModelIndex &index) override;

private:
    void onTotalCellDoubleClicked(int row, int column);

    void openColumnDrillDown(int column, const QString &date1, const QString &date2);
};

#endif // RTOTALREVIEWREPORT_H
