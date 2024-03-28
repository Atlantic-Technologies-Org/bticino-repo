@isTest
public class Test_RichiestaAllestimentoController {
	
    public static testmethod void getPuntiVendita(){
        Account accNoPV = TestMethod_Data.createAccount();
        accNoPV.Name = 'testAcc2';
        insert accNoPV;
        
        Z_RichiestaAllestimento__c ra = [SELECT Id, Z_Account__c FROM Z_RichiestaAllestimento__c LIMIT 1];
        RichiestaAllestimentoController.getPuntiVendita(ra.Id);
        RichiestaAllestimentoController.getPuntiVendita(ra.Z_Account__c);
        RichiestaAllestimentoController.getPuntiVendita(accNoPV.Id);
    }
    
    public static testmethod void getTipologieConfig(){
        RichiestaAllestimentoController.getTipologieConfig();
    }
    
    public static testmethod void saveRichiestaAllestimento(){
        Z_RichiestaAllestimento__c ra = [SELECT Id, Z_Account__c FROM Z_RichiestaAllestimento__c LIMIT 1];
        RichiestaAllestimentoController.saveRichiestaAllestimento(ra);
    }
    
    public static testmethod void upsertAllestimento(){
        Z_RichiestaAllestimento__c ra = [SELECT Id, Z_Account__c FROM Z_RichiestaAllestimento__c LIMIT 1];
        Z_AllestimentoPV__c apv = TestMethod_Data.createAllestimentoPuntoVendita();
        RichiestaAllestimentoController.upsertAllestimento(apv, ra.Id);
    }
    
    public static testmethod void getRichiestaAllestimento(){
        Z_RichiestaAllestimento__c ra = [SELECT Id, Z_Account__c FROM Z_RichiestaAllestimento__c LIMIT 1];
        RichiestaAllestimentoController.getRichiestaAllestimento(ra.Id);
    }
    
    public static testmethod void getAllestimentoProducts(){
        Z_RichiestaAllestimento__c ra = [SELECT Id, Z_Account__c FROM Z_RichiestaAllestimento__c LIMIT 1];
        Z_AllestimentoPV__c apv = [SELECT Id FROM Z_AllestimentoPV__c LIMIT 1];
        RichiestaAllestimentoController.getAllestimentoProducts('Totem', ra.Id, apv.Id);
    }
    
    public static testmethod void getProdottiAllestimento(){
        Z_AllestimentoPV__c apv = [SELECT Id FROM Z_AllestimentoPV__c LIMIT 1];
        RichiestaAllestimentoController.getProdottiAllestimento(apv.Id);
    }
    
    public static testmethod void updateProdottiAllestimento(){
        List<Z_ProdottoAllestimento__c> pa2del = [SELECT Id FROM Z_ProdottoAllestimento__c];
        Z_AllestimentoPV__c apv = [SELECT Id FROM Z_AllestimentoPV__c LIMIT 1];
        Z_ImmagineProdotto__c ip = [SELECT Id FROM Z_ImmagineProdotto__c LIMIT 1];
        Z_ProdottoAllestimento__c pa = TestMethod_Data.createProdottoAllestimento(apv.Id, ip.Id);
        List<Z_ProdottoAllestimento__c> pa2add = new List<Z_ProdottoAllestimento__c>();
        pa2add.add(pa);
        RichiestaAllestimentoController.updateProdottiAllestimento(pa2add, pa2del, apv.Id);
    }
    
    public static testmethod void allestimentoPvtrigger(){
        Z_AllestimentoPV__c apv = [SELECT Id FROM Z_AllestimentoPV__c LIMIT 1];
        delete apv;
    }
    
    public static testmethod void richiestaAllestimentoTrigger(){
        Z_RichiestaAllestimento__c ra = [SELECT Id, Z_Account__c FROM Z_RichiestaAllestimento__c LIMIT 1];
        delete ra;
    }
    
    @testSetup 
    public static void setupData() {
        // Creo un cliente installatore
        
        //Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();
		
		system.runAs(us){
		
			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    Z_CAP__c cap = TestMethod_Data.createCAP();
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
        
        //Creazione cliente
        
        Account acc = TestMethod_Data.createAccount();
        insert acc;
        
        Z_PuntoVendita__c pv = TestMethod_Data.createPuntoVendita(acc.Id);
        insert pv;
        
        Z_RichiestaAllestimento__c ra = TestMethod_Data.createRichiestaAllestimento(pv.Id, acc.Id);
        ra.Z_DataRichiesta__c = Date.today();
        insert ra;
        
        Z_TipologiaAllestimento__c ta = TestMethod_Data.createTipologiaAllestimento();
        insert ta;
        
        Z_AllestimentoPV__c apv = TestMethod_Data.createAllestimentoPuntoVendita(ra.Id);
        insert apv;
        
       	Z_ImmagineProdotto__c ip = TestMethod_Data.createImmagineProdotto();
        insert ip;
        
        Z_ProdottoAllestimento__c pa = TestMethod_Data.createProdottoAllestimento(apv.Id, ip.Id);
        insert pa;
        
        //Z_ProdottoAllestimento__c pa = TestMethod_Data.createProdottoAllestimento();
    }
}