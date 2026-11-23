#pragma once

#include "rabstracteditorreport.h"

#include <QJsonObject>

class RSalary : public RAbstractEditorReport
{
    Q_OBJECT
public:
    RSalary(const QString &title, QIcon icon, const QString &editorName);

private:
    void showSalaryContextMenu(const QPoint &pos);
    bool selectedSalaryRow(int *staffId, QString *name, double *debt) const;
    void issueSalary(int staffId, const QString &name, double debt);
    void showAccrualHistory(int staffId, const QString &name);
    void sendPay(QJsonObject params);
};
