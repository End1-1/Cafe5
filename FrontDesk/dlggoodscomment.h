#pragma once

#include <QDialog>

class C5User;

namespace Ui
{
class DlgGoodsComment;
}

class DlgGoodsComment : public QDialog
{
    Q_OBJECT

public:
    explicit DlgGoodsComment(C5User *user, int id, QWidget *parent = nullptr);
    ~DlgGoodsComment() override;

    int recordId() const { return mId; }

private slots:
    void loadData();
    void trySave();
    void tryDelete();

private:
    Ui::DlgGoodsComment *ui = nullptr;
    C5User *mUser = nullptr;
    int mId = 0;
};
