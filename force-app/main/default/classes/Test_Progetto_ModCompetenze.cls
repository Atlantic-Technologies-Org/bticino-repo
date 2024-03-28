@isTest
//@isTest(SeeAllData=true)
public class Test_Progetto_ModCompetenze{

    /* ******************************************
     * Test Progetto Classe MOdifica Competenze *
     * ******************************************/

    //RobertoH2o:15/01/2016
    static testMethod void testLavoroCompetenze() {
        
        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;
        
        //Creo un utente appartenente a tale region
        User myUser = TestMethod_Data.createUser();
    
        myUser.ProfileId = UserInfo.getProfileId();
        
        system.runAs(myUser){ 
            // Creazione Custom Setting per invio email
            TestMethod_Data.createEmailCustomSetting();     
        }
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        insert acc;
        
        //TestMethod_Data.createIncidenze();
                
        // Inserisco un progetto che poi vado a ricercare ed un suo clone
        Z_Progetto__c prg = TestMethod_Data.createProgetto(acc , cap, nazione);
        prg.Z_Stato_dell_Opportunit__c = cost.PROGETTO_STATO_IN_PROGETTAZIONE;
        prg.Z_Potenziale_IE__c = 1500;
        prg.Z_Chiusura_Prevista_Progetto__c = date.Today().addDays(30);
        prg.Z_Indirizzo__c = 'Viale Borri';
        prg.Z_Numero_Unit__c = 123;
        
        // Imposto un tipo accordo non abilitato alla creazione AS
        prg.Z_Accordo_S_Tecnico__c = 'ACCORDO IMMOBILIARE';
        insert prg; 
        
        // Inserisco un cliente coinvolto in IN GARA
        Z_Clienti_Coinvolti__c cc1 = TestMethod_Data.createClienteCoinvoltoAcc( prg, acc );
        cc1.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_PROGETTO_ESECUTIVO;
        insert cc1;
        
        test.startTest();
        
        //Creo un utente appartenente a tale region
        myUser = TestMethod_Data.createUser();
    
        myUser.ProfileId = cost.PROFILE_FTC_MKT_GG;
        
        system.runAs(myUser){ 
            apexpages.standardController stdCtrl = new apexpages.standardController (new Z_progetto__c () );
            ProgettoModCompetenze pmc = new ProgettoModCompetenze (stdCtrl); 
            
            stdCtrl = new apexpages.standardController (prg);
            pmc = new ProgettoModCompetenze ( stdCtrl );
          
            pmc.save();
        }
        
        // Inserisco lo user nel team azioni
        Z_Team_Azione__c ta = new Z_Team_Azione__c();
        ta.Z_Progetto__c = prg.id;
        ta.Z_Utente__c = myUser.id;
        ta.Z_Ruolo_Venditore__c = 'Player';
        insert ta;
        
         system.runAs(myUser){
            
            apexpages.standardController stdCtrl = new apexpages.standardController (prg);
            ProgettoModCompetenze pmc = new ProgettoModCompetenze ( stdCtrl );
            
            pmc.save();
         }
        
        test.stopTest();
    } 
}