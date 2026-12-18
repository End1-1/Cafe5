#pragma once

#include <QDialog>

class C5User;

namespace Ui
{
class DlgMenuName;
}

class DlgMenuName : public QDialog
{
    Q_OBJECT

public:
    explicit DlgMenuName(C5User *user, int id, QWidget *parent = nullptr);
    ~DlgMenuName() override;

    int recordId() const { return mId; }

private slots:
    void loadData();
    void trySave();
    void tryDelete();

private:
    Ui::DlgMenuName *ui = nullptr;
    C5User *mUser = nullptr;
    int mId = 0;
};
