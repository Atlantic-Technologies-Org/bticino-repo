@isTest
public class Test_SelezioneCorsi {

    /* ***************************************** *
     * Test delle CLASSI e dei TRIGGER dei Corsi
     * ***************************************** */

    // D. Tecci: 25.11.2016
    //18/12/2017:ABorsani:revisione metodi di test
    static testMethod void testClassiCORSI_01() {
    
         /* Test CLASSI:
          * SelezioneCorsi
          */
        
        Test.startTest();
        
        Account acc = [select id
                        from Account
                        limit 1];
        
        Contact nom = [select id
                        from Contact
                        limit 1];
        
        Campaign corso = Test_Corsi.creaCorso();
        corso.Z_TargetTipo__c ='Tutti';
        insert corso;
        
        // Recupero la pagina
        ApexPages.currentPage().getParameters().put('idNom', nom.Id);
        SelezioneCorsi that2 = new SelezioneCorsi(new ApexPages.StandardController(new contact()));
        
        CampaignMember cm = Test_Corsi.creaInvitato(corso, nom);
        cm.Z_Presenza_a_pranzo__c = true;
        insert cm;
        
        System.debug('Test_SelezioneCorsi - CustomCorsi: ' + JSON.serialize(that2.customCorso));
        
        // Richiamo i metodi
        that2.findCorso();
        System.debug('Test_SelezioneCorsi - CustomCorsi: ' + JSON.serialize(that2.customCorso));
        /*that2.loca = 'MILANO';
        that2.findCorso();
        System.debug('Test_SelezioneCorsi - CustomCorsi: ' + JSON.serialize(that2.customCorso));
        that2.loca = '';
        that2.Corso = 'PROVA';
        that2.findCorso();
        that2.loca = 'MILANO';
        that2.findCorso();*/

        that2.saveInv();
        //that2.saveIscr();
        
        that2.customCorso.get(0).invitato = true;
        that2.customCorso.get(0).corso.Z_CF_Selezionato__c = true;
        that2.saveInv();
        //that2.saveIscr();
        
        that2.customCorso.get(0).invitato = false;
        that2.customCorso.get(0).selezionato = true;
        that2.customCorso.get(0).corso.Z_CF_Selezionato__c = true;
        that2.saveInv();
        //that2.saveIscr();
        that2.nominativo.Email = null;
        
        that2.customCorso.get(0).invitato = false;
        that2.customCorso.get(0).selezionato = false;
        that2.customCorso.get(0).corso.Z_CF_Selezionato__c = true;
        System.debug('Test_SelezioneCorsi - CustomCorsi: ' + JSON.serialize(that2.customCorso));
        that2.saveInv();
        
        that2.nominativo.Email = 'dtecci@atlantic.it';
        that2.saveInv();
        //that2.saveIscr();
        //that2.savePranzo();
        that2.verificaChiusura(corso.Id);
        
        that2.annulla();
        
        that2.customCorso.get(0).invitato = false;
        that2.customCorso.get(0).selezionato = false;
        that2.customCorso.get(0).corso.Z_CF_Selezionato__c = true;
        that2.annulla();
        
        that2.customCorso.get(0).invitato = true;
        that2.customCorso.get(0).selezionato = true;
        that2.customCorso.get(0).corso.Z_CF_Selezionato__c = true;
        that2.annulla();
        that2.cancel();
        
        Test.StopTest();
    }
    
    //18/12/2017:ABorsani:revisione metodi di test
    static testMethod void testClassiCORSI_02(){
        
        Test.startTest();
        
        Account acc = [select id
                        from Account
                        limit 1];
        
        Contact nom = [select id
                        from Contact
                        limit 1];

        //Inseriamo un altro corso e senza selezionarlo
        Campaign corso2 = Test_Corsi.creaCorso();
        corso2.Status = Cost.STATO_ISCRIZIONE;
        corso2.Z_CF_Selezionato__c = false;
        insert corso2;
        
        // Recupero la pagina
        ApexPages.currentPage().getParameters().put('idNom', nom.Id);
        SelezioneCorsi that3 = new SelezioneCorsi(new ApexPages.StandardController(new contact()));
        
        CampaignMember cm = Test_Corsi.creaInvitato(corso2, nom);
        cm.Z_Presenza_a_pranzo__c = true;
        insert cm;
        
        //that3.saveIscr();
        //that3.savePranzo();
        that3.annulla();
        
        that3.findCorso();
        that3.saveInv();
        
        Test.stopTest();
    }
    
    //18/12/2017:ABorsani:revisione metodi di test
    static testMethod void testClassiCORSI_03(){
        
        Test.startTest();
        
        Account acc = [select id
                        from Account
                        limit 1];
        
        Contact nom = [select id
                        from Contact
                        limit 1];
        
        // Recupero la pagina con una utenza custom diversa da DSI
        User tmpUser = TestMethod_Data.createUser();
        tmpUser.ProfileId = UserInfo.getProfileId();
        insert tmpUser;
        
        system.runAs(tmpUser){
            
            ApexPages.currentPage().getParameters().put('idNom', nom.Id);                    
            SelezioneCorsi that4 = new SelezioneCorsi(new ApexPages.StandardController(new contact()));    
        }
        
        // Recupero la pagina con una utenza FTC
        String profFTC = '%FTC%';
        Profile prof = [Select Id
                        From Profile
                        Where Name like :profFTC
                        limit 1];
                        
        User ftcUser = TestMethod_Data.createUser();
        ftcUser.ProfileId = prof.Id;
        
        system.runAs(ftcUser){
            
            ApexPages.currentPage().getParameters().put('idNom', nom.Id);
            try{                   
                SelezioneCorsi that5 = new SelezioneCorsi(new ApexPages.StandardController(new contact()));
            }catch(Exception e){}    
        }
        
        Test.stopTest();
    }
    
    @testSetup
    static void generateData(){
        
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
        
        //TestMethod_Data.createIncidenze(); 
        
        //Creazione custom setting per escludere campagna privacy contatto
        TestMethod_Data.createCampaignCustomSetting();
        
        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;
        insert acc;
        
        //Creazione Contatto
        Contact nom         = TestMethod_Data.creaContact(acc);
        nom.Email           = 'x.y@z.it';
        insert nom;
    }
}