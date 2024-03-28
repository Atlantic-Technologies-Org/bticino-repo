/**
 * Created by Antonio Presti on 19/03/2020.
 */

trigger ContentDocument on ContentDocument (before delete) {
    System.debug('CONTENT_DOCUMENT');
    if(TriggerUtilities.isDisableForUser()){return;}
    ContentDocumentHandler.checkDeleteAttachmentsForBCF(Trigger.oldMap);
}