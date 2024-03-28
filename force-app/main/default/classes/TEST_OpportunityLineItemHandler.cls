@isTest
public class TEST_OpportunityLineItemHandler {
    @isTest
    public static void test01(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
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
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        String rtId = [SELECT Id FROM RecordType WHERE SobjectType = 'Opportunity' AND DeveloperName = 'Vendita_al_banco'].Id;

        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.RecordTypeId = rtId;
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Negoziazione';
        opp.CloseDate= date.today().addDays(7);
        insert opp;

        Z_Offerta__c preventivo = new Z_Offerta__c();
        preventivo.Name = 'Preventivo Test';
        preventivo.Z_Tipo__c = 'Quadri';
        preventivo.Z_Stato__c = 'In Lavorazione';
        preventivo.Opportunity__c = opp.Id;
        insert preventivo;

        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test2';
        gruppo.Z_Offerta__c=preventivo.Id;
        gruppo.Z_Quantita__c=1;
        insert gruppo;

        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs1 = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs1;

        Product2 prod1 = new Product2();
        prod1.Name='prod1';
        prod1.ProductCode = 'xxy';
        prod1.Description = 'desc';
        prod1.IsActive=true;
        insert prod1;

        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
		riga.Z_GruppOfferta__c = gruppo.Id;
        riga.Z_Offerta__c=preventivo.Id;
        riga.Z_Prodotto__c=prod1.Id;
        riga.Z_NON_BT_LG__c='No';
        riga.Z_Quantity__c=2;
        riga.Z_PrezzoCommerciale__c=10;
        riga.Z_PrezzoVendita__c=10;
        riga.Z_MargineMedioGG__c=0.3;
        riga.Z_QtaMinAcq__c=1;
        riga.Z_ScontoCommerciale__c=0.3;
        riga.Z_NonFornibile__c=true;
        riga.Z_DimA__c=1;
        riga.Z_DimB__c=1;
        riga.Z_DimC__c=1;
        riga.Z_DimU__c=1;
        riga.GeneratedOliType__c='QMC';
        insert riga;

        PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id =:prod1.Id];
        /*new PricebookEntry();BICSWITCHON
        pbe.IsActive = prod1.IsActive;
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = prod1.Id;
        pbe.UnitPrice = 0;
        insert pbe;*/

        OpportunityLineItem oli = new OpportunityLineItem();
        oli.Quantity=1;
        oli.OpportunityId=opp.Id;
        oli.CreatoDaWizard__c=true;
        oli.TotalPrice=100;
        oli.PricebookEntryId=pbe.Id;
        oli.ScontoFinale__c=10;
        oli.OliType__c = 'QMC';
        Test.startTest();
        insert oli;

        oli.ScontoFinale__c=20;
        update oli;

        oli.ScontoFinale__c=30;
        
        Utility__c cs = new Utility__c();
        cs.LimiteCount__c=0;
        insert cs;


        update oli;

        Test.stopTest();


    }
}