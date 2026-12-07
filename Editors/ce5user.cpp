#include "ce5user.h"
#include "ui_ce5user.h"
#include "c5cache.h"
#include "ce5usergroup.h"
#include "c5message.h"
#include "c5database.h"
#include <QDate>
#include <QFileDialog>

CE5User::CE5User(QWidget *parent) :
    CE5Editor(parent),
    ui(new Ui::CE5User)
{
    ui->setupUi(this);
    ui->leState->setSelector(ui->leStateName, cache_users_states);
    ui->leGroup->setSelector(ui->leGroupName, cache_users_groups);
    ui->leConfig->setSelector(ui->leConfigName, cache_settings_names);
    ui->leTeamLead->setSelector(ui->leTeamLeadname, cache_users);
    ui->deBirthday->setDate(QDate());
    // Field column names must stay literal; QM used to translate them (hy/ru).
    ui->deBirthday->setField(QStringLiteral("f_birthday"));
    ui->leEmail->setProperty("Field", QStringLiteral("f_email"));
    ui->chShowOnLoginWindow->setField(QStringLiteral("f_login_window"));
}

CE5User::~CE5User()
{
    delete ui;
}

bool CE5User::checkData(QString &err)
{
    bool result = CE5Editor::checkData(err);
    C5Database db;
    db[":f_id"] = ui->leCode->text();
    db[":f_login"] = ui->leLogin->text();
    db.exec("select * from s_user where f_login=:f_login and length(f_login)>0 and f_id<>:f_id");

    if(db.nextRow()) {
        err += tr("Duplicate login name") + "\n";
        result = false;
    }

    return result;
}

bool CE5User::save(QString &err, QList<QMap<QString, QVariant> > &data)
{
    ui->deBirthday->setField(QStringLiteral("f_birthday"));
    ui->leEmail->setProperty("Field", QStringLiteral("f_email"));
    ui->chShowOnLoginWindow->setField(QStringLiteral("f_login_window"));
    if(!CE5Editor::save(err, data)) {
        return false;
    }

    const int userId = ui->leCode->getInteger();
    if(userId < 1) {
        return true;
    }

    const int loginWindow = ui->chShowOnLoginWindow->isChecked() ? 1 : 0;
    C5Database db;
    db[":f_login_window"] = loginWindow;
    db[":f_id"] = userId;
    if(!db.exec("update s_user set f_login_window=:f_login_window where f_id=:f_id")) {
        err = db.fLastError;
        return false;
    }

    if(!data.isEmpty()) {
        data[0][QStringLiteral("f_login_window")] = loginWindow;
    }
    return true;
}

void CE5User::clear()
{
    CE5Editor::clear();
    ui->chShowOnLoginWindow->setChecked(false);
}

void CE5User::on_btnNewGroup_clicked()
{
    CE5UserGroup *ep = new CE5UserGroup();
    C5Editor *e = C5Editor::createEditor(mUser, ep, 0);
    QList<QMap<QString, QVariant> > data;

    if(e->getResult(data)) {
        ui->leGroup->setValue(data.at(0)["f_id"].toString());
    }

    delete e;
}

void CE5User::on_btnLoadImage_clicked()
{
    if(ui->leCode->getInteger() == 0) {
        C5Message::error(tr("Save first"));
        return;
    }

    QString fn = QFileDialog::getOpenFileName(this, tr("Image"), "", "*.jpg;*.png;*.bmp");

    if(fn.isEmpty()) {
        return;
    }

    QPixmap pm;

    if(!pm.load(fn)) {
        C5Message::error(tr("Could not load image"));
        return;
    }

    qApp->processEvents();
    QFile f(fn);

    if(f.open(QIODevice::ReadOnly)) {
        C5Database db;
        db[":f_id"] = ui->leCode->getInteger();
        db.exec("delete from s_user_photo where f_id=:f_id");
        db[":f_id"] = ui->leCode->getInteger();
        db[":f_data"] = f.readAll();
        db.exec("insert into s_user_photo (f_id, f_data) values (:f_id, :f_data)");
        f.close();
        ui->lbPhoto->setPixmap(pm.scaled(ui->lbPhoto->size(), Qt::KeepAspectRatio));
    }
}

void CE5User::setId(int id)
{
    CE5Editor::setId(id);
    C5Database db;
    db[":f_id"] = ui->leCode->getInteger();
    db.exec("select f_login_window from s_user where f_id=:f_id");
    if(db.nextRow()) {
        ui->chShowOnLoginWindow->setChecked(db.getInt(QStringLiteral("f_login_window")) == 1);
    } else {
        ui->chShowOnLoginWindow->setChecked(false);
    }

    db[":f_id"] = ui->leCode->getInteger();
    db.exec("select * from s_user_photo where f_id=:f_id");
    QPixmap p;

    if(db.nextRow()) {
        if(p.loadFromData(db.getValue("f_data").toByteArray())) {
        } else {
            p = QPixmap(":/staff.png");
        }
    } else {
        p = QPixmap(":/staff.png");
    }

    ui->lbPhoto->setPixmap(p.scaled(ui->lbPhoto->size(), Qt::KeepAspectRatio, Qt::SmoothTransformation));
}

void CE5User::on_btnPin_clicked(bool checked)
{
}
