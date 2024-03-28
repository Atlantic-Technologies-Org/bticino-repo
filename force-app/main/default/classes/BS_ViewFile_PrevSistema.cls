public class BS_ViewFile_PrevSistema {

  @AuraEnabled
  public static Map<Integer,List<ContentDocumentLink>> getFile(String idOpt) {

      Map<Integer,List<ContentDocumentLink>> mapCountList = new Map<Integer,List<ContentDocumentLink>>();

      List<Z_Offerta__c> offList = new List<Z_Offerta__c>();
      //Opportunity opt;
      List<ContentDocumentLink> docList = new List<ContentDocumentLink>();
      Integer countdoc = 0;

      try {
          /*acc = [select Id, Name
                  from Account
                  where id = '0010Q000006doMhQAI'];*/

        //recupero gli ID delle offerte legate all'opportunità di partenza
        offList = [ SELECT id, Name, Opportunity__c,
                          (SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.Owner.Name,
                                                    ContentDocument.FileExtension, ContentDocument.CreatedDate, LinkedEntity.Name
                                              FROM ContentDocumentLinks)
                  FROM Z_Offerta__c
                  where Opportunity__c =:idOpt];

        for (Z_offerta__c off: offList)
        {
          for(ContentDocumentLink cdl: off.ContentDocumentLinks )
          {docList.add(cdl);
            countdoc++;
          }
        }



        System.debug ('***RAMONA elenco offerte: ' + offList);
        System.debug ('***RAMONA count: ' + countdoc);


        //recupero le infodei file passandogli l'elenco delle offerte
        /*doc =  [ SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.Owner.Name, ContentDocument.FileExtension,
                        ContentDocument.CreatedDate, LinkedEntityId
                    FROM ContentDocumentLink
                    where LinkedEntityId in ( SELECT id FROM Z_Offerta__c where Opportunity__c =:idOpt)
                             ];*/




      } catch (Exception e ) {
          throw new aurahandledException(e.getmessage());

      }

      mapCountList.put(countdoc,docList);

      return mapCountList;
  }

}