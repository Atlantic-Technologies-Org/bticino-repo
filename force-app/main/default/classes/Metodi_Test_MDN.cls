@isTest
public class Metodi_Test_MDN{
    
    /*
     *TRIGGER:
     * RigheMDN_AI_BU_RecuperoScontistica 
     *
     *CONDIZIONI DI COPERTURA
     *
     * - Gerarchia prodotti e scontistica GG correttamente caricata
     * - esistenza di almeno un cliente GG fatturabile
     * - esistenza trattativa di TEST appositamente caricate: TM_SI_FAM, TM_SI_ART, TM_SO_FAM, TM_SO_ART
     */
    static testMethod void RigheMDN_AI_BU_RecuperoScontistica() 
    {   
        try
        {
            List<Opportunity> optys = new List<Opportunity>();
            
            optys.add([Select Z_tipoall__c, Z_lotto__c, Z_Valido_dal__c, Z_Val_al__c, Z_Trattativa_orig__c, Z_TotNettospecGG__c, z_tirage2__c, Z_Tipo_Negoziazione__c,
            					Z_Tipo_MDN__c, Z_Studiotec__c, Z_Stato_Approvazione__c, Z_Settmerc__c, Z_Sede_Invio_Materiale_Omaggio__c, Z_Scostamento__c,
            					Z_Sconto_Merce__c, Z_Recupero_effettivo__c, Z_Recupero_Stimato__c, Z_RecuperoCF__c, Z_Motivo_perdita__c, Z_Modalita_di_recupero__c,
            					Z_MOimpegnato__c, Z_MKO__c, Z_MKO4__c, Z_MKO3__c, Z_MKO2__c, Z_Invio_condizioni__c, Z_Immob__c, Z_IdProg__c, Z_GGRiferimento__c,
            					Z_Fatturato_Target__c, Z_Fatturato_Effettivo__c, Z_Famiglia_Articolo__c, Z_Controllo__c, Z_Codice_Bticino__c, Z_Clone_Control__c,
            					Z_Cliente_Sede__c, Z_Categoria__c, Z_Canvass__c, Z_Canale__c, Z_CG_Propagata__c, Z_Approvatore3__c, Z_Approvatore2__c, Z_Approvatore1__c,
            					Z_Anagrcant__c, Type, StageName, Probability, Pricebook2Id, OwnerId, NextStep, Name, LeadSource, Id, HasOpportunityLineItem,
            					ForecastCategoryName, ForecastCategory, FiscalYear, FiscalQuarter, Fiscal, Description, CloseDate, Amount, AccountId 
                        From Opportunity
                        Where Name='TM_SI_FAM'
                        //Where Z_Famiglia_Articolo__c=:Cost.FAMIGLIA AND Z_Canale__c=:Cost.CANALE_SELLIN AND (Z_Fatturato_Target__c>0 OR Z_Tirage__c>0) AND Z_Stato_Approvazione__c=''
                        limit 1]);
            
            optys.add([Select Z_tipoall__c, Z_lotto__c, Z_Valido_dal__c, Z_Val_al__c, Z_Trattativa_orig__c, Z_TotNettospecGG__c, z_tirage2__c, Z_Tipo_Negoziazione__c,
            					Z_Tipo_MDN__c, Z_Studiotec__c, Z_Stato_Approvazione__c, Z_Settmerc__c, Z_Sede_Invio_Materiale_Omaggio__c, Z_Scostamento__c, Z_Sconto_Merce__c,
            					Z_Recupero_effettivo__c, Z_Recupero_Stimato__c, Z_RecuperoCF__c, Z_Motivo_perdita__c, Z_Modalita_di_recupero__c, Z_MOimpegnato__c, Z_MKO__c,
            					Z_MKO4__c, Z_MKO3__c, Z_MKO2__c, Z_Invio_condizioni__c, Z_Immob__c, Z_IdProg__c, Z_GGRiferimento__c, Z_Fatturato_Target__c,
            					Z_Fatturato_Effettivo__c, Z_Famiglia_Articolo__c, Z_Controllo__c, Z_Codice_Bticino__c, Z_Clone_Control__c, Z_Cliente_Sede__c, Z_Categoria__c,
            					Z_Canvass__c, Z_Canale__c, Z_CG_Propagata__c, Z_Approvatore3__c, Z_Approvatore2__c, Z_Approvatore1__c, Z_Anagrcant__c, Type, StageName,
            					Probability, Pricebook2Id, OwnerId, NextStep, Name, LeadSource, Id, HasOpportunityLineItem, ForecastCategoryName, ForecastCategory, FiscalYear,
            					FiscalQuarter, Fiscal, Description, CloseDate, Amount, AccountId 
                        From Opportunity
                        Where Name='TM_SI_ART'
                        //Where Z_Famiglia_Articolo__c=:Cost.ARTICOLO AND Z_Canale__c=:Cost.CANALE_SELLIN AND (Z_Fatturato_Target__c>0 OR Z_Tirage__c>0) //AND Z_Stato_Approvazione__c=''
                        limit 1]);
                        
            optys.add([Select Z_tipoall__c, Z_lotto__c, Z_Valido_dal__c, Z_Val_al__c, Z_Trattativa_orig__c, Z_TotNettospecGG__c, z_tirage2__c, Z_Tipo_Negoziazione__c,
            					Z_Tipo_MDN__c, Z_Studiotec__c, Z_Stato_Approvazione__c, Z_Settmerc__c, Z_Sede_Invio_Materiale_Omaggio__c, Z_Scostamento__c, Z_Sconto_Merce__c,
            					Z_Recupero_effettivo__c, Z_Recupero_Stimato__c, Z_RecuperoCF__c, Z_Motivo_perdita__c, Z_Modalita_di_recupero__c, Z_MOimpegnato__c, Z_MKO__c,
            					Z_MKO4__c, Z_MKO3__c, Z_MKO2__c, Z_Invio_condizioni__c, Z_Immob__c, Z_IdProg__c, Z_GGRiferimento__c, Z_Fatturato_Target__c,
            					Z_Fatturato_Effettivo__c, Z_Famiglia_Articolo__c, Z_Controllo__c, Z_Codice_Bticino__c, Z_Clone_Control__c, Z_Cliente_Sede__c, Z_Categoria__c,
            					Z_Canvass__c, Z_Canale__c, Z_CG_Propagata__c, Z_Approvatore3__c, Z_Approvatore2__c, Z_Approvatore1__c, Z_Anagrcant__c, Type, StageName,
            					Probability, Pricebook2Id, OwnerId, NextStep, Name, LeadSource, Id, HasOpportunityLineItem, ForecastCategoryName, ForecastCategory, FiscalYear,
            					FiscalQuarter, Fiscal, Description, CloseDate, Amount, AccountId 
                        From Opportunity o 
                        Where Name='TM_SO_FAM'
                        //Where Z_Famiglia_Articolo__c=:Cost.FAMIGLIA AND Z_Canale__c=:Cost.CANALE_SELLOUT AND (Z_Fatturato_Target__c>0 OR Z_Tirage__c>0) AND Z_Stato_Approvazione__c=''
                        limit 1]);
                        
            optys.add([Select Z_tipoall__c, Z_lotto__c, Z_Valido_dal__c, Z_Val_al__c, Z_Trattativa_orig__c, Z_TotNettospecGG__c, z_tirage2__c, Z_Tipo_Negoziazione__c,
            					Z_Tipo_MDN__c, Z_Studiotec__c, Z_Stato_Approvazione__c, Z_Settmerc__c, Z_Sede_Invio_Materiale_Omaggio__c, Z_Scostamento__c, Z_Sconto_Merce__c,
            					Z_Recupero_effettivo__c, Z_Recupero_Stimato__c, Z_RecuperoCF__c, Z_Motivo_perdita__c, Z_Modalita_di_recupero__c, Z_MOimpegnato__c, Z_MKO__c,
            					Z_MKO4__c, Z_MKO3__c, Z_MKO2__c, Z_Invio_condizioni__c, Z_Immob__c, Z_IdProg__c, Z_GGRiferimento__c, Z_Fatturato_Target__c,
            					Z_Fatturato_Effettivo__c, Z_Famiglia_Articolo__c, Z_Controllo__c, Z_Codice_Bticino__c, Z_Clone_Control__c, Z_Cliente_Sede__c, Z_Categoria__c,
            					Z_Canvass__c, Z_Canale__c, Z_CG_Propagata__c, Z_Approvatore3__c, Z_Approvatore2__c, Z_Approvatore1__c, Z_Anagrcant__c, Type, StageName,
            					Probability, Pricebook2Id, OwnerId, NextStep, Name, LeadSource, Id, HasOpportunityLineItem, ForecastCategoryName, ForecastCategory, FiscalYear,
            					FiscalQuarter, Fiscal, Description, CloseDate, Amount, AccountId 
                        From Opportunity o 
                        Where Name='TM_SO_ART'
                        //Where Z_Famiglia_Articolo__c=:Cost.ARTICOLO AND Z_Canale__c=:Cost.CANALE_SELLOUT AND (Z_Fatturato_Target__c>0 OR Z_Tirage__c>0) AND Z_Stato_Approvazione__c=''
                        limit 1]);
                        
            //optys.get(2).Z_GGRiferimento__c = ([Select Id
           	//										From Account
           	//										Where Z_Macrocategoria__c=:Cost.MACROCAT_GG AND Z_Stato_Fatt__c=false AND Id<>:optys.get(2).Z_GGRiferimento__c limit 1]).Id;
            //optys.get(3).Z_GGRiferimento__c = ([Select Id
            //										From Account
            //										Where Z_Macrocategoria__c=:Cost.MACROCAT_GG AND Z_Stato_Fatt__c=false AND Id<>:optys.get(2).Z_GGRiferimento__c limit 1]).Id;
            
            // 12/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
            optys.get(2).Z_GGRiferimento__c = ([Select Id
            									From Account
            									Where Z_MacroCat__c=:Cost.MACROCAT_GG AND
            											Z_Stato_Fatt__c=false AND
            											Id<>:optys.get(2).Z_GGRiferimento__c limit 1]).Id;
            											
            optys.get(3).Z_GGRiferimento__c = ([Select Id
            									From Account
            									Where Z_MacroCat__c=:Cost.MACROCAT_GG AND
            											Z_Stato_Fatt__c=false AND
            											Id<>:optys.get(2).Z_GGRiferimento__c limit 1]).Id;

            update(optys.get(0));
            update(optys.get(1));
            update(optys.get(2));
            update(optys.get(3));
            
            //05/06/2013:ABorsani: aggiunto campo costo PDB
            //18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
            Product2 famiglia = [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c,
            							ProductCode, Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c,
            							Z_CostoPDB__c, RecordType.Name, Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, Z_QtaMinAcq__c,
			                            (Select Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive
			                            From PricebookEntries
			                            Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') and
			                            		IsActive=true) 
	                            From Product2 p
	                            Where RecordTypeId<>:Cost.RECORD_TYPE_ARTICOLO
	                            limit 1];
            
            //05/06/2013:ABorsani: aggiunto campo costo PDB
            //18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
            Product2 articolo = [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c,
            							ProductCode, Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c,
            							Z_CostoPDB__c, RecordType.Name, Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, Z_QtaMinAcq__c,
			                            (Select Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive
			                            		From PricebookEntries
			                            		Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') and
			                            				IsActive=true) 
	                            From Product2 p
	                            Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO
	                            limit 1];
    
            insert RigheMDN_Manager.createRigaMDN(famiglia, optys.get(0));
            insert RigheMDN_Manager.createRigaMDN(articolo, optys.get(1));
            insert RigheMDN_Manager.createRigaMDN(famiglia, optys.get(2));
            insert RigheMDN_Manager.createRigaMDN(articolo, optys.get(3));
        }catch(Exception e)
        {
            
        }
    }
    
    /* 27/10/2010:ABorsani: correzione test
     *TRIGGER:
     * FatturatoPeriodico_AU_Conferma 
     *
     *CONDIZIONI DI COPERTURA
     *
     * - esistenza di almeno una riga trattativa
     */
    static testMethod void FatturatoPeriodico_AU_Conferma(){
	
		List<Product2> articoli = getProducts();
		Account acc = getAccountList()[0];
    	    	
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
                
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '05';//BICSWTCHON cambiato da 07 a 05
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11'; 
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = acc.Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        insert tratt;
	
		Test.startTest();
		
        /*
		Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();

		Product2 prod = new Product2(
     		Name = 'Product X',
     		ProductCode = 'Pro-X',
     		isActive = true,
            RecordTypeId = RecordTypeProduct
		);
		insert prod;
        */
        Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'righe';
        mdnRighe.Trattativa__c = tratt.Id;
        //mdnRighe.Z_Prodotto__c = prod.Id;
		mdnRighe.Z_Prodotto__c = articoli[2].Id;
        mdnRighe.Z_GG_Rif__c = acc.Id;
        mdnRighe.Z_Contributo__c = 200;
		mdnRighe.Z_NC_Oneshot__c = 'causale';
        mdnRighe.Z_Fatt_Pot__c = 0;
        insert mdnRighe;
		
        List<Z_Fatturato_Periodo__c> listFattPer = new List<Z_Fatturato_Periodo__c>();
        
        //Creo ed inserisco 2 fatturati per la stessa riga
        for(integer i=0;i<2;i++){
        	
        	Z_Fatturato_Periodo__c f = new Z_Fatturato_Periodo__c();
        	f.Z_Fatt_Pot__c = 0;
        	f.Z_Fatturato_Effettivo__c = 0;
        	f.Z_Righe_MDN__c = mdnRighe.id;
        	listFattPer.add(f);
        }
        
        insert listFattPer;      
         
        //Modifico l'importo potenziale su entrambi i fatturati
        listFattPer.get(0).Z_Fatt_Pot__c = 10;
        listFattPer.get(1).Z_Fatt_Pot__c = 20;
        update listFattPer;
        
        //Confermo entrambi gli importi
        for(Z_Fatturato_Periodo__c fatt : listFattPer){
        	
        	fatt.Z_Fatt_Pot__c =0;
        	fatt.Z_Fatturato_Effettivo__c = 10;
        	fatt.Z_Confermato__c = true;
        }
        
        VariabiliStatiche.runFatturatoPeriodico=true;
        //update listFattPer;
        
		Test.stopTest();
    }
	
	static testMethod void RigheMDCheckFieldRounding(){
		
		List<Product2> articoli = getProducts();
		Account acc = getAccountList()[0];
		
		Trattativa__c tratt = createTrattativaNotaCredito(acc);
		insert tratt;
		
		Test.startTest();
		
		List<Product2> listQMC = [SELECT	ID
									FROM	Product2
									WHERE	RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and
											Z_QMC__c=true];
		
		Z_Righe_MDN__c rigaMdn = createRigaMDN(listQMC[0], acc, tratt);
		insert rigaMdn;
		
		List<Z_Righe_MDN__c> listRigheMDN = [SELECT id, Z_Fatt_Target_Famiglia__c
											FROM	Z_Righe_MDN__c
											WHERE	id = :rigaMdn.Id];
		
		update new Z_Righe_MDN__c(	Id							=	rigaMdn.Id,
									Z_Fatt_Target_Famiglia__c	=	listRigheMDN[0].Z_Fatt_Target_Famiglia__c+0.1);
		
		Test.stopTest();
		
	}
	
	/*
	 *TRIGGER:
	 * RigheMDN_AD_UpdateFlagTO
	 *
	 *CONDIZIONI DI COPERTURA
	 *
	 * - Presenza di una trattativa 07 o 08 fatta su articoli in fase proposta
	 */
    //BICSWITCHON
   /* static testMethod void RigheMDN_AD_UpdateFlagTO()
    {
    	*//*  Opportunity opty = [Select Id, OwnerId, Z_GGRiferimento__c, Z_Sede_Invio_Materiale_Omaggio__c,
    						(Select Id, Z_Sconto_Base__c, Z_Sconto__c, Z_Flg_TO__c From Z_Righe_MDN__r) 
    						From Opportunity 
    						Where Z_Famiglia_Articolo__c=:Cost.ARTICOLO and 
    							 (Z_Tipo_Negoziazione__c=:Cost.NEGOZIAZIONE_07 or Z_Tipo_Negoziazione__c=:Cost.NEGOZIAZIONE_08) 
    							  and StageName='Proposta' limit 1];
    	
    		if(!opty.Z_Righe_MDN__r.isEmpty())
    		delete opty.Z_Righe_MDN__r;
    	*//*
    	
    	Account acc = TestMethod_Data.createAccount();
    	//acc.Z_Macrocategoria__c = Cost.MACROCAT_GG;
    	// 12/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
    	acc.Z_MacroCat__c = Cost.MACROCAT_GG;
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
    	insert acc;
    	
    	Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);
		
    	*//*Opportunity oppty07_mo=new Opportunity();
		oppty07_mo.stageName=Cost.STAGE_PROPOSTA;
		oppty07_mo.Z_Tipo_Negoziazione__c=Cost.NEGOZIAZIONE_07;
		oppty07_mo.Z_Canale__c=Cost.CANALE_SELLOUT;
		oppty07_mo.Name='Test OPPTY MO';
		oppty07_mo.CloseDate=dtFuture;
		oppty07_mo.Z_Modalita_di_recupero__c=Cost.MR01;
		oppty07_mo.Z_Valido_dal__c=Date.today();
		oppty07_mo.Z_Val_al__c=dtFuture;
		oppty07_mo.Z_GGRiferimento__c=acc.id;
		oppty07_mo.Z_Sede_Invio_Materiale_Omaggio__c=acc.id;
		oppty07_mo.AccountId=acc.id;
		oppty07_mo.Z_Famiglia_Articolo__c=Cost.ARTICOLO;
		oppty07_mo.Z_Tipo_MDN__c='TIPO MDN';
		insert oppty07_mo;*//*
		//oppty07_mo.Z_TO__c = Cost.TRATTATIVA_TO;
    	
         List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
                
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11'; 
        tratt.RecordTypeId=listRt[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        insert tratt;

    	List<Z_Righe_MDN__c> righe = Metodi_Test_MDN.getArticoli(3, tratt);
    	
    	Id currUserId = UserInfo.getUserId();
    	//simulo trattativa TO
    	for(Z_Righe_MDN__c riga: righe){
    		riga.Z_Sconto_Base__c = 10;
    		riga.Z_Sconto__c = 10;
    		//riga.OwnerId = currUserId;
    	}
    	
    	insert righe;
  		delete righe.get(0);
    }*/
    
    public static List<Z_Righe_MDN__c> getFamiglie(Integer num, Trattativa__c tratt)
    {
    	List<Z_Righe_MDN__c> righe = new List<Z_Righe_MDN__c>();
    	
    	//05/06/2013:ABorsani: aggiunto campo costo PDB
    	//18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
    	List<Product2> famiglie = [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c,
    										ProductCode, Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c,
    										Z_CostoPDB__c, RecordType.Name, Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, Z_QtaMinAcq__c,
                            				(Select Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive
                            				From PricebookEntries
                            				Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') and
                            						IsActive=true) 
		                            From Product2
		                            Where RecordTypeId<>:Cost.RECORD_TYPE_ARTICOLO
		                            limit :num];
        
        for(Product2 prod: famiglie)                    
        	righe.add(RigheMDN_Manager.createRigaMDN(prod, tratt));
                            
        return righe;
    }
    
    public static List<Z_Righe_MDN__c> getArticoli(Integer num, Trattativa__c tratt)
    {
    	List<Z_Righe_MDN__c> righe = new List<Z_Righe_MDN__c>();
    	
    	//05/06/2013:ABorsani: aggiunto campo costo PDB
    	//18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
    	List<Product2> articoli = [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c,
    										ProductCode, Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c,
    										Z_CostoPDB__c, RecordType.Name, Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, Z_QtaMinAcq__c,
		                            		(Select Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive
		                            		From PricebookEntries
		                            		Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') and
		                            				IsActive=true) 
									From Product2
	                            	Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO
	                            	limit :num];
        
        for(Product2 prod: articoli)                    
        	righe.add(RigheMDN_Manager.createRigaMDN(prod, tratt));
        
        return righe;
    }
    
    static testMethod void metodoTest(){
	
		//List<Product2> articoli = TestMethod_Data.creaGerarchia();
		List<Product2> articoli = getProducts();
		Account acc = getAccountList()[0];
		
		Test.startTest();
	
		List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
		Trattativa__c tratt = createTrattativa03(acc, listRt);
		insert tratt;
		
		Metodi_Test_MDN.getArticoli(1, tratt);
		Metodi_Test_MDN.getFamiglie(1, tratt);
		
		Test.stopTest();
    }
    
    /* Classe di test per il trigger RigheMDN
    */
     static testMethod void WS_Scontistica_test() {
     	
    	//List<Product2> articoli = TestMethod_Data.creaGerarchia();
		List<Product2> articoli = getProducts();
		Account acc = getAccountList()[0];
    	
		WFCAFGUtilities.stop=false;
    	/*Account acc2 = TestMethod_Data.createAccount();
    	acc2.Name = 'cliente 2609';
    	//acc2.Z_Macrocategoria__c = Cost.MACROCAT_GG;
    	// 12/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
    	acc2.Z_MacroCat__c = Cost.MACROCAT_GG;
         acc2.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
         acc2.sede_invio_NC__c = true;//BICSWITCHON
         acc2.sede_invio_extrasconto__c = true;//BICSWITCHON
    	insert acc2;*/
    	
    	WFCAFGUtilities.stop=false;
		 
		Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);
		
		//sellin famiglia
        Opportunity opptySellInFam = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opptySellInFam.Name				= 'Test OPPTY seelout articolo';
        opptySellInFam.CloseDate		= dtFuture;
        opptySellInFam.Z_Valido_dal__c	= Date.today();
        opptySellInFam.Z_Val_al__c		= dtFuture;
        opptySellInFam.Z_Tipo_MDN__c	= 'TIPO MDN';
        opptySellInFam.AccountId		= acc.id;
         opptySellInFam.StageName = 'Qualifica';
         opptySellInFam.Stato__c = 'Vendita';
        insert opptySellInFam;
         
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
		 
        Trattativa__c tratt = createTrattativa03(acc, listRt);
		insert tratt;
         
        /*Trattativa__c tratt2 = new Trattativa__c();
        tratt2.Fase__c = '03';
        tratt2.Famiglia_Articolo__c='Articolo';
        tratt2.Tipo_Trattativa__c = '04';
        tratt2.Modalita_Recupero__c='MR01';
        tratt2.Canale__c='Sell in';
        tratt2.Descrizione__c='Test';
        tratt2.Cliente__c=acc.Id;
        tratt2.Motivo_Spesa__c='25';
        tratt2.Anno_Dal__c='2019';
        tratt2.Anno_Al__c='2020';
        tratt2.Mese_Al__c='11';
        tratt2.Mese_Dal__c='11'; 
        tratt2.RecordTypeId=listRt[0].Id;
        tratt2.Periodo_Dal__c = dtFrom;
        tratt2.Periodo_Al__c = dtTo;
        tratt2.Sede_Invio_MO_NC__c = acc.Id;

         insert tratt2;*/

		
		//Opty SellOut con prod diverso da Articolo
		List<Z_Righe_MDN__c> righe = TestMethod_Data.getSquadra(1, tratt,articoli);

         //List<Z_Righe_MDN__c> righe2 = TestMethod_Data.getSquadra(1, tratt2,articoli);
    	
    	Id currUserId = UserInfo.getUserId();
    	//simulo trattativa TO
    	for(Z_Righe_MDN__c riga: righe){
    		riga.Z_Sconto_Base__c = 10;
    		//riga.OwnerId = currUserId;
    	}
         /*for(Z_Righe_MDN__c riga2: righe2){
    		riga2.Z_Sconto_Base__c = 20;
    		//riga.OwnerId = currUserId;
    	}*/
    	
    	Account accOpty = [select id, Z_IDCliente__c from Account where id=:acc.Id];
    	CalloutTrigger_RigheMDNSconto.WSResp=  new List<WS_Sconti_New.outputScontiGGBic>();
        WS_Sconti_New.outputScontiGGBic sconto = new  WS_Sconti_New.outputScontiGGBic ();
        sconto.codiceCliente= Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(0));
        sconto.codiceSede=Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(1));
        sconto.codiceStruttura= articoli[1].ProductCode;
    	sconto.sconto=10;
    	CalloutTrigger_RigheMDNSconto.WSResp.add(sconto);
         Test.startTest();//BICSWITCHON

         VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
    	insert righe;
    	
    	VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
    	VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;

         //Test.startTest();BICSWITCHON
         
         WS_scontimanager.retrieveScontiMDN(righe, tratt);
         //WS_scontimanager.retrieveScontiMDN(righe2, tratt2);
      
         test.stopTest();
    }
	
	public static Trattativa__c createTrattativa03(Account acc, List<RecordType> listRt) {
		
		Date dtToday	= Date.today();
		Date dtFrom		= dtToday.addDays(-3);
		Date dtTo		= dtToday.addDays(10);
		
		Trattativa__c tratt = new Trattativa__c(Fase__c					= '03',
												Famiglia_Articolo__c	= 'Famiglia',
												Tipo_Trattativa__c		= '05',
												Modalita_Recupero__c	= 'MR02',
												Canale__c				= 'Sell out',
												Descrizione__c			= 'Test',
												Cliente__c				= acc.Id,
												Motivo_Spesa__c			= '21',
												Anno_Dal__c				= '2019',
												Periodo_Dal__c			= dtFrom,
												Periodo_Al__c			= dtTo,
												Anno_Al__c				= '2020',
												Mese_Al__c				= '11',
												Mese_Dal__c				= '11',
												RecordTypeId			= listRt[0].Id,
												GG_Punto_Vendita__c		= acc.Id,
												Sede_Invio_MO_NC__c		= acc.Id);
		return tratt;
	}
	
	static testMethod void WS_Scontistica_test2() {

        //List<Product2> articoli = TestMethod_Data.creaGerarchia();
		List<Product2> articoli = getProducts();
		
        List<PricebookEntry> pricebookEntries = new List<PricebookEntry>();

        Product2 macrofamiglia = new Product2(Name          = 'My Macrofamiglia',
                isActive    = true,
                ProductCode = 'CIV.',
                RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA);
        insert macrofamiglia;
        articoli.get(1).Z_Sottogruppo__c = macrofamiglia.Id;
        update articoli.get(1);
        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        List<PricebookEntry> pbeStandardList = new List<PricebookEntry>();

        List<String> productWithPbe = new List<String>();//BICSWITCHON
        for( PricebookEntry pbe  : [SELECT Id,Name,Product2Id FROM PricebookEntry WHERE Product2Id IN :articoli]){//BICSWITCHON
            productWithPbe.add(pbe.Product2Id);//BICSWITCHON
        }

        for(Product2 p : articoli){
            if(!productWithPbe.contains(p.Id)) {//BICSWITCHON
                PricebookEntry pbeStandard = new PricebookEntry();
                pbeStandard.IsActive = true;
                pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
                pbeStandard.Product2Id = p.Id;
                pbeStandard.UnitPrice = 5;
                pbeStandardList.add(pbeStandard);
            }
        }
        insert pbeStandardList;


        for(Product2 p : articoli){
            PricebookEntry pbEntry = new PricebookEntry(
                    Pricebook2Id = newprice.Id,
                    Product2Id = p.Id,
                    UnitPrice = 50,
                    IsActive = true
            );
            pricebookEntries.add(pbEntry);
        }
        insert pricebookEntries;
		
		Account acc = getAccountList()[0];
    	
		WFCAFGUtilities.stop=false;
    	/*Account acc2 = TestMethod_Data.createAccount();
    	acc2.Name = 'cliente 2609';
    	//acc2.Z_Macrocategoria__c = Cost.MACROCAT_GG;
    	// 12/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
    	acc2.Z_MacroCat__c = Cost.MACROCAT_GG;
        acc2.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc2.sede_invio_NC__c = true;//BICSWITCHON
        acc2.sede_invio_extrasconto__c = true;//BICSWITCHON
    	insert acc2;*/
    	
    	WFCAFGUtilities.stop=false;
		
		Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);
		
		//sellin famiglia
        Opportunity opptySellInFam = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opptySellInFam.Name				= 'Test OPPTY seelout articolo';
        opptySellInFam.CloseDate		= dtFuture;
        opptySellInFam.Z_Valido_dal__c	= Date.today();
        opptySellInFam.Z_Val_al__c		= dtFuture;
        opptySellInFam.Z_Tipo_MDN__c	= 'TIPO MDN';
        opptySellInFam.AccountId		= acc.id;
        opptySellInFam.StageName = 'Qualifica';
        opptySellInFam.Stato__c = 'Vendita';
        insert opptySellInFam;
         
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
                
         
        Trattativa__c tratt2 = new Trattativa__c();
        tratt2.Fase__c = '03';
        tratt2.Famiglia_Articolo__c='Articolo';
        tratt2.Tipo_Trattativa__c = '04';
        tratt2.Modalita_Recupero__c='MR01';
        tratt2.Canale__c='Sell in';
        tratt2.Descrizione__c='Test';
        tratt2.Cliente__c=acc.Id;
        tratt2.Motivo_Spesa__c='07';
        tratt2.Anno_Dal__c='2019';
        tratt2.Anno_Al__c='2020';
        tratt2.Mese_Al__c='11';
        tratt2.Mese_Dal__c='11'; 
        tratt2.RecordTypeId=listRt[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt2.Periodo_Dal__c = dtFrom;
        tratt2.Periodo_Al__c = dtTo;
        tratt2.Sede_Invio_MO_NC__c = acc.Id;
        insert tratt2;
        
        
		
		//Opty SellOut con prod diverso da Articolo
		List<Z_Righe_MDN__c> righe = TestMethod_Data.getSquadra(1, tratt2,articoli);
         
    	Id currUserId = UserInfo.getUserId();
    	//simulo trattativa TO
    	for(Z_Righe_MDN__c riga: righe){
    		riga.Z_Sconto_Base__c = 10;
    		//riga.OwnerId = currUserId;
    	}
    	
    	Account accOpty = [select id, Z_IDCliente__c from Account where id=:acc.Id];
    	CalloutTrigger_RigheMDNSconto.WSResp=  new List<WS_Sconti_New.outputScontiGGBic>();
        WS_Sconti_New.outputScontiGGBic sconto = new  WS_Sconti_New.outputScontiGGBic ();
        sconto.codiceCliente= Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(0));
        sconto.codiceSede=Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(1));
        sconto.codiceStruttura= articoli[1].ProductCode;
    	sconto.sconto=10;
    	CalloutTrigger_RigheMDNSconto.WSResp.add(sconto);
        Test.startTest();//BICSWITCHON

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
    	insert righe;
        
        Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Righe_MDN__c = righe[0].Id;
        artPrev.Trattativa__c = righe[0].Trattativa__c;
        artPrev.Z_Prodotto__c = righe[0].Z_Prodotto__c;
        artPrev.Name = righe[0].Z_Prodotto__r.Name;
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10;   
    	
    	VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
    	VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;

        List<Z_Articoli_MO__c> listArticoli = new List<Z_Articoli_MO__c>();
        listArticoli.add(artPrev);
         //Test.startTest();BICSWITCHON
         
         WS_scontimanager.retrieveScontiMDN(righe, tratt2);
        WS_scontimanager.retrieveScontiArticoliMO(listArticoli);

        try{
            Variabilistatiche.uncallWs=false;//BICSWITCHON
            WS_scontimanager.retrieveScontiArticoliMO(listArticoli);
        }catch(Exception e){

        }
      
         test.stopTest();
    }

    static testMethod void WS_Scontistica_test3() {

        //List<Product2> articoli = TestMethod_Data.creaGerarchia();
		List<Product2> articoli = getProducts();
		Account acc = getAccountList()[0];

        WFCAFGUtilities.stop=false;
        /*Account acc2 = TestMethod_Data.createAccount();
        acc2.Name = 'cliente 2609';
        //acc2.Z_Macrocategoria__c = Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
        acc2.Z_MacroCat__c = Cost.MACROCAT_GG;
        acc2.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc2.sede_invio_NC__c = true;//BICSWITCHON
        acc2.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc2;*/

        WFCAFGUtilities.stop=false;

        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);

        //sellin famiglia
        Opportunity opptySellInFam = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opptySellInFam.Name				= 'Test OPPTY seelout articolo';
        opptySellInFam.CloseDate		= dtFuture;
        opptySellInFam.Z_Valido_dal__c	= Date.today();
        opptySellInFam.Z_Val_al__c		= dtFuture;
        opptySellInFam.Z_Tipo_MDN__c	= 'TIPO MDN';
        opptySellInFam.AccountId		= acc.id;
        opptySellInFam.StageName = 'Qualifica';
        opptySellInFam.Stato__c = 'Vendita';
        insert opptySellInFam;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];




        Trattativa__c tratt2 = new Trattativa__c();
        tratt2.Fase__c = '03';
        tratt2.Famiglia_Articolo__c='Articolo';
        tratt2.Tipo_Trattativa__c = '04';
        tratt2.Modalita_Recupero__c='MR01';
        tratt2.Canale__c=Cost.CANALE_SELLIN;
        tratt2.Descrizione__c='Test';
        tratt2.Cliente__c=acc.Id;
        tratt2.Motivo_Spesa__c='25';
        tratt2.Anno_Dal__c='2019';
        tratt2.Anno_Al__c='2020';
        tratt2.Mese_Al__c='11';
        tratt2.Mese_Dal__c='11';
        tratt2.RecordTypeId=listRt[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);

        tratt2.Periodo_Dal__c = dtFrom;
        tratt2.Periodo_Al__c = dtTo;
        tratt2.Sede_Invio_MO_NC__c = acc.Id;

         insert tratt2;


        //Opty SellOut con prod diverso da Articolo

        List<Z_Righe_MDN__c> righe2 = TestMethod_Data.getSquadra(1, tratt2,articoli);

        Id currUserId = UserInfo.getUserId();
        //simulo trattativa TO

        for(Z_Righe_MDN__c riga2: righe2){
            riga2.Z_Sconto_Base__c = 20;
            //riga.OwnerId = currUserId;
        }

        Account accOpty = [select id, Z_IDCliente__c from Account where id=:acc.Id];
        CalloutTrigger_RigheMDNSconto.WSResp=  new List<WS_Sconti_New.outputScontiGGBic>();
        WS_Sconti_New.outputScontiGGBic sconto = new  WS_Sconti_New.outputScontiGGBic ();
        sconto.codiceCliente= Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(0));
        sconto.codiceSede=Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(1));
        sconto.codiceStruttura= articoli[1].ProductCode;
        sconto.sconto=10;
        CalloutTrigger_RigheMDNSconto.WSResp.add(sconto);

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;


        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;

        Test.startTest();


        WS_scontimanager.retrieveScontiMDN(righe2, tratt2);

        test.stopTest();
    }
    /*
    public Opportunity load_CeG_Negoziazione()
    {
        Opportunity o = new Opportunity();
        
        o.StageName = Cost.STAGE_NAME_NEGOZIAZIONE;
        o.Name = 'MT_C&G';
        o.Z_Canale__c = Cost.CANALE_SELLIN;
        o.Z_Valido_dal__c = Date.valueOf('01/01/2009');
        o.Z_Val_al__c = Date.valueOf('01/10/2009');
        o.CloseDate = o.Z_Valido_dal__c;
        o.AccountId = ([Select Id From Account Where Z_Macrocategoria__c=:Cost.MACROCAT_GG limit 1]).Id;
        //o.Z_Tipo_Negoziazione__c = 'Consorzi e Gruppi';
        o.Z_Tipo_MDN__c = Cost.NEGOZIAZIONE_01;     //Consorzi e Gruppi
        o.Z_Modalita_di_recupero__c = Cost.MR02;    //Nota di Credito
        o.Z_Famiglia_Articolo__c = Cost.FAMIGLIA;
        o.Z_Fatturato_Target__c = 10000;
        o.Z_Fatturato_Effettivo__c = 11000;
        o.Z_Recupero_Stimato__c = 500;
        o.Z_Recupero_effettivo__c = 600;
        //o.RecordTypeId = '';
        //o.Z_Stato_Approvazione__c = '';
        
        return o;
    }
    */
	
    static testMethod void WS_Scontistica_test4() {

        //List<Product2> articoli = TestMethod_Data.creaGerarchia();
		List<Product2> articoli = getProducts();
		Account acc = getAccountList()[0];

        WFCAFGUtilities.stop=false;
        /*Account acc2 = TestMethod_Data.createAccount();
        acc2.Name = 'cliente 2609';
        //acc2.Z_Macrocategoria__c = Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
        acc2.Z_MacroCat__c = Cost.MACROCAT_GG;
        acc2.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc2.sede_invio_NC__c = true;//BICSWITCHON
        acc2.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc2;*/

        WFCAFGUtilities.stop=false;

        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);

        //sellin famiglia
        Opportunity opptySellInFam = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opptySellInFam.Name				= 'Test OPPTY seelout articolo';
        opptySellInFam.CloseDate		= dtFuture;
        opptySellInFam.Z_Valido_dal__c	= Date.today();
        opptySellInFam.Z_Val_al__c		= dtFuture;
        opptySellInFam.Z_Tipo_MDN__c	= 'TIPO MDN';
        opptySellInFam.AccountId		= acc.id;
        opptySellInFam.StageName = 'Qualifica';
        opptySellInFam.Stato__c = 'Vendita';
        insert opptySellInFam;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];


        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '03';
        tratt.Modalita_Recupero__c='MR04';
        tratt.Canale__c='Sell in';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='26';
        tratt.Anno_Dal__c='2019';
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        insert tratt;




        //Opty SellOut con prod diverso da Articolo
        List<Z_Righe_MDN__c> righe = TestMethod_Data.getSquadra(1, tratt,articoli);

        //List<Z_Righe_MDN__c> righe2 = TestMethod_Data.getSquadra(1, tratt2,articoli);

        Id currUserId = UserInfo.getUserId();
        //simulo trattativa TO
        for(Z_Righe_MDN__c riga: righe){
            riga.Z_Sconto_Base__c = 10;
            //riga.OwnerId = currUserId;
        }
        /*for(Z_Righe_MDN__c riga2: righe2){
           riga2.Z_Sconto_Base__c = 20;
           //riga.OwnerId = currUserId;
       }*/

        Account accOpty = [select id, Z_IDCliente__c from Account where id=:acc.Id];
        CalloutTrigger_RigheMDNSconto.WSResp=  new List<WS_Sconti_New.outputScontiGGBic>();
        WS_Sconti_New.outputScontiGGBic sconto = new  WS_Sconti_New.outputScontiGGBic ();
        sconto.codiceCliente= Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(0));
        sconto.codiceSede=Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(1));
        sconto.codiceStruttura= articoli[1].ProductCode;
        sconto.sconto=10;
        CalloutTrigger_RigheMDNSconto.WSResp.add(sconto);

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
        Test.startTest();
        insert righe;

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;



        WS_scontimanager.retrieveScontiMDN(righe, tratt);
        //WS_scontimanager.retrieveScontiMDN(righe2, tratt2);

        test.stopTest();
    }

    static testMethod void WS_Scontistica_test5() {

        //List<Product2> articoli = TestMethod_Data.creaGerarchia();
		List<Product2> articoli = getProducts();
		Account acc = getAccountList()[0];

        WFCAFGUtilities.stop=false;
        /*Account acc2 = TestMethod_Data.createAccount();
        acc2.Name = 'cliente 2609';
        //acc2.Z_Macrocategoria__c = Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
        acc2.Z_MacroCat__c = Cost.MACROCAT_GG;
        acc2.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc2.sede_invio_NC__c = true;//BICSWITCHON
        acc2.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc2;*/

        WFCAFGUtilities.stop=false;

        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);

        //sellin famiglia
        Opportunity opptySellInFam = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opptySellInFam.Name				= 'Test OPPTY seelout articolo';
        opptySellInFam.CloseDate		= dtFuture;
        opptySellInFam.Z_Valido_dal__c	= Date.today();
        opptySellInFam.Z_Val_al__c		= dtFuture;
        opptySellInFam.Z_Tipo_MDN__c	= 'TIPO MDN';
        opptySellInFam.AccountId		= acc.id;
        opptySellInFam.StageName = 'Qualifica';
        opptySellInFam.Stato__c = 'Vendita';
        insert opptySellInFam;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
		
        Trattativa__c tratt2 = new Trattativa__c();
        tratt2.Fase__c = '03';
        tratt2.Famiglia_Articolo__c='Articolo';
        tratt2.Tipo_Trattativa__c = '10';
        tratt2.Modalita_Recupero__c='MR06';
        tratt2.Canale__c=Cost.CANALE_SELLOUT;
        tratt2.Descrizione__c='Test';
        tratt2.Cliente__c=acc.Id;
        tratt2.Motivo_Spesa__c='07';
        tratt2.Anno_Dal__c='2019';
        tratt2.Anno_Al__c='2020';
        tratt2.Mese_Al__c='11';
        tratt2.Mese_Dal__c='11';
        tratt2.RecordTypeId=listRt[0].Id;
        tratt2.GG_Punto_Vendita__c = acc.Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);

        tratt2.Periodo_Dal__c = dtFrom;
        tratt2.Periodo_Al__c = dtTo;
        tratt2.Sede_Invio_MO_NC__c = acc.Id;

        insert tratt2;
		
        //Opty SellOut con prod diverso da Articolo
        List<Z_Righe_MDN__c> righe2 = TestMethod_Data.getSquadra(1, tratt2,articoli);

        Id currUserId = UserInfo.getUserId();
        //simulo trattativa TO

        for(Z_Righe_MDN__c riga2: righe2){
            riga2.Z_Sconto_Base__c = 20;
            //riga.OwnerId = currUserId;
        }

        Account accOpty = [select id, Z_IDCliente__c from Account where id=:acc.Id];
        CalloutTrigger_RigheMDNSconto.WSResp=  new List<WS_Sconti_New.outputScontiGGBic>();
        WS_Sconti_New.outputScontiGGBic sconto = new  WS_Sconti_New.outputScontiGGBic ();
        sconto.codiceCliente= Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(0));
        sconto.codiceSede=Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(1));
        sconto.codiceStruttura= articoli[1].ProductCode;
        sconto.sconto=10;
        CalloutTrigger_RigheMDNSconto.WSResp.add(sconto);

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;


        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;

        Test.startTest();


        WS_scontimanager.retrieveScontiMDN(righe2, tratt2);

        test.stopTest();
    }

    static testMethod void WS_Scontistica_test6() {

        //List<Product2> articoli = TestMethod_Data.creaGerarchia();
		List<Product2> articoli = getProducts();
		Account acc = getAccountList()[0];

        WFCAFGUtilities.stop=false;
        /*Account acc2 = TestMethod_Data.createAccount();
        acc2.Name = 'cliente 2609';
        //acc2.Z_Macrocategoria__c = Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
        acc2.Z_MacroCat__c = Cost.MACROCAT_GG;
        acc2.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc2.sede_invio_NC__c = true;//BICSWITCHON
        acc2.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc2;*/

        WFCAFGUtilities.stop=false;

        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);

        //sellin famiglia
        Opportunity opptySellInFam = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opptySellInFam.Name				= 'Test OPPTY seelout articolo';
        opptySellInFam.CloseDate		= dtFuture;
        opptySellInFam.Z_Valido_dal__c	= Date.today();
        opptySellInFam.Z_Val_al__c		= dtFuture;
        opptySellInFam.Z_Tipo_MDN__c	= 'TIPO MDN';
        opptySellInFam.AccountId		= acc.id;
        opptySellInFam.StageName = 'Qualifica';
        opptySellInFam.Stato__c = 'Vendita';
        insert opptySellInFam;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];


        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '03';
        tratt.Modalita_Recupero__c='MR04';
        tratt.Canale__c='Sell in';
        tratt.Descrizione__c='Test';
        tratt.Motivo_Spesa__c='26';
        tratt.Anno_Dal__c='2019';
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        insert tratt;




        //Opty SellOut con prod diverso da Articolo
        List<Z_Righe_MDN__c> righe = TestMethod_Data.getSquadra(1, tratt,articoli);

        //List<Z_Righe_MDN__c> righe2 = TestMethod_Data.getSquadra(1, tratt2,articoli);

        Id currUserId = UserInfo.getUserId();
        //simulo trattativa TO
        for(Z_Righe_MDN__c riga: righe){
            riga.Z_Sconto_Base__c = 10;
            //riga.OwnerId = currUserId;
        }
        /*for(Z_Righe_MDN__c riga2: righe2){
           riga2.Z_Sconto_Base__c = 20;
           //riga.OwnerId = currUserId;
       }*/

        Account accOpty = [select id, Z_IDCliente__c from Account where id=:acc.Id];
        CalloutTrigger_RigheMDNSconto.WSResp=  new List<WS_Sconti_New.outputScontiGGBic>();
        WS_Sconti_New.outputScontiGGBic sconto = new  WS_Sconti_New.outputScontiGGBic ();
        sconto.codiceCliente= Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(0));
        sconto.codiceSede=Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(1));
        sconto.codiceStruttura= articoli[1].ProductCode;
        sconto.sconto=10;
        CalloutTrigger_RigheMDNSconto.WSResp.add(sconto);

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
        Test.startTest();
        insert righe;

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;



        WS_scontimanager.retrieveScontiMDN(righe, tratt);
        //WS_scontimanager.retrieveScontiMDN(righe2, tratt2);

        test.stopTest();
    }

    static testMethod void WS_Scontistica_test7() {

        //List<Product2> articoli = TestMethod_Data.creaGerarchia();
		List<Product2> articoli = getProducts();
		Account acc = getAccountList()[0];

        WFCAFGUtilities.stop=false;
        /*Account acc2 = TestMethod_Data.createAccount();
        acc2.Name = 'cliente 2609';
        //acc2.Z_Macrocategoria__c = Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
        acc2.Z_MacroCat__c = Cost.MACROCAT_GG;
        acc2.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc2.sede_invio_NC__c = true;//BICSWITCHON
        acc2.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc2;*/
	
		Test.startTest();
		
        WFCAFGUtilities.stop=false;

        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);

        //sellin famiglia
        Opportunity opptySellInFam = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opptySellInFam.Name				= 'Test OPPTY seelout articolo';
        opptySellInFam.CloseDate		= dtFuture;
        opptySellInFam.Z_Valido_dal__c	= Date.today();
        opptySellInFam.Z_Val_al__c		= dtFuture;
        opptySellInFam.Z_Tipo_MDN__c	= 'TIPO MDN';
        opptySellInFam.AccountId		= acc.id;
        opptySellInFam.StageName = 'Qualifica';
        opptySellInFam.Stato__c = 'Vendita';
        insert opptySellInFam;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];


        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '03';
        tratt.Modalita_Recupero__c='MR04';
        tratt.Canale__c='Sell in';
        tratt.Descrizione__c='Test';
        tratt.Motivo_Spesa__c='26';
        tratt.Anno_Dal__c='2019';
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        insert tratt;




        //Opty SellOut con prod diverso da Articolo
        List<Z_Righe_MDN__c> righe = TestMethod_Data.getSquadra(1, tratt,articoli);

        //List<Z_Righe_MDN__c> righe2 = TestMethod_Data.getSquadra(1, tratt2,articoli);

        Id currUserId = UserInfo.getUserId();
        //simulo trattativa TO
        for(Z_Righe_MDN__c riga: righe){
            riga.Z_Sconto_Base__c = 10;
            //riga.OwnerId = currUserId;
        }
        /*for(Z_Righe_MDN__c riga2: righe2){
           riga2.Z_Sconto_Base__c = 20;
           //riga.OwnerId = currUserId;
       }*/
		test.stopTest();
		
        Account accOpty = [select id, Z_IDCliente__c from Account where id=:acc.Id];
        CalloutTrigger_RigheMDNSconto.WSResp=  new List<WS_Sconti_New.outputScontiGGBic>();
        WS_Sconti_New.outputScontiGGBic sconto = new  WS_Sconti_New.outputScontiGGBic ();
        sconto.codiceCliente= Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(0));
        sconto.codiceSede=Integer.valueOf(accOpty.Z_IDCliente__c.split('-').get(1));
        sconto.codiceStruttura= articoli[1].ProductCode;
        sconto.sconto=10;
        CalloutTrigger_RigheMDNSconto.WSResp.add(sconto);

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
        

        insert righe;

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.runClonazione = true;
        VariabiliStatiche.runCreaOptyDaRichPrev = true;
        VariabiliStatiche.runValorizzaCampiRigheMDN = true;
        VariabiliStatiche.runErogaExtraTratt = true;


        WS_scontimanager.retrieveScontiMDN(righe, tratt);
        //WS_scontimanager.retrieveScontiMDN(righe2, tratt2);

        
    }
	
	static testMethod void opptySelloutFamiglia(){
		
		Test.startTest();
		
		Account acc = getAccountList()[0];
		
		Opportunity opp = createOpptYselloutFamiglia(acc);
		
		Test.stopTest();
	}
	
	@TestSetup
	public static void generateData(){
		
		initData();
	}
	
	public static void initData(){
		
		system.runAs(new User(Id=UserInfo.getUserId())){
			
			PRG_RecordTypeID__c prgRT = TestMethod_Data.createPRGRecTypeId();
			insert prgRT;
			
			Utility__c utCS = TestMethod_Data.createUtilityCS();
			insert utCS;
			
			//Creo il cap, la nazione e il codice oggetto per l'entità account
			Z_CAP__c cap = TestMethod_Data.createCAP();
			insert cap;
			
			Z_Nazione__c nazione = TestMethod_data.createNazione();
			insert nazione;
			
			List<Z_Codice_Oggetto__c> listCodOgg = new List<Z_Codice_Oggetto__c>();
			
			Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
			listCodOgg.add(codOgg);
			
			//Creazione codice oggetto per codice cliente bic eSic
			listCodOgg.add(TestMethod_data.createCodiceOggetto(CodiceClienteBicEsic.codOggName, 0));
			
			insert listCodOgg;
			
			Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
			insert codServCS;
			
			//Creazione custom setting per escludere campagna privacy contatto
			TestMethod_Data.createCampaignCustomSetting();
			
		}
		
		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();
		
		TestMethod_Data.createGerarchiaProdottiSemplice(listProd1, listProd2, listProd3, listProd4, listProd5);
		
		//Lista che contiene tutti i prodotti
		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);
		
		//************* Recupero listino Standard e creazione estensione ***********
		
		List<Z_Listino__c> listExtStd = new List<Z_Listino__c>();
		List<Pricebook2> listPbStd = new List<Pricebook2>();
		TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);
		
		//********** Inizio Creazione listino ed estensione RR, GG, Fornitori ***********
		
		Prodotto__c prodCs = TestMethod_Data.createProdottoCustomSetting(new Product2());
		
		List<String> listPBNames = new List<String>{
				Cost.Listino_RR, Cost.Listino_GG, prodCs.Z_ListFornitori__c
		};
		
		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
		List<Pricebook2> listPb = new List<Pricebook2>();
		
		for (String pbName : listPBNames)
			listPb.add(TestMethod_Data.createPricebook(pbName));
		insert listPb;
		
		for (Pricebook2 pb : listPb)
			listExt.add(TestMethod_Data.createListinoEstensione(pb));
		insert listExt;
		
		//********** Fine Creazione listino ed estensione RR, GG, Fornitori **********
		
		//********************* INIZIO CARICAMENTO PRODOTTI A LISTINO ***************
		
		//Lista che contiene l'elenco dei listini standard
		List<Pricebook2> listAllPbs = new List<Pricebook2>(listPbStd);
		listAllPbs.addAll(listPb);
		
		//Lista che contiene l'elenco delle estensioni dei listini
		List<Z_Listino__c> listAllEstPbs = new List<Z_Listino__c>(listExtStd);
		listAllEstPbs.addAll(listExt);
		
		Map<Id, Map<Id, PricebookEntry>> mapPbes = new Map<Id, Map<Id, PricebookEntry>>();
		Map<Id, Map<Id, Z_Pricebookentry__c>> mapEstPbes = new Map<Id, Map<Id, Z_Pricebookentry__c>>();
		
		
		//Aggiungo i prodotti nel listino standard vero e proprio
		//TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes); //BICSWITCHON
		listAllPbs.clear();
		listAllEstPbs.clear();
		
		//********************* FINE CARICAMENTO PRODOTTI A LISTINO ***************
		
		Account acc = TestMethod_Data.createAccount();
		insert acc;
	}
	
	public static Opportunity createOpptYselloutFamiglia(Account acc){
		
		Opportunity Opp			=	TestMethod_Data.createOppty05();
		opp.Z_GGRiferimento__c	=	acc.id;
		opp.AccountId			=	acc.id;
		opp.Stato__c			= 'Vendita';
		return opp;
	}
	
	public static List<Account> getAccountList(){
		
		return [SELECT	id
				FROM	Account];
	}
	
	public static List<Product2> getProducts(){
		
		return [SELECT	ID, Name, ProductCode, Z_ID_Esterno__c, RecordTypeId,Z_MDN__c,
						Z_Macrofamiglia__c, Z_Squadra__c, Z_Gruppo__c, Z_Sottogruppo__c,
						Z_QMC__c, Z_DimA_Max__c, Z_DimA_Min__c, Z_DimB_Max__c, Z_DimB_Min__c,
						Z_DimC_Max__c, Z_DimC_Min__c, Z_DimU_Max__c, Z_DimU_Min__c,
						Z_Quantit_confezione__c, Z_QtaMinAcq__c, Z_Costo_produzione__c,
						Z_CostoPDB__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, Z_Sconto_listino_GG__c,
						(SELECT UnitPrice, Name, Pricebook2Id
						FROM	PricebookEntries)
				FROM	Product2];
	}
	
	public static Trattativa__c createTrattativaNotaCredito(Account acc){
		
		Date dtToday 	= Date.today();
		Date dtFrom		= dtToday.addDays(-3);
		Date dtTo		= dtToday.addDays(10);
		
		Id RT_BozzaId = Schema.SObjectType.Trattativa__c.getRecordTypeInfosByDeveloperName().get(Cost.recTypeTrattBozza).getRecordTypeId();
		
		return new Trattativa__c(Fase__c				= '05',
								Famiglia_Articolo__c	= Cost.FAMIGLIA,
								Tipo_Trattativa__c		= Cost.NEGOZIAZIONE_06,
								Modalita_Recupero__c	= 'MR02',
								Canale__c				= Cost.CANALE_SELLOUT,
								Descrizione__c			= 'Test',
								Cliente__c				= acc.Id,
								Motivo_Spesa__c			= '21',
								Anno_Dal__c				= '2019',
								Anno_Al__c				= '2020',
								Mese_Al__c				= '11',
								Mese_Dal__c				= '11',
								RecordTypeId			= RT_BozzaId,
								GG_Punto_Vendita__c		= acc.Id,
								Periodo_Dal__c			= dtFrom,
								Periodo_Al__c			= dtTo,
								Sede_Invio_MO_NC__c		= acc.Id);
	}
	
	public static Z_Righe_MDN__c createRigaMDN(Product2 prod, Account acc, Trattativa__c trat) {
		
		return new Z_Righe_MDN__c(	Name			= 'righe',
									Trattativa__c	= trat.Id,
									Z_Prodotto__c	= prod.Id,
									Z_GG_Rif__c		= acc.Id,
									Z_Contributo__c = 200,
									Z_NC_Oneshot__c = 'causale',
									Z_Fatt_Pot__c	= 0);
	}
}