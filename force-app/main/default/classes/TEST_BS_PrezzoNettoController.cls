@isTest
public class TEST_BS_PrezzoNettoController {
    @isTest
    public static void test01(){
        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;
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
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;

        Product2 prod1 = new Product2();
        prod1.Name='prod1';
        prod1.ProductCode = 'xxy';
        prod1.Description = 'desc';
        prod1.IsActive=true;
        insert prod1;
        
        /*PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = prod1.IsActive;
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = prod1.Id;
        pbe.UnitPrice = 0;
        insert pbe;*/
        
        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='Test';
        listino.Z_Listino__c=Test.getStandardPricebookId();
        insert listino;
        
        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        //off.Z_Stato__c='In Lavorazione';
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Z_Listino__c = listino.Id;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opp.Id;
        insert off; 
        
        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        gruppo.Z_Quantita__c=1;
        insert gruppo;
        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off.Id;
        gruppo2.Z_Quantita__c=1;
        insert gruppo2;
        
        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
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
        insert riga;
        Z_RigaOfferta__c riga2 = new Z_RigaOfferta__c();
		riga2.Z_GruppOfferta__c = gruppo2.Id;
        riga2.Z_Offerta__c=off.Id;
        riga2.Z_Prodotto__c=prod1.Id;
        riga2.Z_NON_BT_LG__c='No';
        riga2.Z_Quantity__c=2;
        riga2.Z_PrezzoCommerciale__c=10;
        riga2.Z_PrezzoVendita__c=10;
        riga2.Z_MargineMedioGG__c=0.3;
        riga2.Z_QtaMinAcq__c=1;
        riga2.Z_ScontoCommerciale__c=0.3;
        riga2.Z_NonFornibile__c=true;
        riga2.Z_DimA__c=1;
        riga2.Z_DimB__c=1;
        riga2.Z_DimC__c=1;
        riga2.Z_DimU__c=1;
        insert riga2;

        Test.startTest();
        BS_PrezzoNettoController.getOfferta(off.Id);
        BS_PrezzoNettoController.getGruppi(off.Id);
        BS_PrezzoNettoController.getRigheProdDistinct(off.Id);
        BS_PrezzoNettoController.getRigheProd(off.Id,prod1.Id);
        
        List<BS_PrezzoNettoController.ProductWr> ListprWr = new List<BS_PrezzoNettoController.ProductWr>();
        BS_PrezzoNettoController.ProductWr prWr = new BS_PrezzoNettoController.ProductWr();
        prWr.idProdotto=prod1.Id;
        prWr.nomeProdotto=prod1.Name;
        prWr.bPrezzoNetto=true;
        prWr.bModificato=true;
        ListprWr.add(prWr);
        system.debug('ListprWr ### '+ListprWr);
        String prodWR = string.join(ListprWr,',');
        List<String> strGroup = new List<String>();
        Boolean bUpd = false;
        strGroup.add(gruppo.Name);strGroup.add(gruppo2.Name);
        //BS_PrezzoNettoController.updatePrevForProduct(off.Id,ListprWr);
        BS_PrezzoNettoController.updateAllPrev(off.Id, true, strGroup, prod1.Id, 'Per Prodotto');
        BS_PrezzoNettoController.updateAllPrev(off.Id, true, strGroup, prod1.Id, 'Intero Preventivo');
        //BS_PrezzoNettoController.updatePrevForProductFuture(off.Id, prodWR);
        Test.stopTest();
    }
}