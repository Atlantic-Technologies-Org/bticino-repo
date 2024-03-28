/**
 * Created by Antonio Presti on 19/03/2020.
 */

public with sharing class ContentDocumentHandler {

    public static void checkDeleteAttachmentsForBCF(Map<Id, ContentDocument> oldMap) {

        Map<Id, Z_Banca_Cliente_Fatturabile__c> IdBCFMap = new Map<Id, Z_Banca_Cliente_Fatturabile__c>();
        List<ContentDocument> contentDocumentsList = oldMap.values();
        Set<Id> documentIds = getIdSet(contentDocumentsList);

        List<ContentDocumentLink> contentDocumentLinks = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId IN :documentIds];

        List<ContentDocumentLink> BCFLinks = new List<ContentDocumentLink>();
        for (ContentDocumentLink link : contentDocumentLinks) {
            if (link.LinkedEntityId.getSobjectType() == Z_Banca_Cliente_Fatturabile__c.getSObjectType()){
                BCFLinks.add(link);
            }
        }

        if(BCFLinks.size()>0){
            Set<Id> linkBCFIdSet = new Set<Id>();
            for (ContentDocumentLink link : BCFLinks) {
                linkBCFIdSet.add(link.LinkedEntityId);
            }

            List<ContentDocumentLink> currentBCFLinks =  [SELECT Id, LinkedEntityId, ContentDocumentId, ContentDocument.FileType FROM ContentDocumentLink WHERE LinkedEntityId IN :linkBCFIdSet];


            Map<Id,Integer> idCountAttachMap = new Map<Id, Integer>();
            for (ContentDocumentLink link: currentBCFLinks){
                Id BCFId = link.LinkedEntityId;
                Integer counter =  idCountAttachMap.get(BCFId);
                if (counter!=null)
                    idCountAttachMap.put(BCFId,counter+1);
                else
                        idCountAttachMap.put(BCFId,1);
            }

            for (Id BCFId: linkBCFIdSet){
                if (idCountAttachMap.get(BCFId)==1)
                    IdBCFMap.put(BCFId,new Z_Banca_Cliente_Fatturabile__c(Id = BCFId, File_Caricato__c = false));
            }


            if (!IdBCFMap.isEmpty())
                update IdBCFMap.values();
        }

    }


    private static Set<Id> getIdSet(List<SObject> sObjects)
    {
        Set<Id> ids = new Set<Id>();
        for (SObject sObjectInstance : sObjects) {
            ids.add(sObjectInstance.Id);
        }
        return ids;
    }

}