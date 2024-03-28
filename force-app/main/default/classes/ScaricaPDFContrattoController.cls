/**
 * Created by Gabriele Vitanza on 20/11/2020.
 */

public class ScaricaPDFContrattoController {
    @AuraEnabled
    public static Contract getStatusContratto(Id contrId){
        Contract myContract = [SELECT Id,Status FROM Contract WHERE Id = :contrId];
        return myContract;
    }

    @AuraEnabled
    public static Id getIdCodiceContratto(Id contrId){
        List<Z_CodiciContratto__c> listCodContratto = new List<Z_CodiciContratto__c>();
        System.debug('###MIRKO::listCodContratto1::'+listCodContratto);
        System.debug('###MIRKO::contrId::'+contrId);
        listCodContratto = [SELECT Id FROM Z_CodiciContratto__c WHERE Z_Contratto__c = :contrId];
        Id codContratto;
        System.debug('###MIRKO::listCodContratto2::'+listCodContratto);
        if(!listCodContratto.isEmpty()){
            codContratto = listCodContratto[0].Id;
        }
        return codContratto;
    }

    @AuraEnabled
    public static void allegaContratto(Id contrId, Id codiceId){
        allegaContrattoAsync(contrId, codiceId);
    }
    //RChinnici:27/01/2022:BICSWT-1269, aggiunto metodo in future per corretta generazione file
    @future (callout=true)
    public static void allegaContrattoAsync(Id contrId, Id codiceId){

        try{
            Datetime dNow = Datetime.now();
            String strNow = dateToString(dNow);

            //PageReference pdfPage = Page.ContrattoUPSforAttachment;
            //PageReference pdfPage = new PageReference('/apex/ContrattoUPSforAttachment?id='+contrId);
            PageReference pdfPage = new PageReference('/apex/PrintContractPdf?contrId=' + contrId + '&codContrattoId=' + codiceId);
            //pdfPage.getParameters().put('Id', contrId);
            Blob pdfBlob = !Test.isRunningTest()? pdfPage.getContent() : Blob.valueOf('test');
            //Blob pdfBlob = pdfPage.getContent();
            List<Contract> listContr = [SELECT Id, Name FROM Contract WHERE Id = :contrId];
            Boolean isInsert = false;

            if(!listContr.isEmpty()){

                ContentVersion pdfFile = new ContentVersion(OwnerId = UserInfo.getUserId(),
                        FirstPublishLocationId 	= contrId,
                        VersionData      		= pdfBlob,
                        ContentLocation         = 'S',
                        Title 		            = listContr[0].Name + '.pdf',
                        PathOnClient            = listContr[0].Name + '.pdf'
                );
                List<ContentVersion> contentVersions = [SELECT Id, FirstPublishLocationId,Title,PathOnClient FROM ContentVersion WHERE FirstPublishLocationId = :contrId];
                List<ContentVersion> contentVersions2Update = new List<ContentVersion>();
                for(ContentVersion myCV : contentVersions){
                    if(myCV.Title == listContr[0].Name + '.pdf'){
                        myCV.Title = listContr[0].Name + strNow + '.pdf';
                        contentVersions2Update.add(myCV);
                    }

                }
                if(!contentVersions2Update.isEmpty()){
                    update contentVersions2Update;
                }
                insert pdfFile;
                /*if(contentVersions.isEmpty()) {
                    insert pdfFile;
                }*/
            }

        }catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
    public static String dateToString(Datetime dNow){
        String stringNow = '';
        String strYear = ''+dNow.year();
        String strMonth = '';
        String strDay = '';
        String strHour = '';
        String strMin = '';
        String strSec = '';

        Integer intMonth = dNow.month();
        Integer intDay = dNow.day();
        Integer intHour = dNow.hour();
        Integer intMin = dNow.minute();
        Integer intSec = dNow.second();

        if(intMonth<10){strMonth = '0'+intMonth;}else{strMonth = ''+intMonth;}
        if(intDay<10){strDay = '0'+intDay;}else{strDay = ''+intDay;}
        if(intHour<10){strHour = '0'+intHour;}else{strHour = ''+intHour;}
        if(intMin<10){strMin = '0'+intMin;}else{strMin = ''+intMin;}
        if(intSec<10){strSec = '0'+intSec;}else{strSec = ''+intSec;}

        stringNow = '_'+strYear+strMonth+strDay+strHour+strMin+strSec;

        return stringNow;
    }

}