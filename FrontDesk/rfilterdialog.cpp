#include "rfilterdialog.h"
#include <QCheckBox>
#include <QComboBox>
#include <QIntValidator>
#include <QJsonObject>
#include <QLabel>
#include <QRegularExpression>
#include <QShowEvent>
#include <QToolButton>
#include "c5codenameselector.h"
#include "c5codenameselectorfunctions.h"
#include "c5config.h"
#include "c5dateedit.h"
#include "c5lineedit.h"
#include "format_date.h"
#include "ui_rfilterdialog.h"

RFilterDialog::RFilterDialog(C5User *user)
    : C5Dialog(user),
      ui(new Ui::RFilterDialog)
{
    ui->setupUi(this);
}

RFilterDialog::~RFilterDialog()
{
    delete ui;
}

QVariant RFilterDialog::valueByName(const QString &name) const
{
    for (auto *w : findChildren<QWidget*>()) {
        if(!w->property("name").isValid()) {
            continue;
        }

        if(w->property("name").toString() != name) {
            continue;
        }

        if(auto *ed = qobject_cast<C5DateEdit *>(w)) {
            return ed->date().toString(FORMAT_DATE_TO_STR_MYSQL);
        }

        if(auto *en = qobject_cast<C5LineEdit *>(w)) {
            return en->getInteger();
        }

        if(auto *kv = qobject_cast<C5CodeNameSelector *>(w)) {
            return kv->value();
        }

        if(auto *cb = qobject_cast<QComboBox *>(w)) {
            return cb->currentData().toInt();
        }

        if(auto *ch = qobject_cast<QCheckBox *>(w)) {
            return ch->isChecked() ? 1 : 0;
        }
    }

    return {};
}

bool RFilterDialog::datesPinned(const QString &pinKey)
{
    if(pinKey.isEmpty()) {
        return true;
    }

    return __c5config.getRegValue(QStringLiteral("rfilter_pin_dates_") + pinKey, false).toBool();
}

void RFilterDialog::setDatesPinned(const QString &pinKey, bool pinned)
{
    if(pinKey.isEmpty()) {
        return;
    }

    __c5config.setRegValue(QStringLiteral("rfilter_pin_dates_") + pinKey, pinned);
}

void RFilterDialog::resetDatesToToday(QJsonArray &values)
{
    static const QRegularExpression reDate(QStringLiteral("^\\d{4}-\\d{2}-\\d{2}$"));
    const QString today = QDate::currentDate().toString(FORMAT_DATE_TO_STR_MYSQL);

    for(int i = 0; i < values.size(); i++) {
        QJsonObject obj = values.at(i).toObject();
        bool changed = false;

        for(auto it = obj.begin(); it != obj.end(); ++it) {
            if(it.value().isString() && reDate.match(it.value().toString()).hasMatch()) {
                it.value() = today;
                changed = true;
            }
        }

        if(changed) {
            values.replace(i, obj);
        }
    }
}

void RFilterDialog::setPinButtonsChecked(bool pinned)
{
    for(QToolButton *btn : std::as_const(mPinButtons)) {
        const QSignalBlocker blocker(btn);
        btn->setChecked(pinned);
        btn->setToolTip(pinned
                        ? tr("Dates are pinned: the last selected dates are restored when the report opens")
                        : tr("Dates are not pinned: the report opens with today's date"));
    }
}

void RFilterDialog::buildWidget(const QString &settingsPrefix, const QJsonArray &ja,
                                const QString &pinKey, const QJsonArray &currentValues)
{
    mSettingsPrefix = settingsPrefix;
    mPinKey = pinKey;
    const bool pinned = datesPinned(mPinKey);
    int row = 0;

    auto currentValue = [&currentValues](const QString & name) -> QJsonValue {
        for(int ci = 0; ci < currentValues.size(); ci++) {
            const QJsonObject obj = currentValues.at(ci).toObject();

            if(obj.contains(name)) {
                return obj.value(name);
            }
        }

        return QJsonValue();
    };

    for(int i = 0; i < ja.size(); i++) {
        auto const &jo = ja.at(i).toObject();

        if(jo.value("type").toString() == "date") {
            const QString name = jo.value("name").toString();
            ui->gl->addWidget(new QLabel(jo.value("label").toString()), row, 0);
            auto  *ed = new C5DateEdit();
            QDate defaultDate = QDate::fromString(currentValue(name).toString(), FORMAT_DATE_TO_STR_MYSQL);

            if(!defaultDate.isValid()) {
                defaultDate = pinned
                              ? __c5config.getRegValue(QString("rfilter_%1_%2").arg(mSettingsPrefix, name), QDate::currentDate()).toDate()
                              : QDate::currentDate();
            }

            ed->setDate(defaultDate);
            ui->gl->addWidget(ed, row, 1, 1, 2);
            ed->setProperty("name", name);

            if(!mPinKey.isEmpty()) {
                auto *btnPin = new QToolButton();
                btnPin->setIcon(QIcon(QStringLiteral(":/pushpin.png")));
                btnPin->setCheckable(true);
                btnPin->setAutoRaise(true);
                connect(btnPin, &QToolButton::toggled, this, [this](bool checked) {
                    setDatesPinned(mPinKey, checked);
                    setPinButtonsChecked(checked);
                });
                mPinButtons.append(btnPin);
                ui->gl->addWidget(btnPin, row, 3);
            }
        }

        if(jo.value("type").toString() == "number") {
            ui->gl->addWidget(new QLabel(jo.value("label").toString()), row, 0);
            auto *en = new C5LineEdit();
            en->setValidator(new QIntValidator());
            en->setProperty("name", jo.value("name").toString());
            int defaultNumber = __c5config.getRegValue(QString("rfilter_%1_%2").arg(mSettingsPrefix, jo.value("name").toString()), 0).toInt();

            if(defaultNumber > 0) {
                en->setInteger(defaultNumber);
            }

            ui->gl->addWidget(en, row, 1);
        }

        if (jo.value("type").toString() == "keyvalue") {
            auto *cn = new C5CodeNameSelector();
            cn->setProperty("name", jo.value("name").toString());
            cn->setSelectorName(jo.value("label").toString());
            if (jo.value("function").toString() == "store") {
                cn->selectorCallback = storeItemSelector;
            } else if (jo.value("function").toString() == "store_doc_status") {
                cn->selectorCallback = storeDocStatusItemSelector;
            } else if (jo.value("function").toString() == "store_doc_type") {
                cn->selectorCallback = storeDocTypeItemSelector;
            } else if (jo.value("function").toString() == "partner") {
                cn->selectorCallback = partnerItemSelector;
            } else if (jo.value("function").toString() == "partner_supplier") {
                cn->selectorCallback = partnerSupplierItemSelector;
            } else if (jo.value("function").toString() == "partner_customer") {
                cn->selectorCallback = partnerCustomerItemSelector;
            } else if (jo.value("function").toString() == "goods") {
                cn->selectorCallback = goodsItemSelector;
            } else if (jo.value("function").toString() == "goods_group") {
                cn->selectorCallback = goodsGroupSelector;
            } else if (jo.value("function").toString() == "currency") {
                cn->selectorCallback = currencyItemSelector;
            } else if (jo.value("function").toString() == "cashbox") {
                cn->selectorCallback = cashboxItemSelector;
            } else if (jo.value("function").toString() == "employee") {
                cn->selectorCallback = employeeItemSelector;
            } else if (jo.value("function").toString() == "employee_group") {
                cn->selectorCallback = employeeGroupItemSelector;
            }
            const QString regKey = QString("rfilter_%1_%2").arg(mSettingsPrefix, jo.value("name").toString());
            const QVariant stored = __c5config.getRegValue(regKey);
            if (stored.isValid() && stored.toInt() > 0) {
                const QString storedName = __c5config.getRegValue(regKey + QStringLiteral("_name")).toString();
                cn->setCodeAndName(stored.toInt(), storedName);
            }
            ui->gl->addWidget(cn, row, 0, 1, 3);
        }

        if (jo.value("type").toString() == "combobox") {
            QJsonArray jv = jo.value("values").toArray();
            ui->gl->addWidget(new QLabel(jo.value("label").toString()), row, 0);
            auto *cb = new QComboBox();
            cb->setProperty("name", jo.value("name").toString());

            for (int ji = 0; ji < jv.size(); ji++) {
                const QJsonObject &jvv = jv.at(ji).toObject();
                cb->addItem(jvv.value("label").toString(), jvv.value("value").toInt());
            }

            const int defaultValue = jo.value("default").toInt();
            const int savedValue = __c5config.getRegValue(
                QString("rfilter_%1_%2").arg(mSettingsPrefix, jo.value("name").toString()),
                defaultValue).toInt();

            int idx = cb->findData(savedValue);
            if(idx < 0) {
                idx = cb->findData(defaultValue);
            }
            cb->setCurrentIndex(idx < 0 ? 0 : idx);

            ui->gl->addWidget(cb, row, 1);
        }

        if(jo.value("type").toString() == "checkbox") {
            const QString name = jo.value("name").toString();
            auto *ch = new QCheckBox(jo.value("label").toString());
            ch->setProperty("name", name);
            bool checked = false;
            const QJsonValue current = currentValue(name);
            if(!current.isUndefined() && !current.isNull()) {
                checked = current.toVariant().toInt() != 0;
            } else {
                checked = __c5config.getRegValue(
                              QString("rfilter_%1_%2").arg(mSettingsPrefix, name), 0).toInt() != 0;
            }
            ch->setChecked(checked);
            ui->gl->addWidget(ch, row, 0, 1, 3);
        }

        row++;
    }

    setPinButtonsChecked(pinned);
    ui->gl->setRowStretch(row, 1);
    ui->gl->setSpacing(6);
    ui->gl->setColumnMinimumWidth(0, 200);
    ui->gl->layout()->setContentsMargins(0, 0, 0, 0);
}

QJsonArray RFilterDialog::filterValues()
{
    QList<QWidget*> result;
    QJsonArray jfilter;
    auto addparam = [&jfilter](const QString & name, const QJsonValue & value) {
        QJsonObject jo;
        jo[name] = value;
        jfilter.append(jo);
    };

    for(auto *w : findChildren<QWidget*>()) {
        if(w->property("name").isValid()) {
            auto *ed = qobject_cast<C5DateEdit*>(w);

            if(ed) {
                addparam(w->property("name").toString(), ed->date().toString(FORMAT_DATE_TO_STR_MYSQL));
                __c5config.setRegValue(QString("rfilter_%1_%2").arg(mSettingsPrefix, w->property("name").toString()), ed->date());
                continue;
            }

            auto *en = qobject_cast<C5LineEdit*>(w);

            if(en) {
                addparam(w->property("name").toString(), en->getInteger());
                __c5config.setRegValue(QString("rfilter_%1_%2").arg(mSettingsPrefix, w->property("name").toString()), en->getInteger());
                continue;
            }

            auto *kv = qobject_cast<C5CodeNameSelector *>(w);
            if (kv) {
                const int code = kv->value();
                const QString nm = kv->name().trimmed();
                // Пустой селектор: code=0 и пустое имя — не слать на сервер (иначе type_id=0 и т.д.)
                if (code > 0 || !nm.isEmpty()) {
                    addparam(w->property("name").toString(), code);
                    __c5config.setRegValue(QString("rfilter_%1_%2").arg(mSettingsPrefix, w->property("name").toString()), code);
                    __c5config.setRegValue(QString("rfilter_%1_%2_name").arg(mSettingsPrefix, w->property("name").toString()), kv->name());
                } else {
                    __c5config.setRegValue(QString("rfilter_%1_%2").arg(mSettingsPrefix, w->property("name").toString()), QVariant());
                    __c5config.setRegValue(QString("rfilter_%1_%2_name").arg(mSettingsPrefix, w->property("name").toString()), QString());
                }
                continue;
            }

            auto *cb = qobject_cast<QComboBox *>(w);
            if (cb) {
                addparam(w->property("name").toString(), cb->currentData().toInt());
                __c5config.setRegValue(QString("rfilter_%1_%2").arg(mSettingsPrefix, w->property("name").toString()),
                                        cb->currentData().toInt());
                __c5config.setRegValue(QString("rfilter_%1_%2_name").arg(mSettingsPrefix, w->property("name").toString()),
                                        cb->currentText());
                continue;
            }

            auto *ch = qobject_cast<QCheckBox *>(w);
            if(ch) {
                const int checked = ch->isChecked() ? 1 : 0;
                addparam(w->property("name").toString(), checked);
                __c5config.setRegValue(QString("rfilter_%1_%2").arg(mSettingsPrefix, w->property("name").toString()),
                                        checked);
                continue;
            }
        }
    }

    return jfilter;
}

void RFilterDialog::showEvent(QShowEvent *e)
{
    adjustSize();
    C5Dialog::showEvent(e);
}

void RFilterDialog::on_btnCancel_clicked()
{
    reject();
}

void RFilterDialog::on_btnApply_clicked()
{
    accept();
}
