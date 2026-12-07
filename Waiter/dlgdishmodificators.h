#pragma once

#include "c5dialog.h"
#include <QJsonArray>
#include <QJsonObject>
#include <QHash>

class QCheckBox;
class QLabel;
class QVBoxLayout;

namespace Ui
{
class DlgDishModificators;
}

class DlgDishModificators : public C5Dialog
{
    Q_OBJECT

public:
    explicit DlgDishModificators(C5User *user, const QString &dishName,
                                 const QJsonArray &catalog, const QJsonArray &preselected,
                                 QWidget *parent = nullptr);
    ~DlgDishModificators() override;

    /** Returns selected modifiers as [{f_id, f_name, f_price}, ...]. */
    QJsonArray selectedModificators() const;

    static bool pick(C5User *user, const QString &dishName,
                     const QJsonArray &catalog, const QJsonArray &preselected,
                     QJsonArray &outSelected, QWidget *parent = nullptr);

private slots:
    void on_btnOk_clicked();
    void on_btnCancel_clicked();
    void onOptionToggled();

private:
    Ui::DlgDishModificators *ui;
    QJsonArray mCatalog;
    QHash<int, QCheckBox *> mChecks;
    QLabel *mLbExtra = nullptr;

    void rebuildList(const QJsonArray &preselected);
    bool requiredSatisfied() const;
    double selectedExtra() const;
    void updateOkState();
};
