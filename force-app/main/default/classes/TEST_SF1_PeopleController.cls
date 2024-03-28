@isTest
public class TEST_SF1_PeopleController {
	
    public static testmethod void test(){
            
        Test.startTest();
        
        Account acc = [select id, Z_Macrocat__c
        				from Account
        				limit 1];
        
        Contact nom 		= TestMethod_Data.createNom(acc);
        nom.Email 			= 'x.y@z.it';
        nom.Z_Macrocat__c 	= acc.Z_Macrocat__c;
        VariabiliStatiche.runCreazioneNominativoWeb = true;
        insert nom;

        Lead l=new Lead();
		l.lastName='pippo';
        l.Company='010';
        insert l;
        SF1_PeopleController.getPerson(nom.Id);
        SF1_PeopleController.getPerson(l.Id);
        SF1_PeopleController.getPerson(null);
        SF1_PeopleController.save(nom);
        
        Test.stopTest();
    }
    
    @testSetup
    static void generateData(){
    	
		//Inserimento dati necessari alla creazione del cliente
		Z_CAP__c cap = TestMethod_Data.createCAP();
		insert cap;
		
		Z_Nazione__c nazione = TestMethod_data.createNazione();
		insert nazione;
		
		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		insert codOgg;
		
		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;
		
		//Creazione clienti come sedi principali per ognuno degli utenti creati
		List<Account> listAcc = new List<Account>();
		Account tmpAcc;
		integer i=0;
               
  		tmpAcc             			= TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
  		tmpAcc.Name         		= 'Account name '+ i;
  		tmpAcc.Z_Macrocategoria__c  = Cost.MACROCAT_GG;
  
		if(i==2 || i==3) //i clienti fatturabili non si possono trasferire
			tmpAcc.Z_Stato_Fatt__c  = true;

		i++;
        
      	insert tmpAcc;        //il trigger Account_AI_Deduplica non è massivo
        
		//Creazione Qualifica Contatto
        insert TestMethod_Data.createQualificaContatto('ALTRO');
        
        //Generazione custom setting Campaign__c
   		Campaign__c campCS = TestMethod_Data.createCampaignCustomSetting();
    }
}