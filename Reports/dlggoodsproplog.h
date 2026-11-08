#ifndef DLGGOODSPROPLOG_H
#define DLGGOODSPROPLOG_H

#include <QDialog>
#include <QJsonArray>

namespace Ui {
class DlgGoodsPropLog;
}

class DlgGoodsPropLog : public QDialog
{
    Q_OBJECT

public:
    explicit DlgGoodsPropLog(QWidget *parent = nullptr);
    ~DlgGoodsPropLog() override;

    void setRows(const QJsonArray &rows);
    int selectedId() const;

private slots:
    void tryRollback();

private:
    QString fieldTitle(const QString &key) const;

    Ui::DlgGoodsPropLog *ui;
    int mSelectedId = 0;
};

#endif
