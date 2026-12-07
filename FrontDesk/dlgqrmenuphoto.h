#pragma once

#include "c5dialog.h"

class C5User;

namespace Ui
{
class DlgQrMenuPhoto;
}

class DlgQrMenuPhoto : public C5Dialog
{
    Q_OBJECT

public:
    explicit DlgQrMenuPhoto(C5User *user, int qrId, const QString &title, QWidget *parent = nullptr);
    ~DlgQrMenuPhoto() override;

    bool changed() const { return mChanged; }

    static bool edit(C5User *user, int qrId, const QString &title, QWidget *parent = nullptr);

private slots:
    void on_btnSet_clicked();
    void on_btnClear_clicked();
    void on_btnClose_clicked();

private:
    void reloadImage();
    void setImageBytes(const QByteArray &bytes);
    void setEmpty();

    Ui::DlgQrMenuPhoto *ui = nullptr;
    C5User *mUser = nullptr;
    int mQrId = 0;
    bool mChanged = false;
};
