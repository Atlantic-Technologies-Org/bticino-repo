@isTest
public class Test_RichiestaReso {

    public static testmethod void testTrigger(){
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        Account acc = TestMethod_Data.createAccountNew('milano', '20100', 'MI');
        insert acc;
        system.debug('§§§§§§§§'+acc.Z_IDCliente__c);
        Test.startTest();
        Z_RichiestaReso__c richReso = new Z_RichiestaReso__c();
        //richReso.Z_RegionTitolare__c = 'R31'; set owner
        richReso.OwnerId = [Select Id from user where lastname = 'ownerUser' Limit 1].Id;
        richReso.Z_RitiroCliente__c = true;
        insert richReso;
        /*richReso.OwnerId = [Select Id from user where lastname = 'Manager' Limit 1].Id;

        update richReso;*/
        // test LCC_EsicDestinations, getRichiestaReso()
        LCC_EsicDestinations.returnClass ret = new LCC_EsicDestinations.returnClass(richReso, new List<String>());
        ret = LCC_EsicDestinations.getRichiestaReso(richReso.Id);
        system.assert(ret == null);
        //account acc = [Select Id, Z_IDCliente__c from account limit 1];
        richReso.Z_Cliente__c = acc.Id;
        update richReso;
        ret = LCC_EsicDestinations.getRichiestaReso(richReso.Id);
        acc.Z_IDCliente__c = '487859-000';
        update acc;
        ret = LCC_EsicDestinations.getRichiestaReso(richReso.Id);
        system.assert(ret.destinations[0] == '1234-1');

        //test Update destinations
        Id resoId = richReso.Id;
        string sReturn = LCC_EsicDestinations.updateDestination(resoId, '2222');
        system.assert(String.isBlank(sReturn),'Nessun errore atteso invec di ['+ sReturn +']');
        
        sReturn = LCC_EsicDestinations.updateDestination(resoId, '');
        system.assert(sReturn == 'Errore: non è stata scelta nessuna destinazione');
        
        sReturn = LCC_EsicDestinations.updateDestination(resoId, '222222222222222222222');
        system.assert(String.isNotBlank(sReturn) && sReturn.startsWith(LCC_EsicDestinations.prefixErrLength));
        delete richReso;
        
        ret = LCC_EsicDestinations.getRichiestaReso(resoId);
        system.assert(ret == null);
        
        sReturn = LCC_EsicDestinations.updateDestination(resoId, '2222');
        system.assert(sReturn == 'Errore: la richiesta reso è stata cancellata');
        
        Test.stopTest();
    }

    public static testmethod void testInserisciAllegati(){
      //Creo il cap, la nazione e il codice oggetto per l'entità account
      Z_CAP__c cap = TestMethod_Data.createCAP();
      insert cap;

      Z_Nazione__c nazione = TestMethod_data.createNazione();
      insert nazione;

      Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
      insert codOgg;

      Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
      insert codServCS;
      Account acc = TestMethod_Data.createAccountNew('milano', '20100', 'MI');
      insert acc;
      system.debug('§§§§§§§§'+acc.Z_IDCliente__c);
      Test.startTest();
      Z_RichiestaReso__c richReso = new Z_RichiestaReso__c();
      //richReso.Z_RegionTitolare__c = 'R31'; set owner
      richReso.OwnerId = [Select Id from user where lastname = 'ownerUser' Limit 1].Id;
      richReso.Z_RitiroCliente__c = true;
      insert richReso;
      String resoId = richReso.Id;

      InserisciAllegatiController ia = new InserisciAllegatiController();
      ia.UpdateContents(resoId);
    }

    @testSetup
    public static void testSetup(){

        User regManager = TestMethod_Data.createUser();
        regManager.lastName = 'Manager';
        regManager.ProfileId = cost.PROFILE_RM;
        //regManager.Z_Region_Utente__c = 'R31'; //set role
        regmanager.UserRoleId = TestMethod_Data.getRoleByName('SEG-M4').Id;
        insert regManager;

        User newUser = TestMethod_Data.createUser();
        newUser.lastName = 'ownerUser';
        newUser.ProfileId = [Select Id from Profile where name = 'Z_DCI_COMMERCIALE' Limit 1].Id;
        //newUser.Z_Region_Utente__c = 'R31'; //set role
        newUser.UserRoleId = TestMethod_Data.getRoleByName('SEG-M4').Id;
        insert newUser;


    }
}