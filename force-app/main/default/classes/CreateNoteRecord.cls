public with sharing class CreateNoteRecord {
    @AuraEnabled
    public static void createRecord (ContentNote nt, id PrentId){
        try{
            if(nt != null){
                system.debug('nt ' + nt + ' PrentId ' + PrentId);
                nt.Title = String.isBlank(nt.Title)?'Untitled Note':nt.Title;
                nt.Content = Blob.valueOf((nt.Content.toString()).escapeXML().replace('\r\n', '<br>').replace('\r', '<br>').replace('\n', '<br>').replace('&apos;', '&#39;'));
                insert nt;

                ContentDocument cd=[select id from ContentDocument where id=:nt.Id];
                ContentDocumentLink cdl=new ContentDocumentLink();
                cdl.ContentDocumentId=cd.id;
                cdl.LinkedEntityId=PrentId;
                cdl.ShareType='V';
                cdl.Visibility='AllUsers';
                insert cdl;
            }
        } catch (Exception ex){
            system.debug('exception ' + ex.getMessage());
        }
    }
}