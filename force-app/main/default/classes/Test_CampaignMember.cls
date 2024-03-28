@isTest
public class Test_CampaignMember {

	//Copertura
	//1) metodo CampaignMemberHandler.registraTOAltriMembriCliente
	//2) metodo CampaignMemberHandler.registrazioneTrattTO
	//3) classe Util_CampMemb
	//4) classe Util_Maps
	static testMethod void Test_registraTOAltriMembriCliente(){
		
		Test.startTest();
		
		Map<Id,Contact> mapCon = new Map<Id,Contact>([select id, AccountId
														from Contact]);
		
		Map<Id,Account> mapAcc = new Map<Id,Account>([select id
													from Account]);
		
		Map<Id,Campaign> mapCamp = new Map<Id,Campaign>([select id
														from Campaign]);
		
		
		//Creazione membri campagna
 		List<CampaignMember> listCM = new List<CampaignMember>();
 		CampaignMember tmpCM;
 		
 		List<Contact> 	listCon = mapCon.values();
 		integer 		conSize = listCon.size();
 		integer 		k = 2;
 		for(integer i=0; i<conSize; i++){
 			
			tmpCM 				= TestMethod_Data.createCampaignMember();
        	tmpCM.ContactId 	= listCon.get(i).Id;
        	tmpCM.CampaignId 	= mapCamp.values().get(0).Id;
        	
        	if(i<k)
        		tmpCM.Z_RegistrTransfOrd__c = true;
        		
			listCM.add(tmpCM);
		}
 		
        insert listCM;
		
		integer a = 0;
		for(CampaignMember cm: checkCampMemb(listCM)){
			
			system.assert(cm.Z_RegistrTransfOrd__c,'Atteso campo Z_RegistrTransfOrd__c uguale a true');
			
			if(a<k)
				system.assert(!cm.Z_AcquistoSecondario__c,'Atteso Z_AcquistoSecondario__c uguale a false per i membri '+
															'che hanno effettuato la generazione della TO');
			else
				system.assert(cm.Z_AcquistoSecondario__c,'Atteso Z_AcquistoSecondario__c uguale a true per i membri '+
															'che NON hanno effettuato la generazione della TO');
															
			a++;
		}
		
		Test.stopTest();
	}
	
	static List<CampaignMember> checkCampMemb(List<CampaignMember> listCM){
		
		return [select id, Z_RegistrTransfOrd__c, Z_AcquistoSecondario__c
				from CampaignMember
				where id in :listCM];
	}

    @testSetup
    static void generateData(){
    	
    	//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_Cap__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        //Creazione custom setting per escludere campagna privacy contatto
        TestMethod_Data.createCampaignCustomSetting();
    	
    	//Creazione campagna email e cartacea 
     	Campaign__c campCS = Campaign__c.getInstance();
     	String year = String.valueOf(Date.today().year()+5);
     	
     	List<Campaign> listCamp= new List<Campaign>();

 		Campaign camp = TestMethod_Data.createCampaign();
 		camp.Name = campCS.NomeEmail__c + ' - ' + year;
 		listCamp.add(camp);
 		
 		camp = TestMethod_Data.createCampaign();
 		camp.Name = campCS.NomeCartaceo__c + ' - ' + year;
 		listCamp.add(camp);
 		
 		insert listCamp;
 		//
    	
    	List<Account> listAcc = new List<Account>();
    	Account acc;
    	
    	for(integer i=0; i<2; i++){
    	
    		acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
    		acc.Name+= ''+i;
        	listAcc.add(acc);
    	}
        insert listAcc;
        
        //Creazione nominativi da inserire sulle campagne
		List<Contact> listCon = new List<Contact>();
		Contact con;
		
		for(integer i=0;i<6;i++){
			con = TestMethod_Data.creaContact(listAcc[Math.mod(i,2)]);
			con.LastName	=	con.LastName+'_'+i; 
			
			listCon.add(con);
		}
        insert listCon;
        
    }
    
}