@isTest
public class Test_InviaMailUfficioLegale {

    @isTest
    public static void Test_InviaMailUfficioLegale_noSent(){
        
        test.startTest();
        
        Account acc = [select 	id
                       from 	account];
        
        acc.Z_AreaAmm__c = 'M1';
        update acc;
        
        map<string,string> mapParams = apexpages.currentPage().getParameters();
        mapParams.put(InviaMailUfficioLegale.paramId,acc.id);
        
        InviaMailUfficioLegale inviaMail = new InviaMailUfficioLegale();
        
        inviaMail.postConstructorAction();
        inviaMail.back();
        
        test.stopTest();
    }
    
    @isTest
    public static void Test_InviaMailUfficioLegale_Sent(){
        
        test.startTest();
        
        Account acc = [select 	id
                       from 	account];
        
        acc.isMailUfficioLegaleSent__c = true;
        update acc;
        
        map<string,string> mapParams = apexpages.currentPage().getParameters();
        mapParams.put(InviaMailUfficioLegale.paramId,acc.id);
        
        InviaMailUfficioLegale inviaMail = new InviaMailUfficioLegale();
        
        inviaMail.postConstructorAction();
        inviaMail.back();
        
        test.stopTest();
    }
    
    @isTest
    static void testEccezione(){
        
        test.startTest();
        
        Account acc = [select 	id
                       from 	account];
        
        acc.isMailUfficioLegaleSent__c = true;
        update acc;
        
        map<string,string> mapParams = apexpages.currentPage().getParameters();
        mapParams.put(InviaMailUfficioLegale.paramId,acc.id);
        
        InviaMailUfficioLegale inviaMail = new InviaMailUfficioLegale();
        
        inviaMail.listAcc = null;
        
        inviaMail.postConstructorAction();
        inviaMail.back();
        
        test.stopTest();
        
    }
    
    @testSetup
    static void setup(){
        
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
		
		//Creazione account
		Account acc = TestMethod_Data.createAccount();
		insert acc;
        
    }
    
}