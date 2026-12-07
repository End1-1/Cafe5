#include "dlgqrmenuphoto.h"
#include "ui_dlgqrmenuphoto.h"
#include "c5message.h"
#include "c5user.h"
#include "ninterface.h"
#include <QFileDialog>
#include <QDialog>
#include <QBuffer>
#include <QImage>
#include <QPixmap>

DlgQrMenuPhoto::DlgQrMenuPhoto(C5User *user, int qrId, const QString &title, QWidget *parent)
    : C5Dialog(user, parent)
    , ui(new Ui::DlgQrMenuPhoto)
    , mUser(user)
    , mQrId(qrId)
{
    ui->setupUi(this);
    ui->lbTitle->setText(title.isEmpty() ? tr("QR photo") : title);
    setEmpty();
    reloadImage();
}

DlgQrMenuPhoto::~DlgQrMenuPhoto()
{
    delete ui;
}

bool DlgQrMenuPhoto::edit(C5User *user, int qrId, const QString &title, QWidget *parent)
{
    if (!user || qrId <= 0) {
        return false;
    }
    DlgQrMenuPhoto dlg(user, qrId, title, parent);
    dlg.exec();
    return dlg.changed();
}

void DlgQrMenuPhoto::setEmpty()
{
    ui->lbImage->setPixmap(QPixmap());
    ui->lbImage->setText(tr("No photo"));
}

void DlgQrMenuPhoto::setImageBytes(const QByteArray &bytes)
{
    QPixmap pm;
    if (!pm.loadFromData(bytes) || pm.isNull()) {
        setEmpty();
        return;
    }
    const int maxW = qMax(280, ui->scrollArea->width() - 40);
    const int maxH = qMax(360, ui->scrollArea->height() - 40);
    ui->lbImage->setPixmap(pm.scaled(maxW, maxH, Qt::KeepAspectRatio, Qt::SmoothTransformation));
    ui->lbImage->setText(QString());
}

void DlgQrMenuPhoto::reloadImage()
{
    if (!mUser || mQrId <= 0) {
        setEmpty();
        return;
    }
    ui->lbImage->setText(tr("Loading…"));
    ui->lbImage->setPixmap(QPixmap());
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/image"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("id"), mQrId},
                        {QStringLiteral("full"), 1}},
                       [this](const QJsonObject &jo) {
        if (jo.value(QStringLiteral("has_image")).toInt() != 1) {
            setEmpty();
            return;
        }
        const QByteArray bytes = QByteArray::fromBase64(
            jo.value(QStringLiteral("image_base64")).toString().toLatin1());
        if (bytes.isEmpty()) {
            setEmpty();
            return;
        }
        setImageBytes(bytes);
    });
}

void DlgQrMenuPhoto::on_btnSet_clicked()
{
    const QString fn = QFileDialog::getOpenFileName(
        this, tr("Image"), QString(),
        tr("Images (*.jpg *.jpeg *.png *.bmp *.webp)"));
    if (fn.isEmpty()) {
        return;
    }
    QImage img(fn);
    if (img.isNull()) {
        C5Message::error(tr("Could not load image"));
        return;
    }
    constexpr int kMaxEdge = 1600;
    if (img.width() > kMaxEdge || img.height() > kMaxEdge) {
        img = img.scaled(kMaxEdge, kMaxEdge, Qt::KeepAspectRatio, Qt::SmoothTransformation);
    }
    QByteArray ba;
    QBuffer buf(&ba);
    buf.open(QIODevice::WriteOnly);
    if (!img.save(&buf, "JPG", 85) || ba.isEmpty()) {
        C5Message::error(tr("Could not encode image"));
        return;
    }
    const QString b64 = QString::fromLatin1(ba.toBase64());
    ui->btnSet->setEnabled(false);
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/upload"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("id"), mQrId},
                        {QStringLiteral("image_base64"), b64}},
                       [this, ba](const QJsonObject &) {
        ui->btnSet->setEnabled(true);
        mChanged = true;
        setImageBytes(ba);
    }, 120000);
}

void DlgQrMenuPhoto::on_btnClear_clicked()
{
    if (C5Message::question(tr("Remove photo?")) != QDialog::Accepted) {
        return;
    }
    ui->btnClear->setEnabled(false);
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/clear-image"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("id"), mQrId}},
                       [this](const QJsonObject &) {
        ui->btnClear->setEnabled(true);
        mChanged = true;
        setEmpty();
    });
}

void DlgQrMenuPhoto::on_btnClose_clicked()
{
    accept();
}
