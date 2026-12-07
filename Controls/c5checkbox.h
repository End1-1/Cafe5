#ifndef C5CHECKBOX_H
#define C5CHECKBOX_H

#include <QCheckBox>

class C5CheckBox : public QCheckBox
{
    Q_OBJECT

    Q_PROPERTY(int Tag READ getTag WRITE setTag)
    Q_PROPERTY(QString Field READ getField WRITE setField)

public:
    C5CheckBox(QWidget *parent = nullptr);

    ~C5CheckBox();

    int getTag();

    void setTag(int tag);

    QString getField() const;

    void setField(const QString &field);

private:
    int fTag;
    QString fField;
};

C5CheckBox *isCheckBox(QObject *o);

#endif // C5CHECKBOX_H
