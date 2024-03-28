@isTest
private class Test_SelezioneProduct2 {

   /* 31/08/2010:ABorsani: spostato metodo di test dalla classe SelezioneArticoliMO
    * CONDIZIONI DI COPERTURA
    *
    * - esistenza di almeno 2 trattativa correttamente compilate non approvate. Una su famiglia e una su articolo
    * - gerarchia prodotti caricata
    */
    //30/10/2012:Aborsani: aggiornato metodo di test per coprire metodo ws
    public static testmethod void test_SelezioneArticoliMO()
    {   
        //Eclemente - 05/06/2019: Commento per passaggio a Trattativa__c
        //Opportunity opp1 = [Select o.Z_Tipo_Negoziazione__c, o.Z_Tipo_MDN__c, o.Z_Stato_Approvazione__c, o.Z_Sede_Invio_Materiale_Omaggio__c, o.Z_Recupero_effettivo__c, o.Z_Recupero_Stimato__c, o.Z_Modalita_di_recupero__c, o.Z_Macrocategoria__c, o.Z_MOimpegnato__c, o.Z_MKO__c, o.Z_MKO4__c, o.Z_MKO3__c, o.Z_MKO2__c, o.Z_ID_Cliente__c, o.Z_GGRiferimento__c, o.Z_Fatturato_Target__c, o.Z_Fatturato_Effettivo__c, o.Z_Famiglia_Articolo__c, o.Z_Controllo__c, o.Z_Cliente_Sede__c, o.Z_Categoria__c, o.Z_Canale__c, o.Type, o.SystemModstamp, o.StageName, o.RecordTypeId, o.Probability, o.Pricebook2Id, o.OwnerId, o.NextStep, o.Name, o.LeadSource, o.LastModifiedDate, o.LastModifiedById, o.LastActivityDate, o.IsWon, o.IsDeleted, o.IsClosed, o.Id, o.HasOpportunityLineItem, o.ForecastCategoryName, o.ForecastCategory, o.FiscalYear, o.FiscalQuarter, o.Fiscal, o.Description, o.CreatedDate, o.CreatedById, o.CloseDate, o.Amount, o.AccountId From Opportunity o Where o.Z_Famiglia_Articolo__c='Famiglia' LIMIT 1];
        //Opportunity opp2 = [Select o.Z_Tipo_Negoziazione__c, o.Z_Tipo_MDN__c, o.Z_Stato_Approvazione__c, o.Z_Sede_Invio_Materiale_Omaggio__c, o.Z_Recupero_effettivo__c, o.Z_Recupero_Stimato__c, o.Z_Modalita_di_recupero__c, o.Z_Macrocategoria__c, o.Z_MOimpegnato__c, o.Z_MKO__c, o.Z_MKO4__c, o.Z_MKO3__c, o.Z_MKO2__c, o.Z_ID_Cliente__c, o.Z_GGRiferimento__c, o.Z_Fatturato_Target__c, o.Z_Fatturato_Effettivo__c, o.Z_Famiglia_Articolo__c, o.Z_Controllo__c, o.Z_Cliente_Sede__c, o.Z_Categoria__c, o.Z_Canale__c, o.Type, o.SystemModstamp, o.StageName, o.RecordTypeId, o.Probability, o.Pricebook2Id, o.OwnerId, o.NextStep, o.Name, o.LeadSource, o.LastModifiedDate, o.LastModifiedById, o.LastActivityDate, o.IsWon, o.IsDeleted, o.IsClosed, o.Id, o.HasOpportunityLineItem, o.ForecastCategoryName, o.ForecastCategory, o.FiscalYear, o.FiscalQuarter, o.Fiscal, o.Description, o.CreatedDate, o.CreatedById, o.CloseDate, o.Amount, o.AccountId From Opportunity o Where o.Z_Famiglia_Articolo__c='Articolo' LIMIT 1];

        Trattativa__c trat1 = [Select Sede_Invio_MO_NC__c, Recupero_effettivo__c, Recupero_Stimato__c, Modalita_recupero__c, Approvatore_MKO1__c, Approvatore_MKO4__c, Approvatore_MKO3__c, Approvatore_MKO2__c, Cliente__c, GG_Punto_Vendita__c, Fatturato_Target__c, Fatturato_Effettivo__c, Famiglia_Articolo__c, Canale__c, Fase__c, RecordTypeId, OwnerId, Name From Trattativa__c Where Famiglia_Articolo__c='Famiglia' LIMIT 1];
        Trattativa__c trat2 = [Select Sede_Invio_MO_NC__c, Recupero_effettivo__c, Recupero_Stimato__c, Modalita_recupero__c, Approvatore_MKO1__c, Approvatore_MKO4__c, Approvatore_MKO3__c, Approvatore_MKO2__c, Cliente__c, GG_Punto_Vendita__c, Fatturato_Target__c, Fatturato_Effettivo__c, Famiglia_Articolo__c, Canale__c, Fase__c, RecordTypeId, OwnerId, Name From Trattativa__c Where Famiglia_Articolo__c='Articolo' LIMIT 1];
        
        PageReference pageRef = Page.ArtMO_SelMacr;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('IdTrattativa', trat1.Id);
        
        Test.startTest();
        
        SelezioneArticoliMO that = new SelezioneArticoliMO();
        
        that.getMacroFam();
        
        Product2 macrofamiglia = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
                                 From Product2 p
                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA LIMIT 1];              
        ApexPages.currentPage().getParameters().put('idMacrofamiglia', macrofamiglia.Id);
        that.findFamiglie();
        
        Product2 squadra = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
                                 From Product2 p
                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_SQUADRA LIMIT 1];                
        ApexPages.currentPage().getParameters().put('idFamiglia', squadra.Id);
        that.findGruppi();
        
        Product2 gruppo = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
                                 From Product2 p
                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_GRUPPO LIMIT 1];                 
        ApexPages.currentPage().getParameters().put('idGruppo', gruppo.Id);
        that.findSottogruppi();
        
        Boolean trovato = false;
        Product2 sottogruppo = new Product2();
        /*ESCudo, fixing too many queries
        while(!trovato)
        {
	        sottogruppo = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
	                                 From Product2 p
	                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO LIMIT 1];
	        Integer num = [Select count() From Product2 Where Z_Sottogruppo__c = :sottogruppo.id];
	        
	        if(num<300)
	        	trovato = true;
        }  
        */    
        List<Product2> sottogruppoList = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, 
                                            p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, 
                                            p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c,
                                            (select id from articoli__r limit 300)
                                     From Product2 p
                                     Where p.RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO limit 50];
        for(Product2 sotGruppo: sottogruppoList){
            if(!sotGruppo.articoli__r.isEmpty() && sotGruppo.articoli__r.size()<300){
                sottogruppo = sotGruppo;
                break;
            }
        }

        ApexPages.currentPage().getParameters().put('idSottogruppo', sottogruppo.Id);
        that.findArticoli();
//MIRKOSIMONE
//that.nextArticoli();
//that.prevArticoli();                
        that.previusMacrofamiglie();
        that.previusFamiglie();
        that.previusGruppi();
        that.previusSottogruppi();
        that.getMaxIndex();
        that.save5();
        that.saveOther5();
        
        if(that.articoli!=null && that.articoli.size()!=0)
        {

            that.saveOther5();
            that.save5();
            
            //30/10/2012:Aborsani: aggiornato metodo di test per coprire metodo ws
        	VariabiliStatiche.uncallWs = false;
            that.articoli.get(0).Z_Selezionato__c = true;
            that.saveOther5();
            that.save5();
            //30/10/2012:Aborsani: aggiornato metodo di test per coprire metodo ws
        	VariabiliStatiche.uncallWs = true;
//MIRKOSIMONE
//that.nextArticoli();
//that.prevArticoli();  
        	that.saveOther5();
            that.save5();
            
            that.getMaxIndex();            
        }
        
        that.cancel();
        
        Test.stopTest();
    }
    
   /* 31/08/2010:ABorsani: spostato metodo dalla classe SelezioneArticoliMO2
   	* 
    * CONDIZIONI DI COPERTURA
    *
    * - esistenza di almeno 2 trattativa correttamente compilate non approvate. Una su famiglia e una su articolo
    * - gerarchia prodotti caricata
    */
    //30/10/2012:Aborsani: aggiornato metodo di test per coprire metodo ws
   //30/10/2012:Aborsani: aggiornato metodo di test per coprire metodo ws
    public static testmethod void test_SelezioneArticoliMO2()
    {   
        //Opportunity opp1 = [Select o.Z_Tipo_Negoziazione__c, o.Z_Tipo_MDN__c, o.Z_Stato_Approvazione__c, o.Z_Sede_Invio_Materiale_Omaggio__c, o.Z_Recupero_effettivo__c, o.Z_Recupero_Stimato__c, o.Z_Modalita_di_recupero__c, o.Z_Macrocategoria__c, o.Z_MOimpegnato__c, o.Z_MKO__c, o.Z_MKO4__c, o.Z_MKO3__c, o.Z_MKO2__c, o.Z_ID_Cliente__c, o.Z_GGRiferimento__c, o.Z_Fatturato_Target__c, o.Z_Fatturato_Effettivo__c, o.Z_Famiglia_Articolo__c, o.Z_Controllo__c, o.Z_Cliente_Sede__c, o.Z_Categoria__c, o.Z_Canale__c, o.Type, o.SystemModstamp, o.StageName, o.RecordTypeId, o.Probability, o.Pricebook2Id, o.OwnerId, o.NextStep, o.Name, o.LeadSource, o.LastModifiedDate, o.LastModifiedById, o.LastActivityDate, o.IsWon, o.IsDeleted, o.IsClosed, o.Id, o.HasOpportunityLineItem, o.ForecastCategoryName, o.ForecastCategory, o.FiscalYear, o.FiscalQuarter, o.Fiscal, o.Description, o.CreatedDate, o.CreatedById, o.CloseDate, o.Amount, o.AccountId From Opportunity o Where o.Z_Famiglia_Articolo__c='Famiglia' LIMIT 1];
        //Opportunity opp2 = [Select o.Z_Tipo_Negoziazione__c, o.Z_Tipo_MDN__c, o.Z_Stato_Approvazione__c, o.Z_Sede_Invio_Materiale_Omaggio__c, o.Z_Recupero_effettivo__c, o.Z_Recupero_Stimato__c, o.Z_Modalita_di_recupero__c, o.Z_Macrocategoria__c, o.Z_MOimpegnato__c, o.Z_MKO__c, o.Z_MKO4__c, o.Z_MKO3__c, o.Z_MKO2__c, o.Z_ID_Cliente__c, o.Z_GGRiferimento__c, o.Z_Fatturato_Target__c, o.Z_Fatturato_Effettivo__c, o.Z_Famiglia_Articolo__c, o.Z_Controllo__c, o.Z_Cliente_Sede__c, o.Z_Categoria__c, o.Z_Canale__c, o.Type, o.SystemModstamp, o.StageName, o.RecordTypeId, o.Probability, o.Pricebook2Id, o.OwnerId, o.NextStep, o.Name, o.LeadSource, o.LastModifiedDate, o.LastModifiedById, o.LastActivityDate, o.IsWon, o.IsDeleted, o.IsClosed, o.Id, o.HasOpportunityLineItem, o.ForecastCategoryName, o.ForecastCategory, o.FiscalYear, o.FiscalQuarter, o.Fiscal, o.Description, o.CreatedDate, o.CreatedById, o.CloseDate, o.Amount, o.AccountId From Opportunity o Where o.Z_Famiglia_Articolo__c='Articolo' LIMIT 1];
        
        Trattativa__c trat1 = [Select Tipo_Trattativa__c, Sede_Invio_MO_NC__c, Recupero_effettivo__c, Recupero_Stimato__c, Modalita_recupero__c, Approvatore_MKO1__c, Approvatore_MKO4__c, Approvatore_MKO3__c, Approvatore_MKO2__c, Cliente__c, GG_Punto_Vendita__c, Fatturato_Target__c, Fatturato_Effettivo__c, Famiglia_Articolo__c, Canale__c, Fase__c, RecordTypeId, OwnerId, Name From Trattativa__c Where Famiglia_Articolo__c='Famiglia' LIMIT 1];
        Trattativa__c trat2 = [Select Tipo_Trattativa__c, Sede_Invio_MO_NC__c, Recupero_effettivo__c, Recupero_Stimato__c, Modalita_recupero__c, Approvatore_MKO1__c, Approvatore_MKO4__c, Approvatore_MKO3__c, Approvatore_MKO2__c, Cliente__c, GG_Punto_Vendita__c, Fatturato_Target__c, Fatturato_Effettivo__c, Famiglia_Articolo__c, Canale__c, Fase__c, RecordTypeId, OwnerId, Name From Trattativa__c Where Famiglia_Articolo__c='Articolo' LIMIT 1];
        
        PageReference pageRef = Page.ArtMO_SelProdotti;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('IdTrattativa', trat1.Id);
        
        SelezioneArticoliMO2 that = new SelezioneArticoliMO2();
        
        //Genero messaggio di errore
        that.saveOther();
        that.save();
        
        that.prodInfo = 'BT';
        that.trattativa = trat2;
        that.findProdotti();
        
        that.prodInfo = 'LG';
        that.trattativa = trat1;
        that.findProdotti();
        
        
        that.prodottiTrovati = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_Confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
                                From Product2 p
                                Where p.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and p.IsActive=true LIMIT 30];
        


        //Creazione di un prodotto di tipo Macrofamiglia
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        macrofamiglia.Z_MDN__c = trat1.Tipo_Trattativa__c;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = trat1.Tipo_Trattativa__c;
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = trat1.Tipo_Trattativa__c;
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat1.Tipo_Trattativa__c;
        insert articolo;

		
		
        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;


        Pricebook2 customPB = new Pricebook2(Name='RR-3101', isActive=true);
        insert customPB;

        PricebookEntry customPBE = new PricebookEntry();
        customPBE.IsActive = articolo.IsActive;
        customPBE.Pricebook2Id = customPB.Id;
        customPBE.Product2Id = articolo.Id;
        customPBE.UnitPrice = 0;
        insert customPBE;
	
		Test.startTest();
		
        Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'righe';
        mdnRighe.Trattativa__c = trat1.Id;
        mdnRighe.Z_Prodotto__c = articolo.Id;
        //mdnRighe.Z_Macrofamiglia__c = macrofamiglia.Id;
        //mdnRighe.Z_Gruppo__c = gruppop.Id;
        //mdnRighe.Z_GG_Rif__c = opp.AccountId;
        mdnRighe.Z_Contributo__c = 200;
        mdnRighe.Z_NC_Oneshot__c = 'causale';
        mdnRighe.Z_Conflpadrefiglio__c = false;
        mdnRighe.Z_Da_Approvare__c = false;
        mdnRighe.Z_Articolo__c = false;
        insert mdnRighe;
        
    /*    Z_Listino__c listino = new Z_Listino__c();
        listino.Name='Test';
        listino.Z_Listino__c=Test.getStandardPricebookId();
        insert listino;*/


        that.saveOther();
		Test.stopTest();
		
        Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Cod_ArtMO__c = '10';
        artPrev.Z_Righe_MDN__c = mdnRighe.Id;
        artPrev.Trattativa__c = trat1.Id;
        artPrev.Z_Prodotto__c = articolo.Id;
        artPrev.Name = 'riga.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10;
        artPrev.Z_Articolo_solo_omaggio__c = true;
        artPrev.Z_MO_impegnato__c = 100;
        artPrev.Z_MO_per_CF__c = 120;
        insert artPrev;

        
        //Genero messaggio di errore perché non ho selezionato alcun prodotto
        
        that.save();
		
		
        for(Product2 p: that.prodottiTrovati)
            p.Z_Selezionato__c = true;
		
        //30/10/2012:Aborsani: aggiornato metodo di test per coprire metodo ws
        VariabiliStatiche.uncallWs = false;
        that.saveOther();
        that.save();
		
        //30/10/2012:Aborsani: aggiornato metodo di test per coprire metodo ws
        VariabiliStatiche.uncallWs = true;
        VariabiliStatiche.stopCalloutWsSconti = true;
        that.saveOther();
        that.save();
          
        that.cancel();
    }
    
    
   // 31/08/2010:ABorsani: spostato metodo di test dalla classe SelezioneProdotti
   //
   // CONDIZIONI DI COPERTURA
   //
   // - esistenza di almeno 2 trattativa correttamente compilate non approvate. Una su famiglia e una su articolo
   // - gerarchia prodotti caricata
   //
   //30/10/2012:ABorsani: aggiornato metodo di test
    public static testmethod void test_SelezioneProdotti()
    {   
        //Opportunity opp1 = [Select o.Z_Tipo_Negoziazione__c, o.Z_Tipo_MDN__c, o.Z_Stato_Approvazione__c, o.Z_Sede_Invio_Materiale_Omaggio__c, o.Z_Recupero_effettivo__c, o.Z_Recupero_Stimato__c, o.Z_Modalita_di_recupero__c, o.Z_Macrocategoria__c, o.Z_MOimpegnato__c, o.Z_MKO__c, o.Z_MKO4__c, o.Z_MKO3__c, o.Z_MKO2__c, o.Z_ID_Cliente__c, o.Z_GGRiferimento__c, o.Z_Fatturato_Target__c, o.Z_Fatturato_Effettivo__c, o.Z_Famiglia_Articolo__c, o.Z_Controllo__c, o.Z_Cliente_Sede__c, o.Z_Categoria__c, o.Z_Canale__c, o.Type, o.SystemModstamp, o.StageName, o.RecordTypeId, o.Probability, o.Pricebook2Id, o.OwnerId, o.NextStep, o.Name, o.LeadSource, o.LastModifiedDate, o.LastModifiedById, o.LastActivityDate, o.IsWon, o.IsDeleted, o.IsClosed, o.Id, o.HasOpportunityLineItem, o.ForecastCategoryName, o.ForecastCategory, o.FiscalYear, o.FiscalQuarter, o.Fiscal, o.Description, o.CreatedDate, o.CreatedById, o.CloseDate, o.Amount, o.AccountId From Opportunity o Where o.Z_Famiglia_Articolo__c='Famiglia' LIMIT 1];
        //Opportunity opp2 = [Select o.Z_Tipo_Negoziazione__c, o.Z_Tipo_MDN__c, o.Z_Stato_Approvazione__c, o.Z_Sede_Invio_Materiale_Omaggio__c, o.Z_Recupero_effettivo__c, o.Z_Recupero_Stimato__c, o.Z_Modalita_di_recupero__c, o.Z_Macrocategoria__c, o.Z_MOimpegnato__c, o.Z_MKO__c, o.Z_MKO4__c, o.Z_MKO3__c, o.Z_MKO2__c, o.Z_ID_Cliente__c, o.Z_GGRiferimento__c, o.Z_Fatturato_Target__c, o.Z_Fatturato_Effettivo__c, o.Z_Famiglia_Articolo__c, o.Z_Controllo__c, o.Z_Cliente_Sede__c, o.Z_Categoria__c, o.Z_Canale__c, o.Type, o.SystemModstamp, o.StageName, o.RecordTypeId, o.Probability, o.Pricebook2Id, o.OwnerId, o.NextStep, o.Name, o.LeadSource, o.LastModifiedDate, o.LastModifiedById, o.LastActivityDate, o.IsWon, o.IsDeleted, o.IsClosed, o.Id, o.HasOpportunityLineItem, o.ForecastCategoryName, o.ForecastCategory, o.FiscalYear, o.FiscalQuarter, o.Fiscal, o.Description, o.CreatedDate, o.CreatedById, o.CloseDate, o.Amount, o.AccountId From Opportunity o Where o.Z_Famiglia_Articolo__c='Articolo' LIMIT 1];
        
        Trattativa__c trat1 = [Select Sede_Invio_MO_NC__c, Recupero_effettivo__c, Recupero_Stimato__c, Modalita_recupero__c, Approvatore_MKO1__c, Approvatore_MKO4__c, Approvatore_MKO3__c, Approvatore_MKO2__c, Cliente__c, GG_Punto_Vendita__c, Fatturato_Target__c, Fatturato_Effettivo__c, Famiglia_Articolo__c, Canale__c, Fase__c, RecordTypeId, OwnerId, Name From Trattativa__c Where Famiglia_Articolo__c='Famiglia' LIMIT 1];
        //MIRKO COMMENTATO PER PROD
        //Trattativa__c trat2 = [Select Sede_Invio_MO_NC__c, Recupero_effettivo__c, Recupero_Stimato__c, Modalita_recupero__c, Approvatore_MKO1__c, Approvatore_MKO4__c, Approvatore_MKO3__c, Approvatore_MKO2__c, Cliente__c, GG_Punto_Vendita__c, Fatturato_Target__c, Fatturato_Effettivo__c, Famiglia_Articolo__c, Canale__c, Fase__c, RecordTypeId, OwnerId, Name From Trattativa__c Where Famiglia_Articolo__c='Articolo'  AND Tipo_Trattativa__c = '09' LIMIT 1];
        
        PageReference pageRef = Page.selezioneProdotti2;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('IdTrattativa', trat1.Id);
        
        selezioneProdotti that = new selezioneProdotti();
        
        that.getMacroFam();
        
        Product2 macrofamiglia = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
                                 From Product2 p
                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA LIMIT 1];              
        ApexPages.currentPage().getParameters().put('idMacrofamiglia', macrofamiglia.Id);
        that.findFamiglie();
        
        Product2 squadra = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
                                 From Product2 p
                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_SQUADRA LIMIT 1];                
        ApexPages.currentPage().getParameters().put('idFamiglia', squadra.Id);
        that.findGruppi();
        
        Product2 gruppo = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
                                 From Product2 p
                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_GRUPPO LIMIT 1];                 
        ApexPages.currentPage().getParameters().put('idGruppo', gruppo.Id);
        that.findSottogruppi();
        
        Boolean trovato = false;
        Product2 sottogruppo = new Product2();
        /*
        while(!trovato)
        {
	        sottogruppo = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
	                                 From Product2 p
	                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO LIMIT 1];
	        Integer num = [Select count() From Product2 Where Z_Sottogruppo__c = :sottogruppo.id];
	        
	        if(num<300)
	        	trovato = true;
        }  
        */

        List<Product2> sottogruppoList = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, 
                                            p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, 
                                            p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c,
                                            (select id from articoli__r limit 300)
                                     From Product2 p
                                     Where p.RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO limit 50];
        for(Product2 sotGruppo: sottogruppoList){
            if(!sotGruppo.articoli__r.isEmpty() && sotGruppo.articoli__r.size()<300){
                sottogruppo = sotGruppo;
                break;
            }
        }
	
		Test.startTest();
		
        ApexPages.currentPage().getParameters().put('idSottogruppo', sottogruppo.Id);
        that.findArticoli();
        
        that.previusMacrofamiglie();
        that.previusFamiglie();
        that.previusGruppi();
        that.previusSottogruppi();

        
        if(that.macrofamiglie!=null && that.macrofamiglie.size()!=0)
        {
            that.saveOther1();
            that.save1();
            that.macrofamiglie.get(0).Z_Selezionato__c = true;
            
            //30/10/2012:Aborsani: aggiornato metodo di test per coprire metodo ws
            VariabiliStatiche.uncallWs = false;
            that.saveOther1();
            that.save1();
            VariabiliStatiche.uncallWs = true;
            that.saveOther1();
            that.save1();
        }
        
        if(that.famiglie!=null && that.famiglie.size()!=0)
        {
            that.saveOther2();
            that.save2();
            that.famiglie.get(0).Z_Selezionato__c = true;
            that.saveOther2();
            that.save2();
        }
        that.save5();
        that.saveOther5();
        that.cancel();
	
		Test.stopTest();
    }
    
  /* 31/08/2010:ABorsani: metodo di test spostato dalla classe SelezioneProdotti2
   *
   * CONDIZIONI DI COPERTURA
   *
   * - esistenza di almeno 2 trattativa correttamente compilate non approvate. Una su famiglia e una su articolo
   * - gerarchia prodotti caricata
   */
   //30/10/2012:ABorsani: aggiornato metodo di test
    public static testmethod void test_SelezioneProdotti2()
    {   
    	
    	//Creazione cliente		
		Account acc = TestMethod_Data.createAccount();
		acc.Z_Macrocategoria__c=Cost.MACROCAT_GG;
		acc.Z_Region__c='01';
		insert acc;
		
		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);
		
		List<Trattativa__c> listTratt= new List <Trattativa__c>();
		List<Z_Righe_MDN__c> listRighe= new List <Z_Righe_MDN__c>();
		
		//Creazione Trattativa 07 in Materiale Omaggio per Famiglia
		/*Opportunity oppty07_Fam = TestMethod_Data.createOppty07(Cost.FAMIGLIA);
		oppty07_Fam.AccountId = acc.Id;
		oppty07_Fam.Z_GGRiferimento__c=acc.id;
		oppty07_Fam.Z_Modalita_di_recupero__c=Cost.MR01;
		oppty07_Fam.Z_Sede_Invio_Materiale_Omaggio__c=acc.Id;
		listTratt.add(oppty07_Fam);*/
        
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 1];
        
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '02';
        tratt.Famiglia_Articolo__c='Articolo';
        tratt.Tipo_Trattativa__c = '10';
        tratt.Modalita_Recupero__c='MR06';
        tratt.Motivo_Spesa__c = '22';
        tratt.Canale__c = 'Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2024';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Periodo_Dal__c=System.today();
        tratt.Periodo_Al__c=System.today().addDays(1);
        listTratt.add(tratt);
		
		//Creazione Trattativa 07 in Materiale Omaggio per Articolo
		/*Opportunity oppty07_Art 				= TestMethod_Data.createOppty07(Cost.ARTICOLO);
		oppty07_Art.AccountId 					= acc.Id;
		oppty07_Art.Z_GGRiferimento__c			= acc.id;
		oppty07_Art.Z_Modalita_di_recupero__c	= Cost.MR01;
		oppty07_Art.Z_Sede_Invio_Materiale_Omaggio__c = acc.Id;*/

        //BICSWITCHON 23/07/2020
        /*Trattativa__c tratt2 = new Trattativa__c();
        tratt2.Fase__c = '02';
        tratt2.Famiglia_Articolo__c='Articolo';
        tratt2.Tipo_Trattativa__c = '07';
        tratt2.Modalita_Recupero__c='MR01';
        tratt2.Motivo_Spesa__c = '22';
        tratt2.Canale__c = 'Sell out';
        tratt2.Descrizione__c='Test';
        tratt2.Cliente__c=acc.Id;
        tratt2.Sede_Invio_MO_NC__c = acc.Id;
        tratt2.Anno_Dal__c='2019';
        tratt2.Anno_Al__c='2024';
        tratt2.Mese_Al__c='11';
        tratt2.Mese_Dal__c='11';
        tratt2.RecordTypeId=listRt[0].Id;
        tratt2.GG_Punto_Vendita__c = acc.Id;
        listTratt.add(tratt2);*/
		
		//Creazione Trattativa 04 in Materiale Omaggio per Famiglia
		/*Opportunity oppty04_Fam 				= TestMethod_Data.createOppty04(Cost.FAMIGLIA);
		oppty04_Fam.AccountId 					= acc.Id;
		oppty04_Fam.Z_Modalita_di_recupero__c	= Cost.MR01;
		oppty04_Fam.Z_Sede_Invio_Materiale_Omaggio__c = acc.Id;
		listTratt.add(oppty04_Fam);*/
        
        Trattativa__c tratt3 = new Trattativa__c();
        tratt3.Fase__c = '02';
        tratt3.Famiglia_Articolo__c='Famiglia';
        tratt3.Tipo_Trattativa__c = '04';
        tratt3.Modalita_Recupero__c='MR01';
        tratt3.Motivo_Spesa__c = '07';
        tratt3.Canale__c = 'Sell in';
        tratt3.Descrizione__c='Test';
        tratt3.Cliente__c=acc.Id;
        tratt3.Sede_Invio_MO_NC__c = acc.Id;
        tratt3.Anno_Dal__c='2019';
        tratt3.Anno_Al__c='2024';
        tratt3.Mese_Al__c='11';
        tratt3.Mese_Dal__c='11';
        tratt3.RecordTypeId=listRt[0].Id;
        tratt3.GG_Punto_Vendita__c = acc.Id;
        tratt3.Periodo_Dal__c=System.today();
        tratt3.Periodo_Al__c=System.today().addDays(1);
        listTratt.add(tratt3);
		
		//Creazione Trattativa 04 in Materiale Omaggio per Articolo
		/*Opportunity oppty04_Art 				= TestMethod_Data.createOppty04(Cost.ARTICOLO);
		oppty04_Art.AccountId 					= acc.Id;
		oppty04_Art.Z_Modalita_di_recupero__c	= Cost.MR01;
		oppty04_Art.Z_Sede_Invio_Materiale_Omaggio__c = acc.Id;
		listTratt.add(oppty04_Art);*/
		
        Trattativa__c tratt4 = new Trattativa__c();
        tratt4.Fase__c = '02';
        tratt4.Famiglia_Articolo__c='Articolo';
        tratt4.Tipo_Trattativa__c = '04';
        tratt4.Modalita_Recupero__c='MR01';
        tratt4.Motivo_Spesa__c = '07';
        tratt4.Canale__c = 'Sell in';
        tratt4.Descrizione__c='Test';
        tratt4.Cliente__c=acc.Id;
        tratt4.Sede_Invio_MO_NC__c = acc.Id;
        tratt4.Anno_Dal__c='2019';
        tratt4.Anno_Al__c='2024';
        tratt4.Mese_Al__c='11';
        tratt4.Mese_Dal__c='11';
        tratt4.RecordTypeId=listRt[0].Id;
        tratt4.GG_Punto_Vendita__c = acc.Id;
        tratt4.Periodo_Dal__c=System.today();
        tratt4.Periodo_Al__c=System.today().addDays(1);
        listTratt.add(tratt4);
        
		insert listTratt;
		
		//Creazione di un prodotto di tipo Macrofamiglia
		Product2 macrofamiglia = new Product2();
		macrofamiglia.Name = 'My Macrofamiglia';
		macrofamiglia.ProductCode = 'CIV.';
		macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
		macrofamiglia.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		macrofamiglia.IsActive = true;
		insert macrofamiglia;
		
		List<Product2> listSquadre = new List<Product2>();
		
		//Creazione di un prodotto di tipo Squadra
		Product2 squadra = new Product2();
		squadra.Name = 'My Squadra';
		squadra.ProductCode = 'CIV.-10';
		squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
		squadra.Z_Macrofamiglia__c = macrofamiglia.id;
		squadra.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		squadra.IsActive = true;
		listSquadre.add(squadra);
		
		//Creazione di un'altra squadra
		squadra = new Product2();
		squadra.Name = 'My Squadra 2';
		squadra.ProductCode = 'CIV.-20';
		squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
		squadra.Z_Macrofamiglia__c = macrofamiglia.id;
		squadra.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		squadra.IsActive = true;
		listSquadre.add(squadra);
		
		insert listSquadre;
		
		//Creazione di un gruppo
		Product2 gruppo = new Product2();
		gruppo.Name = 'My Gruppo';
		gruppo.ProductCode = 'CIV.-20-1';
		gruppo.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
		gruppo.Z_Macrofamiglia__c = macrofamiglia.id;
		gruppo.Z_Squadra__c = squadra.id;
		gruppo.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		gruppo.IsActive = true;
		insert gruppo;
		
		//Creazione di un sottogruppo
		Product2 sottogruppo = new Product2();
		sottogruppo.Name = 'My Sottogruppo';
		sottogruppo.ProductCode = 'CIV.-20-1-1';
		sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
		sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
		sottogruppo.Z_Squadra__c = squadra.id;
		sottogruppo.Z_Gruppo__c = gruppo.id;
		sottogruppo.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		sottogruppo.IsActive = true;
		insert sottogruppo;
		
		//Creazione di un articolo
		List<Product2> listArticoli = new List<Product2>();
		Product2 articolo = new Product2();
		articolo.Name = 'My Articolo';
		articolo.ProductCode = '12345';
		articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
		articolo.Z_Macrofamiglia__c = macrofamiglia.id;
		articolo.Z_Squadra__c = squadra.id;
		articolo.Z_Gruppo__c = gruppo.id;
		articolo.Z_Sottogruppo__c = sottogruppo.id;
		articolo.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		articolo.IsActive = true;
		insert articolo;
		
		/*
		//Inserimento scontistica per il cliente sui prodotti
		List<Z_Scontistica_GG__c> listSconti = new List<Z_Scontistica_GG__c>();
		
		Z_Scontistica_GG__c scontoMacroFam = new Z_Scontistica_GG__c();
		scontoMacroFam.Z_Sconto__c = 15;
		scontoMacroFam.Z_Prodotto__c = macrofamiglia.Id;
		scontoMacroFam.Z_Cliente__c = acc.Id;
		listSconti.add(scontoMacroFam);
		
		Z_Scontistica_GG__c scontoSquadra = new Z_Scontistica_GG__c();
		scontoSquadra.Z_Sconto__c = 8;
		scontoSquadra.Z_Prodotto__c = squadra.Id;
		scontoSquadra.Z_Cliente__c = acc.Id;
		listSconti.add(scontoSquadra);
		
		insert listSconti;
		*/
	
		Test.startTest();
		
		PageReference pageRef = Page.selezioneProdotti2;
        Test.setCurrentPage(pageRef);
        
        //Genero un'eccezione
        selezioneProdotti2 that = new selezioneProdotti2();
        
        //Accedo in modo corretto sulla pagina con la trattativa su famiglia
        ApexPages.currentPage().getParameters().put('IdTrattativa', tratt.Id);
        that = new selezioneProdotti2();
        
        //Genero un messaggio di errore
        that.prodInfo = 'M';
        that.findProdotti();
        
        //Genero dei messaggi di errore perchè non ho trovato alcun prodotto
        that.saveOther();
        that.save();
        
             
        //Ricerco correttamente il prodotto
		//that.prodInfo = 'My*';
		that.prodInfo = 'My Squadra';
        that.findProdotti();
        
        //Genero dei messaggi di errore perchè non ho trovato alcun prodotto
        that.saveOther();
        that.save();
        
        List<Product2> listProdFam = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_Confezione__c, Z_Costo_Produzione__c, Z_Sottogruppo__c, Z_Gruppo__c, 
											Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c
									  From Product2
									 Where RecordTypeId<>:Cost.RECORD_TYPE_ARTICOLO and IsActive=true LIMIT 1];
									 
        that.prodottiTrovati = listProdFam;
        
                      
        //Genero dei messaggi di errore perchè non ho selezionato il prodotto
        that.saveOther();
        that.save();
        
        //******** VERIFICO LA COPERTURA DEL METODO SAVEOTHER CON UNA TRATTATIVA ********
        //Seleziono il primo prodotto e salvo
        that.prodottiTrovati.get(0).Z_Selezionato__c = true;
        that.saveOther();

		//******** VERIFICO LA COPERTURA DEL METODO SAVE CON UN'ALTRA TRATTATIVA ********
		
    	//Accedo in modo corretto sulla pagina con la trattativa su articolo
        //ApexPages.currentPage().getParameters().put('IdTrattativa', tratt2.Id);
        that = new selezioneProdotti2();
        
		that.prodInfo = 'My';
        that.findProdotti();
        
        List<Product2> listProdArt = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_Confezione__c, Z_Costo_Produzione__c, Z_Sottogruppo__c, Z_Gruppo__c, 
											Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c
									  From Product2
									  Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true LIMIT 1];
									  
        //Seleziono i prodotti trovati ed effettuo il salvataggio sulla trattativa
        that.prodottiTrovati = listProdArt;
        
        //Seleziono il primo prodotto e salvo
        that.prodottiTrovati.get(0).Z_Selezionato__c = true;
        that.save();
		
		//Eseguo il metodo
		that.cancel();
		
		
		//**** COPRO LA CLASSE WS_SCONTI MANAGER per trattative di sell IN *****
		ApexPages.currentPage().getParameters().put('IdTrattativa', tratt3.Id);
        that = new selezioneProdotti2();
        
		that.prodInfo = 'My';
        that.findProdotti();
        
        //Seleziono i prodotti trovati ed effettuo il salvataggio sulla trattativa
        that.prodottiTrovati = listProdFam;
        
        //Seleziono il primo prodotto e salvo
        that.prodottiTrovati.get(0).Z_Selezionato__c = true;
        that.saveOther();
        
        //Ripeto l'operazione evitando di chiamare il ws, per aumentare la copertura della classe SelezioneProdotti2
        VariabiliStatiche.uncallWs = true;
		that.saveOther();
		VariabiliStatiche.uncallWs = false;
		
		//**** TRATTAIVA DI SELLIN PER ARTICOLO
		ApexPages.currentPage().getParameters().put('IdTrattativa', tratt4.Id);
        that = new selezioneProdotti2();
        
		that.prodInfo = 'My';
        that.findProdotti();
        
        //Seleziono i prodotti trovati ed effettuo il salvataggio sulla trattativa
        that.prodottiTrovati = listProdArt;
        
        //Seleziono il primo prodotto e salvo
        that.prodottiTrovati.get(0).Z_Selezionato__c = true;
         //Ripeto l'operazione evitando di chiamare il ws, per aumentare la copertura della classe SelezioneProdotti2
        VariabiliStatiche.uncallWs = true;
		that.save();
		VariabiliStatiche.uncallWs = false;
	
		Test.stopTest();
		
    }
    public static testmethod void test_SelezioneProdotti2eMezzo()
    {   
    	
    	//Creazione cliente		
		Account acc = TestMethod_Data.createAccount();
		acc.Z_Macrocategoria__c=Cost.MACROCAT_GG;
		acc.Z_Region__c='01';
		insert acc;
		
		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);
		
		List<Trattativa__c> listTratt= new List <Trattativa__c>();
		List<Z_Righe_MDN__c> listRighe= new List <Z_Righe_MDN__c>();
        
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 1];
        //BICSWITCHON 23/07/2020
        /*Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '02';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '07';
        tratt.Modalita_Recupero__c='MR01';
        tratt.Motivo_Spesa__c = '22';
        tratt.Canale__c = 'Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2024';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = acc.Id;
        listTratt.add(tratt);
        
        Trattativa__c tratt2 = new Trattativa__c();
        tratt2.Fase__c = '02';
        tratt2.Famiglia_Articolo__c='Articolo';
        tratt2.Tipo_Trattativa__c = '07';
        tratt2.Modalita_Recupero__c='MR01';
        tratt2.Motivo_Spesa__c = '22';
        tratt2.Canale__c = 'Sell out';
        tratt2.Descrizione__c='Test';
        tratt2.Cliente__c=acc.Id;
        tratt2.Sede_Invio_MO_NC__c = acc.Id;
        tratt2.Anno_Dal__c='2019';
        tratt2.Anno_Al__c='2024';
        tratt2.Mese_Al__c='11';
        tratt2.Mese_Dal__c='11';
        tratt2.RecordTypeId=listRt[0].Id;
        tratt2.GG_Punto_Vendita__c = acc.Id;
        listTratt.add(tratt2);*/
        
        Trattativa__c tratt3 = new Trattativa__c();
        tratt3.Fase__c = '02';
        tratt3.Famiglia_Articolo__c='Famiglia';
        tratt3.Tipo_Trattativa__c = '04';
        tratt3.Modalita_Recupero__c='MR01';
        tratt3.Motivo_Spesa__c = '07';
        tratt3.Canale__c = 'Sell in';
        tratt3.Descrizione__c='Test';
        tratt3.Cliente__c=acc.Id;
        tratt3.Sede_Invio_MO_NC__c = acc.Id;
        tratt3.Anno_Dal__c='2019';
        tratt3.Anno_Al__c='2024';
        tratt3.Mese_Al__c='11';
        tratt3.Mese_Dal__c='11';
        tratt3.RecordTypeId=listRt[0].Id;
        tratt3.GG_Punto_Vendita__c = acc.Id;
        tratt3.Periodo_Dal__c=System.today();
        tratt3.Periodo_Al__c=System.today().addDays(1);
        listTratt.add(tratt3);
		
        Trattativa__c tratt4 = new Trattativa__c();
        tratt4.Fase__c = '02';
        tratt4.Famiglia_Articolo__c='Articolo';
        tratt4.Tipo_Trattativa__c = '12';
        tratt4.Modalita_Recupero__c='MR04';
        tratt4.Motivo_Spesa__c = '07';
        tratt4.Canale__c = 'Sell out';
        tratt4.Descrizione__c='Test';
        tratt4.Cliente__c=acc.Id;
        tratt4.Sede_Invio_MO_NC__c = acc.Id;
        tratt4.Anno_Dal__c='2019';
        tratt4.Anno_Al__c='2024';
        tratt4.Mese_Al__c='11';
        tratt4.Mese_Dal__c='11';
        tratt4.RecordTypeId=listRt[0].Id;
        tratt4.GG_Punto_Vendita__c = acc.Id;
        tratt4.Periodo_Dal__c=System.today();
        tratt4.Periodo_Al__c=System.today().addDays(1);
        listTratt.add(tratt4);
        
		insert listTratt;
		
		//Creazione di un prodotto di tipo Macrofamiglia
		Product2 macrofamiglia = new Product2();
		macrofamiglia.Name = 'My Macrofamiglia';
		macrofamiglia.ProductCode = 'CIV.';
		macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
		macrofamiglia.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		macrofamiglia.IsActive = true;
		insert macrofamiglia;
		
		List<Product2> listSquadre = new List<Product2>();
		
		//Creazione di un prodotto di tipo Squadra
		Product2 squadra = new Product2();
		squadra.Name = 'My Squadra';
		squadra.ProductCode = 'CIV.-10';
		squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
		squadra.Z_Macrofamiglia__c = macrofamiglia.id;
		squadra.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		squadra.IsActive = true;
		listSquadre.add(squadra);
		
		//Creazione di un'altra squadra
		squadra = new Product2();
		squadra.Name = 'My Squadra 2';
		squadra.ProductCode = 'CIV.-20';
		squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
		squadra.Z_Macrofamiglia__c = macrofamiglia.id;
		squadra.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		squadra.IsActive = true;
		listSquadre.add(squadra);
		
		insert listSquadre;
		
		//Creazione di un gruppo
		Product2 gruppo = new Product2();
		gruppo.Name = 'My Gruppo';
		gruppo.ProductCode = 'CIV.-20-1';
		gruppo.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
		gruppo.Z_Macrofamiglia__c = macrofamiglia.id;
		gruppo.Z_Squadra__c = squadra.id;
		gruppo.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		gruppo.IsActive = true;
		insert gruppo;
		
		//Creazione di un sottogruppo
		Product2 sottogruppo = new Product2();
		sottogruppo.Name = 'My Sottogruppo';
		sottogruppo.ProductCode = 'CIV.-20-1-1';
		sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
		sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
		sottogruppo.Z_Squadra__c = squadra.id;
		sottogruppo.Z_Gruppo__c = gruppo.id;
		sottogruppo.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		sottogruppo.IsActive = true;
		insert sottogruppo;
		
		//Creazione di un articolo
		List<Product2> listArticoli = new List<Product2>();
		Product2 articolo = new Product2();
		articolo.Name = 'My Articolo';
		articolo.ProductCode = '12345';
		articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
		articolo.Z_Macrofamiglia__c = macrofamiglia.id;
		articolo.Z_Squadra__c = squadra.id;
		articolo.Z_Gruppo__c = gruppo.id;
		articolo.Z_Sottogruppo__c = sottogruppo.id;
		articolo.Z_MDN__c = Cost.NEGOZIAZIONE_07;
		articolo.IsActive = true;
		insert articolo;
		
		PageReference pageRef = Page.selezioneProdotti2;
        Test.setCurrentPage(pageRef);
        
        //Genero un'eccezione
        selezioneProdotti2 that = new selezioneProdotti2();
        
        //Accedo in modo corretto sulla pagina con la trattativa su famiglia
        //BICSWITCHON 23/07/2020
        //ApexPages.currentPage().getParameters().put('IdTrattativa', tratt.Id);
        that = new selezioneProdotti2();
        
        //Genero un messaggio di errore
        that.prodInfo = 'M';
        that.findProdotti();
        
        //Genero dei messaggi di errore perchè non ho trovato alcun prodotto
        that.saveOther();
        that.save();
        
             
        //Ricerco correttamente il prodotto
		//that.prodInfo = 'My*';
		that.prodInfo = 'My Squadra';
        that.findProdotti();
        
        //Genero dei messaggi di errore perchè non ho trovato alcun prodotto
        that.saveOther();
        that.save();
        
        List<Product2> listProdFam = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_Confezione__c, Z_Costo_Produzione__c, Z_Sottogruppo__c, Z_Gruppo__c, 
											Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c
									  From Product2
									 Where RecordTypeId<>:Cost.RECORD_TYPE_ARTICOLO and IsActive=true LIMIT 1];
									 
        that.prodottiTrovati = listProdFam;
        
                      
        //Genero dei messaggi di errore perchè non ho selezionato il prodotto
        that.saveOther();
        that.save();
        
        //******** VERIFICO LA COPERTURA DEL METODO SAVEOTHER CON UNA TRATTATIVA ********
        //Seleziono il primo prodotto e salvo
        that.prodottiTrovati.get(0).Z_Selezionato__c = true;
        that.saveOther();

		//******** VERIFICO LA COPERTURA DEL METODO SAVE CON UN'ALTRA TRATTATIVA ********
		
    	//Accedo in modo corretto sulla pagina con la trattativa su articolo
        //BICSWITCHON 23/07/2020
        //ApexPages.currentPage().getParameters().put('IdTrattativa', tratt2.Id);
        that = new selezioneProdotti2();
        
		that.prodInfo = 'My';
        that.findProdotti();
        
        List<Product2> listProdArt = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_Confezione__c, Z_Costo_Produzione__c, Z_Sottogruppo__c, Z_Gruppo__c, 
											Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c
									  From Product2
									  Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true LIMIT 1];
									  
        //Seleziono i prodotti trovati ed effettuo il salvataggio sulla trattativa
        that.prodottiTrovati = listProdArt;
        
        //Seleziono il primo prodotto e salvo
        that.prodottiTrovati.get(0).Z_Selezionato__c = true;
        that.save();
		
		//Eseguo il metodo
		that.cancel();
		
		Test.startTest();
		//Test.setMock(webserviceMock.class, new Mock_WS_Sconti());
        Test.setMock(webserviceMock.class, new Mock_WS_ScontiNew());
		//**** COPRO LA CLASSE WS_SCONTI MANAGER per trattative di sell IN *****
		ApexPages.currentPage().getParameters().put('IdTrattativa', tratt3.Id);
        that = new selezioneProdotti2();
        
		that.prodInfo = 'My';
        that.findProdotti();
        
        //Seleziono i prodotti trovati ed effettuo il salvataggio sulla trattativa
        that.prodottiTrovati = listProdFam;
        
        //Seleziono il primo prodotto e salvo
        that.prodottiTrovati.get(0).Z_Selezionato__c = true;
        that.saveOther();
        
        //Ripeto l'operazione evitando di chiamare il ws, per aumentare la copertura della classe SelezioneProdotti2
        VariabiliStatiche.uncallWs = true;
		that.saveOther();
		VariabiliStatiche.uncallWs = false;
		
		//**** TRATTAIVA DI SELLIN PER ARTICOLO
		ApexPages.currentPage().getParameters().put('IdTrattativa', tratt4.Id);
        that = new selezioneProdotti2();
        
		that.prodInfo = 'My';
        that.findProdotti();
        
        //Seleziono i prodotti trovati ed effettuo il salvataggio sulla trattativa
        that.prodottiTrovati = listProdArt;
        
        //Seleziono il primo prodotto e salvo
        that.prodottiTrovati.get(0).Z_Selezionato__c = true;
         //Ripeto l'operazione evitando di chiamare il ws, per aumentare la copertura della classe SelezioneProdotti2
        VariabiliStatiche.uncallWs = true;
		that.save();
		VariabiliStatiche.uncallWs = false;
		
    }

    public static testmethod void test_SelezioneProdotti3()
    {   
        //Opportunity opp1 = [Select o.Z_Tipo_Negoziazione__c, o.Z_Tipo_MDN__c, o.Z_Stato_Approvazione__c, o.Z_Sede_Invio_Materiale_Omaggio__c, o.Z_Recupero_effettivo__c, o.Z_Recupero_Stimato__c, o.Z_Modalita_di_recupero__c, o.Z_Macrocategoria__c, o.Z_MOimpegnato__c, o.Z_MKO__c, o.Z_MKO4__c, o.Z_MKO3__c, o.Z_MKO2__c, o.Z_ID_Cliente__c, o.Z_GGRiferimento__c, o.Z_Fatturato_Target__c, o.Z_Fatturato_Effettivo__c, o.Z_Famiglia_Articolo__c, o.Z_Controllo__c, o.Z_Cliente_Sede__c, o.Z_Categoria__c, o.Z_Canale__c, o.Type, o.SystemModstamp, o.StageName, o.RecordTypeId, o.Probability, o.Pricebook2Id, o.OwnerId, o.NextStep, o.Name, o.LeadSource, o.LastModifiedDate, o.LastModifiedById, o.LastActivityDate, o.IsWon, o.IsDeleted, o.IsClosed, o.Id, o.HasOpportunityLineItem, o.ForecastCategoryName, o.ForecastCategory, o.FiscalYear, o.FiscalQuarter, o.Fiscal, o.Description, o.CreatedDate, o.CreatedById, o.CloseDate, o.Amount, o.AccountId From Opportunity o Where o.Z_Famiglia_Articolo__c='Famiglia' LIMIT 1];
        //Opportunity opp2 = [Select o.Z_Tipo_Negoziazione__c, o.Z_Tipo_MDN__c, o.Z_Stato_Approvazione__c, o.Z_Sede_Invio_Materiale_Omaggio__c, o.Z_Recupero_effettivo__c, o.Z_Recupero_Stimato__c, o.Z_Modalita_di_recupero__c, o.Z_Macrocategoria__c, o.Z_MOimpegnato__c, o.Z_MKO__c, o.Z_MKO4__c, o.Z_MKO3__c, o.Z_MKO2__c, o.Z_ID_Cliente__c, o.Z_GGRiferimento__c, o.Z_Fatturato_Target__c, o.Z_Fatturato_Effettivo__c, o.Z_Famiglia_Articolo__c, o.Z_Controllo__c, o.Z_Cliente_Sede__c, o.Z_Categoria__c, o.Z_Canale__c, o.Type, o.SystemModstamp, o.StageName, o.RecordTypeId, o.Probability, o.Pricebook2Id, o.OwnerId, o.NextStep, o.Name, o.LeadSource, o.LastModifiedDate, o.LastModifiedById, o.LastActivityDate, o.IsWon, o.IsDeleted, o.IsClosed, o.Id, o.HasOpportunityLineItem, o.ForecastCategoryName, o.ForecastCategory, o.FiscalYear, o.FiscalQuarter, o.Fiscal, o.Description, o.CreatedDate, o.CreatedById, o.CloseDate, o.Amount, o.AccountId From Opportunity o Where o.Z_Famiglia_Articolo__c='Articolo' LIMIT 1];
        
        Trattativa__c trat1 = [Select Sede_Invio_MO_NC__c, Recupero_effettivo__c, Recupero_Stimato__c, Modalita_recupero__c, Approvatore_MKO1__c, Approvatore_MKO4__c, Approvatore_MKO3__c, Approvatore_MKO2__c, Cliente__c, GG_Punto_Vendita__c, Fatturato_Target__c, Fatturato_Effettivo__c, Famiglia_Articolo__c, Canale__c, Fase__c, RecordTypeId, OwnerId, Name From Trattativa__c Where Famiglia_Articolo__c='Famiglia' LIMIT 1];
        Trattativa__c trat2 = [Select Sede_Invio_MO_NC__c, Recupero_effettivo__c, Recupero_Stimato__c, Modalita_recupero__c, Approvatore_MKO1__c, Approvatore_MKO4__c, Approvatore_MKO3__c, Approvatore_MKO2__c, Cliente__c, GG_Punto_Vendita__c, Fatturato_Target__c, Fatturato_Effettivo__c, Famiglia_Articolo__c, Canale__c, Fase__c, RecordTypeId, OwnerId, Name From Trattativa__c Where Famiglia_Articolo__c='Articolo' LIMIT 1];
        
        PageReference pageRef = Page.selezioneProdotti2;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('IdTrattativa', trat1.Id);
        
        selezioneProdotti that = new selezioneProdotti();
        
        that.getMacroFam();
        
        Product2 macrofamiglia = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
                                 From Product2 p
                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA LIMIT 1];              
        ApexPages.currentPage().getParameters().put('idMacrofamiglia', macrofamiglia.Id);
        that.findFamiglie();
        
        Product2 squadra = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
                                 From Product2 p
                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_SQUADRA LIMIT 1];                
        ApexPages.currentPage().getParameters().put('idFamiglia', squadra.Id);
        that.findGruppi();
        
        Product2 gruppo = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c
                                 From Product2 p
                                 Where p.RecordTypeId=:Cost.RECORD_TYPE_GRUPPO LIMIT 1];                 
        ApexPages.currentPage().getParameters().put('idGruppo', gruppo.Id);
        that.findSottogruppi();
        
        Boolean trovato = false;
        Product2 sottogruppo = new Product2();

        List<Product2> sottogruppoList = [Select p.IsActive, p.Id, p.Z_MDN__c, p.Z_Selezionato__c, p.Z_Quantit_confezione__c, 
                                            p.Z_Costo_Produzione__c, p.Z_Sottogruppo__c, p.Z_Gruppo__c, p.Z_Squadra__c, p.Z_Macrofamiglia__c, 
                                            p.RecordTypeId, p.RecordType.Name, p.Description, p.ProductCode, p.Name, p.Z_Sconto_listino_GG__c,
                                            (select id from articoli__r limit 300)
                                     From Product2 p
                                     Where p.RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO limit 50];
        for(Product2 sotGruppo: sottogruppoList){
            if(!sotGruppo.articoli__r.isEmpty() && sotGruppo.articoli__r.size()<300){
                sottogruppo = sotGruppo;
                break;
            }
        }         
           
        ApexPages.currentPage().getParameters().put('idSottogruppo', sottogruppo.Id);
        that.findArticoli();
        
        that.previusMacrofamiglie();
        that.previusFamiglie();
        that.previusGruppi();
        that.previusSottogruppi();
        
        if(that.gruppi!=null && that.gruppi.size()!=0)
        {
            that.saveOther3();
            that.save3();
            that.gruppi.get(0).Z_Selezionato__c = true;
            that.saveOther3();
            that.save3();
        }
        if(that.sottogruppi!=null && that.sottogruppi.size()!=0)
        {
            that.saveOther4();
            that.save4();
            that.sottogruppi.get(0).Z_Selezionato__c = true;
            that.saveOther4();
            that.save4();
        }
        if(that.articoli!=null && that.articoli.size()!=0)
        {
            that.saveOther5();
            that.save5();
            that.articoli.get(0).Z_Selezionato__c = true;
            that.saveOther5();
            that.save5();
        }
        
        that.cancel();
    }
}