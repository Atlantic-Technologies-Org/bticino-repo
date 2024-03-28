/*
*   Author:			Michael Rigamonti
*   Creation date:	27-03-2019
*   Description:    Check emails form Outlook (From Salesforce For Outlook)
*   Test Class:     Test_ContentDocumentLinkTrigger
*/
trigger ContentDocumentLinkTrigger on ContentDocumentLink (before insert,after insert, after delete){
    //System.debug('BICS::ContentDocumentLinkTrigger::TriggerUtilities.isDisableForUser(): ' + TriggerUtilities.isDisableForUser());
    //if(TriggerUtilities.isDisableForUser()){return;}
    ContentDocumentLinkHandler cdlHandler = new ContentDocumentLinkHandler();
    if (Trigger.isInsert) {
        if(Trigger.isBefore){
            System.debug('BICS::ContentDocumentLinkTrigger::INSERT');
            cdlHandler.manageCaseAddFile(Trigger.new);
        }
        if(Trigger.isAfter){
            cdlHandler.checkMailFromOutlook(Trigger.newMap);
            cdlHandler.checkCreateAttachmentsForBCF(Trigger.new); 
        }


    }

}