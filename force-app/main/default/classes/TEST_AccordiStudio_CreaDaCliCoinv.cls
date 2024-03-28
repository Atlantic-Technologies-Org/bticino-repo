@isTest
public class TEST_AccordiStudio_CreaDaCliCoinv {
    @isTest
    public static void Test01(){ 
        AccordiStudio_CreaDaCliCoinv con = new AccordiStudio_CreaDaCliCoinv();
        boolean bool1 = con.CheckAccS('ACCORDO STUDIO TECNICO;test');      
    }
    @isTest
    public static void Test02(){
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 1;
        insert co;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test';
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
        acc.Z_Macrocategoria__c='ST';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';       
        insert acc;
        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c = 'IT';
        prg.Name = 'Prg';
        prg.Z_Nazione__c = 'IT';
        insert prg;
        Z_Clienti_Coinvolti__c cc = new Z_Clienti_Coinvolti__c();
        cc.Z_Progetto__c = prg.Id;
        cc.Z_Account__c = acc.Id;
        cc.Z_Ruolo_Cliente__c = 'Costruttore';
        insert cc;


        PageReference myVfPage = Page.AccordiStudio_CreaDaCliCoinv;
        Test.setCurrentPage(myVfPage);
        ApexPages.currentPage().getParameters().put('idCc', cc.id);
        ApexPages.currentPage().getParameters().put('idLv', prg.id);
        AccordiStudio_CreaDaCliCoinv ASCDC = new AccordiStudio_CreaDaCliCoinv();
        ASCDC.insertAccordo();
        prg.Z_Accordo_S_Tecnico__c = 'ACCORDO STUDIO TECNICO';
        update prg;
        AccordiStudio_CreaDaCliCoinv ASCDC1 = new AccordiStudio_CreaDaCliCoinv();
        ASCDC1.insertAccordo();        
        ASCDC1.back();        
        
    }
    @isTest
    public static void Test03(){
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 1;
        insert co;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test';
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
        acc.Z_Macrocategoria__c='ST';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';       
        insert acc;
        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c = 'IT';
        prg.Name = 'Prg';
        prg.Z_Nazione__c = 'IT';
        insert prg;
        Z_Clienti_Coinvolti__c cc = new Z_Clienti_Coinvolti__c();
        cc.Z_Progetto__c = prg.Id;
        cc.Z_Account__c = acc.Id;
        cc.Z_Ruolo_Cliente__c = 'Costruttore';
        insert cc;
        Z_Accordo_Studio__c accStudio = new Z_Accordo_Studio__c();
        accStudio.Z_Progetto__c = prg.Id;
        accStudio.Z_Studio__c = acc.Id;
        accStudio.Z_Stato__c = 'Bozza';
        insert accStudio;
        
        AccordiStudio_CreaDaCliCoinv con = new AccordiStudio_CreaDaCliCoinv();        
        con.setPercStd (accStudio,cc);
    }
}