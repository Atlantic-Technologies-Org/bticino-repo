@isTest
public class TEST_BS_AccordiStudioCreaDaCliCoinv {
    @isTest
    public static void Test01(){
        BS_AccordiStudioCreaDaCliCoinv con = new BS_AccordiStudioCreaDaCliCoinv();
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

        BS_AccordiStudioCreaDaCliCoinv con = new BS_AccordiStudioCreaDaCliCoinv();
        Map<Z_Accordo_Studio__c,String> mappa = con.BS_AccordiStudio_CreaDaCliCoinv(cc.Id, prg.Id); 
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
        
        BS_AccordiStudioCreaDaCliCoinv con = new BS_AccordiStudioCreaDaCliCoinv();        
        con.setPercStd (accStudio,cc);
    }
}