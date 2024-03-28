@IsTest public class Test_Batch_MoveChildsMerged {

    public static testMethod void Test_Batch_MoveChildsMerged() {
        //Variabili per la creazione dell'account
        Z_CAP__c cap = null;
        Z_Nazione__c nazione = null;
        Z_Codice_Oggetto__c codOgg = null;
        Codice_Servizi__c codServCS = null;

        //Creazione degli account per il batch
        cap = TestMethod_Data.createCAP();
        insert cap;
        nazione = TestMethod_Data.createNazione();
        insert nazione;
        codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account accSource = TestMethod_Data.createAccount();
        insert accSource;

        cap = TestMethod_Data.createCAP();
        insert cap;
        nazione = TestMethod_Data.createNazione();
        insert nazione;
        codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account accTarget = TestMethod_Data.createAccount();
        accTarget.Name = 'Secondo Account';
        insert accTarget;

        //Creazione dell'account per mandare in catch l'execute
        cap = TestMethod_Data.createCAP();
        insert cap;
        nazione = TestMethod_Data.createNazione();
        insert nazione;
        codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        Account accRef = TestMethod_Data.createAccount();
        insert accRef;
        //Creazione opportunity legata al source
        Opportunity oppor = new Opportunity(Name = 'ProvaOpp', StageName = 'Qualifica', CloseDate = Date.today().addDays(1), AccountId = accSource.Id);
        oppor.Stato__c = 'Vendita';
        insert oppor;

        //Creazione del profilo e utente da assegnare a accSource
        Profile amministratore = TestMethod_Data.getProfileAdministrator();
        User ownerSource = TestMethod_Data.createUser();
        ownerSource.ProfileId = amministratore.Id;
        insert ownerSource;

        //Assegno all'account l'owner appena creato
        accSource.OwnerId = ownerSource.Id;
        update accSource;

        //Copia di accSource per il catch
        Account copia = accSource.clone(false, true, true, true);
        insert copia;

        //Creo la Note
        Note nota = new Note();
        nota.Title = 'Nota per elenchi correlati';
        nota.ParentId = accSource.Id;
        insert nota;

        // Record per il custom settings degli elenchi correlati
        MergeRelatedList__c cs = new MergeRelatedList__c();
        cs.Name = 'Opportunity';
        cs.Field__c = 'AccountId';
        cs.isHardCopy__c = false;
        System.debug('custom setting: ' + cs);
        MergeRelatedList__c cs1 = new MergeRelatedList__c();
        cs1.Name = '1#Account';
        cs1.Field__c = 'Z_Consorzio__c';
        cs1.isHardCopy__c = false;
        MergeRelatedList__c cs2 = new MergeRelatedList__c();
        cs2.Name = '2#Account';
        cs2.Field__c = 'Z_Gruppo__c';
        cs2.isHardCopy__c = false;
        MergeRelatedList__c cs3 = new MergeRelatedList__c();
        cs3.Name = '3#Account';
        cs3.Field__c = 'Z_Sede_MO__c';
        cs3.isHardCopy__c = false;
        MergeRelatedList__c cs4 = new MergeRelatedList__c();
        cs4.Name = 'Note';
        cs4.Field__c = 'ParentId';
        cs4.isHardCopy__c = true;
        insert cs;
        insert cs1;
        insert cs2;
        insert cs3;
        insert cs4;

        //Custom Settings per le email
        Utility__c Ut = new Utility__c();
        Ut.Email_Errori_Merge__c = 'mmarinelli@atlantic-technologies.com,escudo@atlantic-technologies.com';
        insert Ut;

        //Lista degli elenchi correlati
        List<MergeRelatedList__c> lists = MergeRelatedList__c.getAll().values();
        System.debug('lists: ' + lists);
        List<MergeRelatedList__c> listOfChilds = lists;
        System.debug('listOfChilds: ' + listOfChilds);

        Test.startTest();
        // Happy flow        
        Batch_MoveChildsMerged Bat = new Batch_MoveChildsMerged();
        Bat.currentIndex = 0;
        Bat.listOfChilds = lists;
        Bat.idAccountTarget = accTarget.Id;
        Bat.idAccountSource = accSource.Id;
        Database.executeBatch(Bat);

        //errore nel catch dell'execute
        copia.Z_Flag_Gruppo__c = true;
        update copia;
        accRef.Z_Gruppo__c = copia.Id;
        update accRef;
        Bat = new Batch_MoveChildsMerged();
        Bat.currentIndex = 0;
        Bat.listOfChilds = lists;
        Bat.idAccountTarget = accTarget.Id;
        Bat.idAccountSource = copia.Id;
        Database.executeBatch(Bat);

        Test.stopTest();
    }

}