@isTest
private class Test_SystemMessage {
static testMethod void myUnitTest() {
SystemMessage.messageError('ciao');
        SystemMessage.messageInfo('ciao');
        SystemMessage.messageInfo('ciao','ciao');
        SystemMessage.messageWarning('ciao');
        WrongArgumentException e = new WrongArgumentException ();
        SystemMessage.controllerError('pippo', e);
solution acc = new solution();
Database.SaveResult sr = Database.insert(acc,false);
Database.Error err = sr.getErrors()[0];
    SystemMessage.getWellFormedMessage(err);
        }
}