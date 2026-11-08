#pragma once

#include "rabstractspecialwidget.h"
#include <QJsonArray>
#include <QJsonObject>
#include <QList>

class QCheckBox;
class QComboBox;
class QGridLayout;
class QLabel;
class QLineEdit;

class RWorkstationConfigWidget : public RAbstractSpecialWidget
{
    Q_OBJECT
public:
    explicit RWorkstationConfigWidget(QWidget *parent = nullptr);

    void setup(const QJsonObject &jdoc) override;

    void save() override;

    static RWorkstationConfigWidget *createForType(int type, QWidget *parent, C5User *user);

    void setEditorKey(const QString &key) { mEditorKey = key; }

    void addFormWidget(QWidget *widget);

protected:
    virtual void applyConfig(const QJsonObject &config) = 0;

    virtual QJsonObject collectConfig() const = 0;

    virtual void applyLookups(const QJsonObject &jdoc);

    void fillFiscalMachineCombo(QComboBox *combo, const QJsonArray &machines) const;

    void selectFiscalMachineCombo(QComboBox *combo, int id) const;

    int selectedFiscalMachineId(const QComboBox *combo) const;

    void mountPaymentMethods(QLineEdit *cashboxEdit, const QJsonArray &types);

    void mountPaymentMethods(QGridLayout *grid, QWidget *parent, const QJsonArray &types, int columns);

    void applyPaymentMethodChecks(const QJsonObject &config);

    QJsonArray checkedPaymentTypeIds() const;

    void setHeaderInfo(const QJsonObject &jdoc);

    int workstationId() const { return mId; }

    QString editorKey() const { return mEditorKey; }

private:
    int mId = 0;

    int mType = 0;

    QString mEditorKey = QStringLiteral("form_workstations");

    QLabel *mLbTitle = nullptr;

    QWidget *mPayHost = nullptr;

    QList<QCheckBox *> mPayChecks;
};
