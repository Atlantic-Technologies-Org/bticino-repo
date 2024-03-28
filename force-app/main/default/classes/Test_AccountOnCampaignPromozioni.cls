@isTest
public class Test_AccountOnCampaignPromozioni {
    
    static testMethod void accCampPromo(){
        
        Test.startTest();
        
        
        String nomeCampagna     =   '';
        String nomeMembro       =   '';
        String statoMembro      =	'';
        String statoCampaign    = 	'';
        String idProva          = 	'';
        
        Account acc = [select id
                        from Account
                        limit 1];
                        
        Campaign c = [select id,Name,Status,Type
                        from Campaign
                        limit 1];
        
        String tipoCampaign     =   c.Type;
        
        AccountOnCampaignPromozioni.CampOnAcc coa = new AccountOnCampaignPromozioni.CampOnAcc(tipoCampaign, new CampaignMember(Campaign=c));
        
        //Copertura eccezione per account senza nominativi
        AccountOnCampaignPromozioni accProm =  new AccountOnCampaignPromozioni(new ApexPages.StandardController(acc));
		
		Test.stopTest();
    }
    
    //Copertura classe CreaOpportunityNew
    static testMethod void accCampPromoCont(){
             
        Test.startTest();
           
        Account acc = [select id, Z_Codice_Servizi__c, Z_MacroCat__c
                        from Account
                        limit 1];
                        
        Campaign c = [select id
                        from Campaign
                        limit 1];
                        
        WFCAFGUtilities.stop = false;
		Contact con = TestMethod_Data.creaContact(acc);
        insert con;
        
        //Copertura eccezione per account senza nominativi
        AccountOnCampaignPromozioni accProm = new AccountOnCampaignPromozioni(new ApexPages.StandardController(acc));
        
		Contact conAP = accProm.Contatto;

        //CreaOpportunityNew.faketest();    /*Dario Buitta 2023-09-22 Pulizia
        
        Test.stopTest();
    }
    
    //Copertura caso campagna "Criteri"
    static testMethod void accCampCriteri(){
           
		Test.startTest();
		     
        Account acc = [select id, Z_Codice_Servizi__c, Z_MacroCat__c
                        from Account
                        limit 1];
        
		Contact con = TestMethod_Data.creaContact(acc);
        insert con;
                       
        Campaign camp= [select id
                        from Campaign
                        limit 1];
     
     	Opportunity opp = [select id
     						from Opportunity
     						limit 1];
     						
     	//Definizione campagna criteri
     	camp.Z_TargetTipo__c 			= SF1_AccountCampaignPromozioni.targetCrit;
     	camp.Z_TargetMacrocategoria__c	= acc.Z_MacroCat__c;
     	update camp;
     	
     	AccountOnCampaignPromozioni accProm =  new AccountOnCampaignPromozioni(new ApexPages.StandardController(acc));
     	//system.assert(!accProm.listCM.isEmpty(),'Attesa individuazione risultati');
     	
		Test.stopTest();                   
    }
    
    //Copertura caso campagna "Tutti"
    static testMethod void accCampTutti(){
           
		Test.startTest();
		     
        Account acc = [select id, Z_Codice_Servizi__c, Z_MacroCat__c
                        from Account
                        limit 1];
        
		Contact con = TestMethod_Data.creaContact(acc);
        insert con;
                       
        Campaign camp= [select id
                        from Campaign
                        limit 1];
     
     	Opportunity opp = [select id
     						from Opportunity
     						limit 1];
     						
     	//Definizione campagna criteri
     	camp.Z_TargetTipo__c 			= SF1_AccountCampaignPromozioni.targetAll;
     	//camp.Z_TargetMacrocategoria__c	= acc.Z_MacroCat__c;
     	update camp;
     	
     	AccountOnCampaignPromozioni accProm =  new AccountOnCampaignPromozioni(new ApexPages.StandardController(acc));
     	//system.assert(!accProm.listCM.isEmpty(),'Attesa individuazione risultati');
     	
		Test.stopTest();                   
    }
    
    //Copertura caso membro campagna
    static testMethod void accCampMember(){
           
		Test.startTest();
		     
        Account acc = [select id, Z_Codice_Servizi__c, Z_MacroCat__c
                        from Account
                        limit 1];
        
		Contact con = TestMethod_Data.creaContact(acc);
        insert con;
                       
        Campaign camp= [select id
                        from Campaign
                        limit 1];
     
     	//Aggiunta membro campagna
     	insert new CampaignMember(contactId		= con.Id,
     								campaignId 	= camp.Id);
     	
     	AccountOnCampaignPromozioni accProm =  new AccountOnCampaignPromozioni(new ApexPages.StandardController(acc));
     	//system.assert(!accProm.listCM.isEmpty(),'Attesa individuazione risultati');
     	
		Test.stopTest();                   
    }
    
    @testSetup
    static void generateData(){
        
        Z_CAP__c cap;
        
        system.runAs(new User(id=userInfo.getUserId())){

	        //Dario Buitta 2023-09-22 Pulizia
	        Utility__c util = new Utility__c();
	        util.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
	        insert util;
        
            //Creo il cap, la nazione e il codice oggetto per l'entità account
            cap = TestMethod_Data.createCAP();
            insert cap;
            
            Z_Nazione__c nazione = TestMethod_data.createNazione();
            insert nazione;
            
            Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
            insert codOgg;
            
            Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
            insert codServCS;
            
            //Creazione custom setting per escludere campagna privacy contatto
            TestMethod_Data.createCampaignCustomSetting();
        }
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;
        
        Opportunity opp 		= TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_08, Cost.STAGE_NAME_BOZZA,
        															Cost.CANALE_SELLOUT, Cost.Articolo, Cost.MR04);
		opp.AccountId 			= acc.Id;
		opp.Z_GGRiferimento__c 	= acc.Id;
        opp.Z_MotivoSpesa__c 	= '08';
	    opp.StageName           = 'Qualifica';  //Dario Buitta 2023-09-22 Pulizia
	    opp.Stato__c            = 'Vendita';    //Dario Buitta 2023-09-22 Pulizia
		insert opp;
		
        opp.StageName 			= SF1_AccountCampaignPromozioni.stageTempl;
        update opp;

	    /*Dario Buitta 2023-09-22 Pulizia
        Campaign camp 				= TestMethod_Data.createCampaign();
        camp.EndDate				= date.today().addDays(5);
        camp.Status					= SF1_AccountCampaignPromozioni.stageCamp;
        camp.Type 					= SF1_AccountCampaignPromozioni.tipoCamp;
        camp.Z_Template_Promo_TO__c = opp.Id;
        insert camp;*/


	    //Dario Buitta 2023-09-22 Pulizia
	    //Creazione cliente
	    Account accInst = TestMethod_Data.createAccount();
	    accInst.Z_Provincia_sede_legale__c = '123';
	    insert accInst;

	    //Recupero campi Codice Servizi e Macro Cat dell'account
	    /*accInst = [select id, Name, Z_Codice_Servizi__c,Z_MacroCat__c
					from Account
					where id=:accInst.Id];*/
	    WFCAFGUtilities.stop = false;

	    List<RecordType> rtList = [SELECT Id FROM RecordType WHERE SobjectType = 'Trattativa__c' AND DeveloperName = 'Bozza' LIMIT 1];
	    String recordTypeIdBozza = rtList[0].Id;

	    Date periodoDal = Date.today();
	    Date periodoAl = periodoDal.addDays(2);

	    Z_Nazione__c nazione = new Z_Nazione__c();
	    nazione.Z_Codice__c = 'IT';
	    insert nazione;
	    Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
	    co.Z_Oggetto__c =  'Cliente';
	    co.Z_Ultimo_Utilizzato__c = 23;
	    insert co;

	    Account accgg = new Account();
	    accgg.Z_Da_Prospect__c = true;
	    accgg.Z_Codice_Servizi__c= '15645';
	    accgg.Z_Descrizione_Nazione__c = nazione.Id;

	    accgg.Name = 'accgg';
	    accgg.Z_Partita_IVA__c = '00145541005';
	    accgg.Z_Codice_Fiscale__c = '';
	    accgg.BillingStreet = 'VIA PROVA 27';
	    accgg.BillingCity = 'MILANO';
	    accgg.BillingPostalCode = '21100';
	    accgg.BillingState = 'VA';
	    accgg.BillingCountry = 'IT';
	    accgg.Z_CAP_Sede_Legale__c = '21019';
	    accgg.Z_Localita_sede_legale__c = 'VARESE';
	    accgg.Z_Provincia_sede_legale__c = 'VA';
	    accgg.BillingCountry = 'IT';
	    accgg.Z_Macrocategoria__c = 'ST';
	    accgg.Z_Stato_Fatt__c = false;
	    accgg.Z_MacroCat__c='GG';
	    accgg.Z_Sede_Principale__c=true;
	    accgg.Z_IDCliente__c = '001-23';
	    insert accgg;

	    Test.startTest();
	    Trattativa__c trattativa = new Trattativa__c();
	    trattativa.Tipo_Trattativa__c = '06';
	    trattativa.Tipo_Transfer_Order__c = 'Creazione da Account';
	    trattativa.Modalita_Recupero__c = '	MR04';
	    trattativa.Motivo_Spesa__c = '08';
	    trattativa.Fase__c = '07';
	    trattativa.NotePromo__c = 'testttt';
	    trattativa.QuotaSpesaAttribuire__c = '30%';
	    trattativa.Descrizione__c = 'test'+accInst.Name;
	    trattativa.Canale__c = 'Sell out';
	    trattativa.EnteAttribuzioneSpesa__c = 'M3';
	    trattativa.RecordTypeId = recordTypeIdBozza;
	    trattativa.Famiglia_Articolo__c = 'Articolo';
	    trattativa.Descrizione__c = 'Questa non è una trattativa';
	    trattativa.Cliente__c = accInst.Id;
	    trattativa.Periodo_Dal__c = periodoDal;
	    trattativa.Template_Promo__c = true;
	    trattativa.Periodo_Al__c = periodoAl;
	    trattativa.PromozioneKIT__c = true;
	    trattativa.GG_Punto_Vendita__c = accgg.Id;
	    trattativa.Sede_Invio_MO_NC__c = accgg.Id;
	    insert trattativa;

	    Campaign camp 				= TestMethod_Data.createCampaign();
	    camp.EndDate				= Date.today().addDays(5);
	    camp.Status					= SF1_AccountCampaignPromozioni.stageCamp;
	    camp.Type 					= SF1_AccountCampaignPromozioni.tipoCamp;
	    camp.Z_Template_Promo_TO__c = opp.Id;
	    camp.Template_Promo_TO__c   = trattativa.Id;
	    camp.Z_TargetTipo__c        = SF1_AccountCampaignPromozioni.targetAll;
	    camp.Z_GeneraTrattativa__c  = true;
	    insert camp;
	    Test.stopTest();
    }
}