@isTest
public class TEST_SelezionaDettagliStampaPRG {
    @isTest
    public static void test01(){

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        insert acc;

        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c= 'IT';
        insert prg;

        PageReference pageRef = Page.SelezionaDettagliStampaPRG;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', prg.Id);
        SelezionaDettagliStampaPRG that = new SelezionaDettagliStampaPRG(new ApexPages.StandardController(new Z_Progetto__c()));
        that.getElCorr();

        for(SelezionaDettagliStampaPRG.elenchiCorrelati curr: that.getElCorr()) curr.flag = true;

        that.print();
        that.cancel();
        /*

        ContentNote nt = new ContentNote();
        nt.Title = String.isBlank(nt.Title)?'Untitled Note':nt.Title;
        nt.Content = Blob.valueOf('Test');
        insert nt;

        ContentDocument cd=[select id from ContentDocument where id=:nt.Id];
        ContentDocumentLink cdl=new ContentDocumentLink();
        cdl.ContentDocumentId=cd.id;
        cdl.LinkedEntityId=prg.Id;
        cdl.ShareType='V';
        cdl.Visibility='AllUsers';
        insert cdl;
        PageReference pageRef = Page.PrintPRG;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idPRG', prg.Id);
        ApexPages.currentPage().getParameters().put('potenziali', 'true');
        ApexPages.currentPage().getParameters().put('Note', 'true');

        ApexPages.StandardController sc = new ApexPages.standardController(prg);
        PrintPRG that = new PrintPRG(sc);
        */
    }
}