@isTest
private class TEST_InputLookupAuraController {

    @TestSetup
    static void dataSetup(){
        // Implement test code
        Test.startTest();
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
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
        insert acc;

        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c = 'IT';
        prg.Name = 'Prg';
        insert prg;



        List<RecordType> lrt= [SELECT Id FROM RecordType WHERE sObjectType='Campaign' AND DeveloperName='Promozione'];
        Campaign cam = new Campaign();
        cam.Name = 'Test';
        cam.RecordTypeId = lrt[0].Id;
        cam.Z_Tipo_Promozione__c = '07';
        insert cam;
        Product2 prod = new Product2();
        prod.Name = 'Test';
        insert prod;

        Product2 prod1 = new Product2();
        prod1.Name='prod1';
        prod1.ProductCode = 'xxy';
        prod1.Description = 'desc';
        prod1.IsActive=true;
        insert prod1;

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR + '%';
        newprice.IsActive = true;
        insert newprice;

        PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = prod1.IsActive;
        pbe.Pricebook2Id = newprice.Id;
        pbe.Product2Id = prod1.Id;
        pbe.UnitPrice = 0;
        insert pbe;
        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='Test';
        listino.Z_Listino__c=newprice.Id;
        insert listino;
        Test.stopTest();
    }


	@isTest static void test_method_one() {

        Account acc= [SELECT id FROM Account limit 1];
        Z_Listino__c listino = [SELECT id FROM Z_Listino__c limit 1];
        Product2 prod1 = [SELECT id FROM Product2 where ProductCode = 'xxy' limit 1];
        Product2 prod = [SELECT id FROM Product2 where Name = 'Test' limit 1];
        Z_Progetto__c prg = [SELECT id FROM Z_Progetto__c LIMIT 1];
        Campaign cam = [SELECT Id FROM Campaign LIMIT 1];
        List<String> listProd = new List<String>();
        Z_Clienti_Coinvolti__c cc = new Z_Clienti_Coinvolti__c();
        cc.Z_Progetto__c = prg.Id;
        cc.Z_Account__c = acc.Id;


        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;
        Test.startTest();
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
        riga.Z_Prodotto__c = prod1.Id;
        insert riga;


		//InputLookupAuraController inputlookupAccount = new InputLookupAuraController();
		Map<String, Object> mapAccountFilters = new Map<String, Object>();
		InputLookupAuraController.fetchAccount('Cerca',mapAccountFilters);
		InputLookupAuraController.fetchAccount('Acc',mapAccountFilters);
		InputLookupAuraController.fetchProgetto('Cerca');
		InputLookupAuraController.fetchProgetto('Prg');
		InputLookupAuraController.fetchUser('Cerca',false);
		InputLookupAuraController.getCCFaseRuolo();
		InputLookupAuraController.getCCRuoloCliente();
		InputLookupAuraController.fetchStartProgetto(prg.Id);
        InputLookupAuraController.fetchStartUser(UserInfo.getUserId());
        InputLookupAuraController.fetchProduct('est');
		InputLookupAuraController.saveCC(cc);

        InputLookupAuraController.fetchAccountMacrocategoria('est','ST');
        InputLookupAuraController.fetchStartCampaign(cam.Id);
        InputLookupAuraController.fetchStartAccount(acc.Id);
        InputLookupAuraController.fetchStartProduct(prod.Id);
        InputLookupAuraController.fetchCampaign('est');
        InputLookupAuraController.fetchProductFiltered(listProd,'est');
        InputLookupAuraController.fetchProductFiltered(listProd,'est');
        InputLookupAuraController.fetchProductFromOfferta('est', off);
        InputLookupAuraController.fetchCampaignTrattative('est', acc.Id);

        try{
            mapAccountFilters.put('Appoggio_Validazione_Indirizzo__c',true);
            mapAccountFilters.put('Name','test');
            InputLookupAuraController.fetchAccount('Acc,MI',mapAccountFilters);
            InputLookupAuraController.fetchAccountMacrocategoria('est,test','GG');

            InputLookupAuraController.saveCC(null);
        }catch(Exception ex){}
        Test.stopTest();

	}


}