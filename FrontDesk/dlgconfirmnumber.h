#pragma once

#include <QDialog>

namespace Ui
{
class DlgConfirmNumber;
}

class DlgConfirmNumber : public QDialog
{
    Q_OBJECT

public:
    explicit DlgConfirmNumber(const QString &title, const QString &message, QWidget *parent = nullptr);
    ~DlgConfirmNumber() override;

    /** Shows dialog with a random code; returns true only if the user typed it correctly. */
    static bool ask(QWidget *parent, const QString &title, const QString &message);

private slots:
    void tryAccept();

private:
    Ui::DlgConfirmNumber *ui = nullptr;
    QString mExpectedCode;
};
