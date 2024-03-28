public class BS_StampaTrattVisualforce{
    public String trattId{get;set;}
    public String pageName{get;set;}
    public Integer pageNumber{get;set;}
    public Boolean bSaved{get;set;}
    public Trattativa__c tratt{get;set;}
    public Boolean isApproved {get;set;}
    
    public BS_StampaTrattVisualforce(ApexPages.StandardController stdCtrl){
        bSaved = false;
        trattId = stdCtrl.getId();
        getTrattativa();
        isApproved = tratt.Fase__c=='05';
        pageName= '/apex/BS_TrattativaStampa?trattId='+trattId;
        pageNumber=0;
    }
    public void getTrattativa(){
        tratt = [SELECT Id,Name,Fase__c FROM Trattativa__c WHERE Id =: trattId];
    }
    public PageReference annulla(){
        return new PageReference('/'+trattId);
    }
    public void save(){
        Datetime ora = Datetime.now();
        String ore = ''+ora.hour();
        String minute = ''+ora.minute();
        String day = ''+ora.day();
        String month = ''+ora.month();
        if(ora.minute() < 10){
            minute = '0'+ora.minute();
        }
        if(ora.hour() < 10){ore = '0'+ora.hour();}
        if(ora.day() < 10){day = '0'+ora.day();}
        if(ora.month() < 10){
            month = '0'+ora.month();
        }

        PageReference pdfPage = new PageReference('/apex/BS_TrattativaStampa');
        pdfPage.getParameters().put('trattId',trattId);
        Blob pdfBlob = !Test.isRunningTest()? pdfPage.getContent(): Blob.valueOf('test');
        List<Trattativa__c> listTratt = [SELECT Id,Name FROM Trattativa__c WHERE Id=:trattId];
        String documentTitle = '';       
        if(!listTratt.isEmpty()){
            documentTitle = listTratt[0].Name + '_'+ora.year()+''+month+''+day+'T'+ore+''+minute;

            ContentVersion conVer = new ContentVersion();
            conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
            conVer.PathOnClient = documentTitle+'.pdf'; // The files name, extension is very important here which will help the file in preview.
            conVer.Title = documentTitle+'.pdf'; // Display name of the files
            conVer.VersionData = pdfBlob;
            insert conVer;           
            Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].ContentDocumentId;
            ContentDocumentLink cDe = new ContentDocumentLink();
            cDe.ContentDocumentId = conDoc;
            cDe.LinkedEntityId = trattId; // you can use objectId,GroupId etc
            cDe.ShareType = 'I'; // Inferred permission, checkout description of ContentDocumentLink object for more details
            cDe.Visibility = 'AllUsers';
            insert cDe;
            bSaved = true;
            systemMessage.messageConfirm(Label.BS_FileSalvato);
        }
    }


}