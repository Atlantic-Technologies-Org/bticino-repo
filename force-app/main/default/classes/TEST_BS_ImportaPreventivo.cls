@isTest
public class TEST_BS_ImportaPreventivo {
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
        insert acc;
        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Negoziazione';
        opp.CloseDate= date.today();
        insert opp;
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = 'Test-002';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Z_Listino__c = null;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opp.Id;
        insert off;        
        
        Product2 prod = new Product2(
            Name = 'Product X',
            ProductCode = 'Pro-X',
            isActive = true
        );
        insert prod;
        
        Opportunity opp1 = new Opportunity();
        opp1.Name = 'Test';
        opp1.AccountId=acc.Id;
        opp1.DaAssegnare__c=true;
        opp1.StageName='Negoziazione';
        opp1.CloseDate= date.today();
        insert opp1;
        Z_Offerta__c off1 = new Z_Offerta__c();
        off1.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off1.Name = 'Test-002';
        off1.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off1.Z_Normativa__c='Test';
        off1.Z_Listino__c = null;
        off1.Z_Preventivista__c  = UserInfo.getUserId();
        off1.Opportunity__c = opp1.Id;
        insert off1;
        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off1.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        insert gruppo;
        /*Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off1.Id;
        insert gruppo2;*/

        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
		riga.Z_GruppOfferta__c = gruppo.Id;
        riga.Z_Offerta__c=off1.Id;
        riga.Z_Prodotto__c = prod.Id;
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
        insert riga;
        Z_RigaOfferta__c riga1 = new Z_RigaOfferta__c();
		riga1.Z_GruppOfferta__c = gruppo.Id;
        riga1.Z_Offerta__c=off1.Id;
        riga1.Z_Prodotto__c = prod.Id;
        riga1.Z_NON_BT_LG__c='No';
        riga1.Z_Quantity__c=2;
        riga1.Z_PrezzoCommerciale__c=10;
        riga1.Z_PrezzoVendita__c=10;
        riga1.Z_MargineMedioGG__c=0.3;
        riga1.Z_QtaMinAcq__c=1;
        riga1.Z_ScontoCommerciale__c=0.3;
        riga1.Z_NonFornibile__c=true;
        riga1.Z_DimA__c=1;
        riga1.Z_DimB__c=1;
        riga1.Z_DimC__c=1;
        riga1.Z_DimU__c=1;
        insert riga1;
        
       /*  Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
		riga.Z_GruppOfferta__c = gruppo.Id;
        riga.Z_Offerta__c=off.Id;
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
        insert riga;*/
        
        Offerta__c ofCS = new Offerta__c();
        ofCS.Name ='Test';
        ofCS.MinNumRigheImporta__c=200;
        insert ofCS;        
       	Test.startTest();
        BS_ImportaPreventivo.getOfferta(off.Id);
        BS_ImportaPreventivo.getTipoList();
        BS_ImportaPreventivo.ricercaPreventivo('ciao','',off.Id);
        BS_ImportaPreventivo.ricercaPreventivo('ciao', off.Z_Tipo__c,off.Id);
        BS_ImportaPreventivo.ricercaPreventivo('es','',off.Id);
        BS_ImportaPreventivo.ricercaPreventivo('es', off.Z_Tipo__c,off.Id);
        BS_ImportaPreventivo.countRighe(off1.Id);
        BS_ImportaPreventivo.getOfferta2Import(off1.Id);
        BS_ImportaPreventivo.import(off.Id, off1.Id, true);

        Map<String,String> oldNewOffertaIdMap = new Map<String,String>();
        oldNewOffertaIdMap.put(off1.Id,off.id);
        BS_ImportaPreventivo.goToPopolaGruppiRighe(oldNewOffertaIdMap);
        Test.stopTest();
    }
    
    @testSetup
    static void generateData(){
    
        PRG_RecordTypeID__c prgRT = TestMethod_Data.createPRGRecTypeId();
        insert prgRT;
    }
}