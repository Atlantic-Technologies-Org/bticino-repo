@isTest
public class TEST_RigaOffertaTriggClass {
    @isTest
    public static void Test01(){
        Utility__c utCS = new Utility__c();
        utCS.Z_IntegrationUser__c=false;
        insert utCS;
        List<User> u3 = [SELECT Id FROM User WHERE UserName IN ('fabio.vivoli@bticino.it.quality','fabio.vivoli@bticino.it')];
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
        
        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;

        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;
        Product2 prod1 = new Product2();
        prod1.Name='prod1';
        prod1.ProductCode = 'xxy';
        prod1.Description = 'desc';
        prod1.IsActive=true;
        prod1.Z_ArticoloSpeciale__c=true;
        insert prod1;
        
        /*PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = prod1.IsActive;
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = prod1.Id;
        pbe.UnitPrice = 0;
        insert pbe;*/
        /*
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.Quantity=1;
        oli.OpportunityId=opp.Id;
        oli.CreatoDaWizard__c=true;
        oli.TotalPrice=100;
        oli.PricebookEntryId=pbe.Id;
        oli.ScontoFinale__c=10;
        oli.NettoIQ__c = 12;
        insert oli;
        */
        
        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione;
        //off.Z_Stato__c='In Lavorazione';
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Z_Listino__c = null;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opp.Id;
        listOff.add(off);
        
        Z_Offerta__c off1 = new Z_Offerta__c();
        off1.Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione;
        off1.Name = System.currentTimeMillis()+'-001';
        off1.Z_Tipo__c='Ceb quadri speciali';
        off1.Z_Listino__c = null;
        off1.Z_Preventivista__c  = UserInfo.getUserId();
        off1.Opportunity__c = opp.Id;
        listOff.add(off1);
        
        insert listOff;
        
        List<Z_Gruppo_offerta__c> gruppiList = new List<Z_Gruppo_offerta__c>();
        
        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        gruppo.Z_Quantita__c=1;
        gruppiList.add(gruppo);
        
        Z_Gruppo_offerta__c gruppo1 = new Z_Gruppo_offerta__c();
        gruppo1.Name = 'Test1';
        gruppo1.Z_Offerta__c=off1.Id;
        gruppo1.Z_Quantita__c=1;
        gruppiList.add(gruppo1);
        
        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off.Id;
        gruppo2.Z_Quantita__c=1;
        gruppiList.add(gruppo2);
        
        insert gruppiList;
        //System.runAs(u3[0]) { 
        List<Z_RigaOfferta__c> listRighe = new List<Z_RigaOfferta__c>();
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
        listRighe.add(riga);
        
        Z_RigaOfferta__c riga1 = new Z_RigaOfferta__c();
        riga1.Z_GruppOfferta__c = gruppo1.Id;
        riga1.Z_Offerta__c=off1.Id;
        riga1.Z_Prodotto__c=prod1.Id;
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
        listRighe.add(riga1);
        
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
        listRighe.add(riga2);
        insert listRighe ;
        
        riga2.Z_PrezzoCommerciale__c = 1.123456;
        riga2.Z_PrezzoVendita__c = 1.123456;
        riga2.Z_PrezzoListinoFisso__c = 1.123456;
        riga2.Z_CostoUdm__c = 1.123456;
        riga2.Z_Costo__c = 1.123456;
        update riga2;
        //}
        
    }
    @isTest
    public static void Test02(){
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
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;

        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;

        Product2 prod1 = new Product2();
        prod1.Name='prod1';
        prod1.ProductCode = 'xxy';
        prod1.Description = 'desc';
        prod1.IsActive=true;
        prod1.Z_ArticoloSpeciale__c=true;
        insert prod1;
        
        /*PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = prod1.IsActive;
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = prod1.Id;
        pbe.UnitPrice = 0;
        insert pbe;*/
        Z_Offerta__c off1 = new Z_Offerta__c();
        off1.Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione;
        off1.Name = System.currentTimeMillis()+'-001';
        off1.Z_Tipo__c='Ceb quadri speciali';
        off1.Z_Listino__c = null;
        off1.Z_Preventivista__c  = UserInfo.getUserId();
        off1.Opportunity__c = opp.Id;
        insert off1;
        Z_Gruppo_offerta__c gruppo1 = new Z_Gruppo_offerta__c();
        gruppo1.Name = 'Test1';
        gruppo1.Z_Offerta__c=off1.Id;
        gruppo1.Z_Quantita__c=1;
        insert gruppo1;
        Z_RigaOfferta__c riga1 = new Z_RigaOfferta__c();
        riga1.Z_GruppOfferta__c = gruppo1.Id;
        riga1.Z_Offerta__c=off1.Id;
        riga1.Z_Prodotto__c=prod1.Id;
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
        riga1.Z_Costo__c=1;
        riga1.Z_CostoLotto1__c=1;
        riga1.Z_CostoLotto2__c=1;
        riga1.Z_CostoLotto3__c=1;
        insert riga1;        
    }
    @isTest
    public static void Test03(){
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
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;

        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;

        Product2 prod1 = new Product2();
        prod1.Name='prod1';
        prod1.ProductCode = 'xxy';
        prod1.Description = 'desc';
        prod1.IsActive=true;
        prod1.Z_ArticoloSpeciale__c=true;
        insert prod1;
        
        /*PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = prod1.IsActive;
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = prod1.Id;
        pbe.UnitPrice = 0;
        insert pbe;*/
        Z_Offerta__c off1 = new Z_Offerta__c();
        off1.Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione;
        off1.Name = System.currentTimeMillis()+'-001';
        off1.Z_Tipo__c='Ceb quadri speciali';
        off1.Z_Listino__c = null;
        off1.Z_Preventivista__c  = UserInfo.getUserId();
        off1.Opportunity__c = opp.Id;
        insert off1;
        Z_Gruppo_offerta__c gruppo1 = new Z_Gruppo_offerta__c();
        gruppo1.Name = 'Test1';
        gruppo1.Z_Offerta__c=off1.Id;
        gruppo1.Z_Quantita__c=1;
        insert gruppo1;
        Z_RigaOfferta__c riga1 = new Z_RigaOfferta__c();
        riga1.Z_GruppOfferta__c = gruppo1.Id;
        riga1.Z_Offerta__c=off1.Id;
        riga1.Z_Prodotto__c=prod1.Id;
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
        riga1.Z_Costo__c=1;
        riga1.Z_CostoLotto1__c=0;
        riga1.Z_CostoLotto2__c=0;
        riga1.Z_CostoLotto3__c=0;
        insert riga1;
        riga1.Z_CostoLotto1__c=2;
        riga1.Z_CostoLotto2__c=2;
        riga1.Z_CostoLotto3__c=2;
        update riga1;
        riga1.Z_CostoLotto1__c=0;
        riga1.Z_CostoLotto2__c=0;
        riga1.Z_CostoLotto3__c=0;
        update riga1;        



    }    
}