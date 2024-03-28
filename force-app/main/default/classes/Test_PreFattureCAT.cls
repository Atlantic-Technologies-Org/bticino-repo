/**
 * Autore: Rosa Pepe
 * Data: 16-01-2012
 *
 *  Classe che contiene i metodi di test relativi ai trigger dell'oggetto Z_FatturaMensileCAT__c.
 */
@isTest
private class Test_PreFattureCAT {
	/*
	Questo metodo di test copre i seguenti Trigger:
	- PreFattureCAT_BI_BU_TitolareCAT= 80%
	*/
    static testMethod void test_fatture() {
    	Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@prefattCAT.it';
    	Account a=TestMethod_Data.createAccount();
    	//a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
        a.Z_Macrocategoria__c= Cost.MACROCAT_IQ;
    	insert a;
    	Contact c=TestMethod_Data.creaContact();
    	c.Z_MacroCat__c = a.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c.AccountId=a.Id;
    	insert c;
    	testUser.ContactId=c.Id;
    	testUser.Z_CAT_Titolare__c=true;
    	system.runAs(testUser){
    		Z_AggregatoFattureMensili__c fm=Test_CreazioneIntervento.creaFatturaMensileCAT();
    		insert fm;
	        Z_FatturaMensileCAT__c fatt=Test_CreazioneIntervento.creaFatturaCAT();
	        fatt.Z_CAT__c=a.Id;
	       	fatt.Z_Periodo__c=fm.id;
	        insert fatt;
    	}
    }
}