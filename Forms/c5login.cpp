#include "c5login.h"
#include "ui_c5login.h"
#include "ndataprovider.h"
#include "c5user.h"
#include "c5servername.h"
#include "fileversion.h"
#include "c5config.h"
#include "c5database.h"
#include "c5message.h"
#include "c5permissions.h"
#include "appwebsocket.h"
#include "c5officewidget.h"
#include "c5connectiondialog.h"
#include "c5registrysettings.h"
#include "c5uilanguage.h"
#include <QAction>
#include <QEvent>
#include <QIcon>
#include <QMenu>
#include <QPoint>
#include <QSettings>

C5Login::C5Login(C5User *user) :
    C5OfficeDialog(user),
    ui(new Ui::C5Login)
{
    ui->setupUi(this);
    ui->leVersion->setText(FileVersion::getVersionString(qApp->applicationFilePath()));
#ifndef QT_DEBUG
    ui->leVersion->setVisible(false);
    ui->btnCurrentVersion->setVisible(false);
#endif
    readServers();
    updateLangButton();
    adjustSize();
}

C5Login::~C5Login()
{
    delete ui;
}

void C5Login::changeEvent(QEvent *e)
{
    C5OfficeDialog::changeEvent(e);
    if(e->type() == QEvent::LanguageChange) {
        ui->retranslateUi(this);
        updateLangButton();
    }
}

void C5Login::updateLangButton()
{
    const QString lang = C5UiLanguage::current();
    ui->btnLang->setIcon(QIcon(C5UiLanguage::flagIcon(lang)));
    ui->btnLang->setToolTip(C5UiLanguage::displayName(lang));
}

void C5Login::on_btnCancel_clicked()
{
    reject();
}

void C5Login::on_btnOk_clicked()
{
    const QString username = ui->leUsername->currentText();
    const int dbIndex = ui->cbDatabases->currentIndex();

    if(username.trimmed().isEmpty() || dbIndex < 0 || dbIndex >= fServers.size()) {
        C5Message::error(tr("Incorrect login or password"));
        return;
    }

    if(!mUser) {
        mUser = new C5User();
        C5OfficeWidget::mUser = mUser;
    }

    NDataProvider::mFileVersion = ui->leVersion->text();
    mUser->authByUsernamePass(ui->leUsername->currentText(), ui->lePassword->text(), fHttp, [this](const QJsonObject & jo) {
        QJsonObject js;

        for(int i = 0; i < fServers.size(); i++) {
            js = fServers.at(i).toObject();
            js["lastusername"] = "";
            js["lastdb"] = "";
            fServers[i] = js;
        }

        QSettings s(_ORGANIZATION_, C5RegistrySettings::registryPath());
        s.setValue("lastdb", ui->cbDatabases->currentText());
        s.setValue("lastusername", ui->leUsername->currentText());
        s.setValue("lastversion", ui->leVersion->text());
        __c5config.fDBName = ui->cbDatabases->currentText();
        C5Database::fDbParams = {"", "", "", ""};
        js = fServers.at(ui->cbDatabases->currentIndex()).toObject();
        C5Database::fUrl = QString("%1://%2").arg(js["settings"].toString(),
                           js["database"].toString());
        __c5config.setValues(mUser->fSettings);
        __c5config.fMainJson = mUser->fConfig;
        // AppWebSocket::reconnect(C5ConnectionDialog::instance()->noneSecure ? "ws://" : "wss://" + __c5config.getRegValue("ss_server_address").toString() + "/ws", __c5config.getRegValue("ss_server_key").toString(), ui->leUser->text(), ui->lePin->text());
        AppWebSocket::reconnect(QString("%1://%2").arg(js.value("settings").toString() == "http" ? "ws" : "wss",
                                js.value("database").toString() + "/ws"),
                                QString("%1.%2").arg(js.value("key").toString(), js.value("db").toString()),
                                ui->leUsername->currentText(),
                                ui->lePassword->text());
        accept();
    });
}

void C5Login::on_cbDatabases_currentIndexChanged(int index)
{
    for(int i = 0; i < fServers.count(); i++) {
        QJsonObject js = fServers.at(i).toObject();
        js["current"] = i == index;
        fServers[i] = js;
    }

    const QJsonObject &js = fServers.at(index).toObject();
    NDataProvider::mHost = js["database"].toString();
    NDataProvider::mAppName = "officen";
    NDataProvider::mProtocol = js["settings"].toString();
    C5Config::fDBHost = js["settings"].toString();
    C5Config::fDBPath = js["database"].toString();
    C5Config::fDBUser = js["username"].toString();
    C5Config::fDBPassword = js["password"].toString();
    C5Config::fSettingsName = js["settings"].toString();
    C5Config::fLastUsername = js["lastusername"].toString();
    C5Config::fFullScreen = js["fullscreen"].toBool();
    C5Database::fDbParams = {"", "", "", ""};
    C5Database::fUrl = QString("%1://%2").arg(js["settings"].toString(), js["database"].toString());
    C5Database db(js);
    db[":f_key"] = cp_t1_login_to_manager;
    db.exec("select u.f_login from s_user u "
            "where u.f_state=1 and length(trim(u.f_login))>0 "
            "and (u.f_group=1 or u.f_group in ("
            "select f_group from s_user_access where f_key=:f_key and f_value='1')) "
            "order by u.f_login");
    ui->leUsername->clear();

    while(db.nextRow()) {
        ui->leUsername->addItem(db.getString(0));
    }

    ui->leUsername->setCurrentIndex(-1);

    if(js["lastusername"].toString().length() > 0) {
        ui->leUsername->setCurrentText(js["lastusername"].toString());
        ui->lePassword->setFocus();
    }
}

void C5Login::readServers()
{
    fServers = C5ServerName::mServers;
    ui->cbDatabases->clear();

    for(int i = 0; i < fServers.count(); i++) {
        const QJsonObject &js = fServers.at(i).toObject();
        ui->cbDatabases->addItem(js["name"].toString(), js["db"].toString());
    }

    QSettings s(_ORGANIZATION_, C5RegistrySettings::registryPath());
#ifdef QT_DEBUG

    if(s.value("lastversion").toString().isEmpty() == false) {
        ui->leVersion->setText(s.value("lastversion").toString());
    }

#endif
    int dbindex = ui->cbDatabases->findText(s.value("lastdb").toString());
    ui->cbDatabases->setCurrentIndex(dbindex);

    if(dbindex > -1) {
        ui->leUsername->setCurrentText(s.value("lastusername").toString());
        ui->lePassword->setFocus();
    }
}

void C5Login::on_btnConfig_clicked()
{
    C5ConnectionDialog::showSettings(this);
}

void C5Login::on_btnLang_clicked()
{
    const QString current = C5UiLanguage::current();
    QMenu menu(this);
    menu.setToolTipsVisible(true);

    auto *actAm = menu.addAction(QIcon(C5UiLanguage::flagIcon(C5UiLanguage::kAm)),
                                 C5UiLanguage::displayName(C5UiLanguage::kAm));
    actAm->setData(QString(C5UiLanguage::kAm));
    actAm->setCheckable(true);
    actAm->setChecked(current == QLatin1String(C5UiLanguage::kAm));

    auto *actRu = menu.addAction(QIcon(C5UiLanguage::flagIcon(C5UiLanguage::kRu)),
                                 C5UiLanguage::displayName(C5UiLanguage::kRu));
    actRu->setData(QString(C5UiLanguage::kRu));
    actRu->setCheckable(true);
    actRu->setChecked(current == QLatin1String(C5UiLanguage::kRu));

    QAction *chosen = menu.exec(ui->btnLang->mapToGlobal(QPoint(0, ui->btnLang->height())));
    if(!chosen) {
        return;
    }

    const QString lang = chosen->data().toString();
    if(lang == current) {
        return;
    }

    C5UiLanguage::apply(lang);
    updateLangButton();
}

void C5Login::on_btnCurrentVersion_clicked()
{
    ui->leVersion->setText(FileVersion::getVersionString(qApp->applicationFilePath()));
}
