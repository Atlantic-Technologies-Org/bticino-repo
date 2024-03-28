/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class Test_ConsoleProdotti {
 
    static testMethod void myUnitTest() {
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
    	 /*
         Profile p = [select id from profile where name like '%Amministratore%']; 
         User utente = new User(alias = 'standt', email='standarduser@testorg.com', 
         						emailencodingkey='UTF-8', lastname='Testing1', languagelocalekey='en_US', 
         						localesidkey='en_US', profileid = p.Id, 
        						timezonesidkey='America/Los_Angeles', username='UPSalesTeam@testorg.com');
        */
         User utente = TestMethod_Data.createUser();
         utente.ProfileId = UserInfo.getProfileId();
         insert utente;
         //Creazione secondo cliente ed associazione all'utente dsi
        
        /*Account acc =  [Select Id, Z_Descrizione_Nazione__c, Name, Z_Stato_Fatt__c, Z_Partita_IVA__c, Z_Codice_Fiscale__c, BillingStreet, BillingCity, BillingPostalCode, BillingState, BillingCountry From Account Where Z_Stato_Fatt__c=false AND Z_Partita_IVA__c!=null AND Z_Partita_IVA__c!='' AND Z_MACROCATEGORIA__c=:Cost.MACROCAT_GG AND Z_Stato_Cliente__c=:Cost.cliAttivo limit 1];
        system.debug('!!££$$ account: '+acc);
        
        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);
        
        //Creazione Trattativa associata ad un cliente
        Opportunity oppty = TestMethod_Data.createOppty05();
        oppty.Z_GGRiferimento__c = acc.Id;
        oppty.Z_Modalita_di_recupero__c = Cost.MR02;
        oppty.Account__c = acc.ID;
        insert oppty;*/
        
        VariabiliStatiche.runTestForOpptyCheckModRec = true;
    	
       Account acc = testMethod_Data.createAccount();
       acc.Z_Macrocategoria__c = Cost.MACROCAT_GG;
       //Cliente fatturabile
       //acc.Z_Stato_Fatt__c = false;
       insert acc;
       WFCAFGUtilities.stop = false;
            
       //Creo opportunità in modalità recupero "Nota di credito"
       Opportunity oppty05_NC = testMethod_Data.createOppty05();
       oppty05_NC.Z_Modalita_di_recupero__c= Cost.MR02;
       oppty05_NC.Z_GGRiferimento__c = acc.Id;
	   oppty05_NC.AccountId= acc.id;
       oppty05_NC.Stato__c = 'Vendita';
	   insert oppty05_NC;
            
        Test.startTest();
        
        //Inserimento trattativa associata ad un cliente

        
        Product2 pp = new Product2();
        pp.RecordTypeId=Cost.RECORD_TYPE_MACROFAMIGLIA; //padre
        pp.Name='Prodotto Padre Test'; 
        pp.Z_MDN__c='01;03;09';
        pp.IsActive = true;
        
        insert pp;
        
        Product2 pr = new Product2();
        pr.Z_Macrofamiglia__c=pp.id; 
        pr.RecordTypeId=Cost.RECORD_TYPE_SQUADRA; //figlio
        pr.Name='Prodotto Figlio Test';
        pr.IsActive = true;
        insert pr;
        
        PageReference testPage = Page.consoleProdotti;
		Test.setCurrentPage(testPage);
		
		ConsoleProdotti_Controller controller = new ConsoleProdotti_Controller();
 		controller.filtroSelezionato=pp.RecordTypeId;
 		controller.listProdSel.add(pr.Id);
 		controller.listProdSel.add(pp.Id);
		controller.changeProd();
		controller.getProdotti();
		controller.visualizzaProdotti();

		controller.livelliSucc=true;
        controller.visualizzaProdottiSel();
		controller.prodotto.Z_MKO_Dedicato__c=utente.Id;
		controller.prodotto.Z_SOG_EXTRA__c=44;
		controller.prodotto.Z_SOG_RECUP__c=4500;
		controller.salva();
		controller.filtroSelezionato=pr.RecordTypeId;
		controller.changeProd();
		controller.getProdotti();
		controller.visualizzaProdotti();
		controller.livelliSucc=false;
		controller.prodotto.Z_MKO_Dedicato__c=utente.Id;
		controller.prodotto.Z_SOG_EXTRA__c=47;
		controller.prodotto.Z_SOG_RECUP__c=4500;
		controller.salva();
		controller.prodotto.Z_MKO_Dedicato__c=null;
		controller.prodotto.Z_SOG_EXTRA__c=44;
		controller.prodotto.Z_SOG_RECUP__c=4500;
		controller.salva();
		controller.annulla();

        controller.getSconto();
        controller.getValore();
        controller.getCodice();
        controller.getNomeP();
        controller.getMargine();
        controller.getScostamento();
        controller.getMarginMedia();
        controller.getValoreMassimoExtrasconto();
        controller.getMrAbilitate();
        controller.getCompatibilitaSquadre();
        controller.getSogliaProgetto();
    }
}