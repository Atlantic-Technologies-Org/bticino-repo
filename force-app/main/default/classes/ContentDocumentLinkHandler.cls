/*
*   Author:         Michael Rigamonti
*   Creation date:  27-03-2019
*   Description:    Handler for ContentDocumentLinkTrigger on ContentDocumentLink
*   Test Class:     Test_ContentDocumentLinkTrigger
*/
public with sharing class ContentDocumentLinkHandler
{
    // When an EmailMessage with file is created (From Salesforce For Outlook)
    // bind all the files also directly with the parent of the EmailMessage
    public void checkMailFromOutlook(Map<Id, ContentDocumentLink> triggerNewMap)
    {
        // Check for only ContentDocumentLink related to EmailMessage
        Map<Id, ContentDocumentLink> FilteredCDLink = new Map<Id, ContentDocumentLink>();
        Set<Id> EmailMessageIds = new Set<Id>();       
        for(ContentDocumentLink actualCDLink: triggerNewMap.values())
        {
            if(Schema.EmailMessage.SObjectType == actualCDLink.LinkedEntityId.getSobjectType())
            {
                FilteredCDLink.put(actualCDLink.Id, actualCDLink);
                EmailMessageIds.add(actualCDLink.LinkedEntityId);
            }
        }

        // Retrieve the Map of related EmailMessage object (need RelatedToId field)
        Map<Id, EmailMessage> relatedEmailMessage = new Map<Id, EmailMessage>([SELECT RelatedToId FROM EmailMessage WHERE Id IN: EmailMessageIds]);

        // Filters only for Link under Email
        if(!FilteredCDLink.isEmpty())
        {
            List<ContentDocumentLink> newRelatedCDL = new List<ContentDocumentLink>();
            Set<Id> contentDocumentIdSet = new Set<Id>();
            for(ContentDocumentLink actualFilteredCDL: FilteredCDLink.values())
            {
                // Clone the ContentDocumentLink and reparent with the EmailMessage parent
                ContentDocumentLink clonedRelatedCDL = actualFilteredCDL.clone(false, true);
                Id CDLId = actualFilteredCDL.LinkedEntityId;
                EmailMessage relEM = relatedEmailMessage.get(CDLId);
                clonedRelatedCDL.LinkedEntityId = relEM.RelatedToId;
                newRelatedCDL.add(clonedRelatedCDL);
                contentDocumentIdSet.add(clonedRelatedCDL.ContentDocumentId);
            }

            List<ContentDocumentLink> cdlAlreadyInSF = [SELECT id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE ContentDocumentId IN :contentDocumentIdSet];

            List<ContentDocumentLink> newRelatedCDLToUpdate = new List<ContentDocumentLink>();
            for(ContentDocumentLink cdlNew : newRelatedCDL){
                Boolean foundCDL = false;
                for(ContentDocumentLink cdlOld : cdlAlreadyInSF){
                    if(cdlOld.LinkedEntityId == cdlNew.LinkedEntityId && cdlOld.ContentDocumentId == cdlNew.ContentDocumentId){
                        foundCDL = true;
                        break;
                    }
                }
                if(!foundCDL){
                    newRelatedCDLToUpdate.add(cdlNew);
                }
            }

            insert newRelatedCDLToUpdate;
        }
    }

    /*Created by Antonio Presti on 19/03/2020*/
    public void checkCreateAttachmentsForBCF(List<ContentDocumentLink> attachments){
        Set<Id> idBCF = new Set<Id>();

        for (ContentDocumentLink cdl : attachments){
            idBCF.add(cdl.LinkedEntityId);
        }

        List<Z_Banca_Cliente_Fatturabile__c> bcfList = [SELECT Id,File_Caricato__c FROM Z_Banca_Cliente_Fatturabile__c WHERE Id IN :idBCF];

        System.debug('BCF_LIST--->'+bcfList);

        for (Z_Banca_Cliente_Fatturabile__c bcf : bcfList){
            bcf.File_Caricato__c = true;
        }

        if (!bcfList.isEmpty()){
            update bcfList;
        }

    }
    public void manageCaseAddFile(List<ContentDocumentLink> triggerNew){

        //if(TriggerUtilities.isDisableForUser() == false){
        System.debug('BICS::dentro manageCaseAddFile');
        Set<Id> linkCaseId = new Set<Id>();
        List<Case> listCase2Upd = new List<Case>();
        for(ContentDocumentLink myCDL : triggerNew){
            String stringId = String.valueOf(myCDL.LinkedEntityId);
            if(stringId.startsWith('500')){
                linkCaseId.add(myCDL.LinkedEntityId);
            }
            //BICSWT-1046 - Visibilità estesa a tutti per Ordine di Servizio (a2c) e Case (500)
            //BICSWT-1123 - Visibilità estesa a tutti per Contratti (800) e Segnalazioni (a2X)
            if(stringId.startsWith('a2c') || stringId.startsWith('500') || stringId.startsWith('a2X') || stringId.startsWith('800')){
                myCDL.Visibility = 'AllUsers'; 
            }
        }
        System.debug('BICS::manageCaseAddFile::linkCaseId: ' + linkCaseId);
        if(!linkCaseId.isEmpty()){
            listCase2Upd = [SELECT Id,Z_Caso_Allegati__c FROM Case WHERE Id IN: linkCaseId];
        }
        System.debug('BICS::manageCaseAddFile::listCase2Upd: ' + listCase2Upd);
        for(Case myCase: listCase2Upd){
            myCase.Z_Caso_Allegati__c = true;
        }
        if(!listCase2Upd.isEmpty()){
            WFCAFGUtilities.stop = true;
            update listCase2Upd;
        }

    }
}