@IsTest
public class Test_Batch_DeleteContactLead {

    static testMethod void updateContacts() {
        Test.setMock(HttpCalloutMock.class, new Mock_REST_IAM());

        List<Lead> listLea = [
                SELECT Id
                        FROM Lead
        ];

        for (Lead lea : listLea) {
            lea.Z_DaCancellare__c = false;
        }

        update listLea;

        Database.BatchableContext bc;
        Test.startTest();
        Batch_DeleteContactLead b = new Batch_DeleteContactLead();
        Database.executeBatch(b);
        Test.stopTest();
    }

    static testMethod void updateSpecificContacts() {
        Test.setMock(HttpCalloutMock.class, new Mock_REST_IAM());

        Batch_DeleteContactLead.Params param = new Batch_DeleteContactLead.Params();
        param.performAllSteps = false;
        param.updateContacts = true;

        for (Contact con : [
                SELECT Id
                        FROM Contact
        ]) {
            param.listUpdCont.add(con.Id);
        }

        Database.BatchableContext bc;
        Test.startTest();
        Batch_DeleteContactLead b = new Batch_DeleteContactLead(param);
        Database.executeBatch(b);
        Test.stopTest();
    }

    static testMethod void deleteSpecificPUContact() {
        Test.setMock(HttpCalloutMock.class, new Mock_REST_IAM());

        System.debug('asdfghjk');
        List<Contact> listCon = [
                SELECT Id
                        FROM Contact
        ];

        List<Z_PortalUser__c> listPU = new List<Z_PortalUser__c>();

        Z_PortalUser__c tmpPu;
        Integer i = 0;
        for (Contact con : listCon) {

            tmpPu = TestMethod_Data.createPortalUser(con.Id, null);
            tmpPu.Z_Login__c += '' + i;
            tmpPu.Z_isEnabled__c = true;

            listPU.add(tmpPu);
            i++;
        }
        insert listPU;

        Batch_DeleteContactLead.Params param = new Batch_DeleteContactLead.Params();
        param.performAllSteps = false;
        param.deletePUCont = true;

        for (Z_PortalUser__c pu : listPU) {
            param.listDelPUCont.add(pu.Id);
        }

        Database.BatchableContext bc;
        Test.startTest();
        Batch_DeleteContactLead b = new Batch_DeleteContactLead(param);
        Database.executeBatch(b);
        Test.stopTest();
    }

    static testMethod void updateContactsInactive() {
        Test.setMock(HttpCalloutMock.class, new Mock_REST_IAM());

        List<Contact> listCon = [
                SELECT Id
                        FROM Contact
        ];

        for (Contact con : listCon) {

            con.Z_DaCancellare__c = false;
            con.Z_Stato_Nominativo__c = Cost.cliNonAttivo;
        }

        //Elude controllo nominativi disattivi
        VariabiliStatiche.runDisattivaCliente = true;
        //

        update listCon;

        //Ripristina controllo nominativi disattivi
        VariabiliStatiche.runDisattivaCliente = false;
        //

        Database.BatchableContext bc;
        Test.startTest();
        Batch_DeleteContactLead b = new Batch_DeleteContactLead();

        Database.executeBatch(b);

        Test.stopTest();
    }

    static testMethod void updateContactsAccountInactive() {
        Test.setMock(HttpCalloutMock.class, new Mock_REST_IAM());


        Account acc = [
                SELECT Id
                        FROM Account
                        LIMIT 1
        ];

        List<Contact> listCon = [
                SELECT Id, Z_Newsletter__c
                        FROM Contact
        ];

        List<Z_PortalUser__c> listPU = new List<Z_PortalUser__c>();
        Z_PortalUser__c tmpPu;
        Integer i = 0;
        for (Contact con : listCon) {

            tmpPu = TestMethod_Data.createPortalUser(con.Id, null);
            tmpPu.Z_Login__c += '' + i;
            tmpPu.Z_isEnabled__c = true;

            listPU.add(tmpPu);
            i++;
        }
        insert listPU;

        acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
        acc.Z_Stato_Fatt__c = true;
        update acc;

        Account accCheck = [
                SELECT Id, Z_Stato_Cliente__c
                        FROM Account
                        WHERE Id = :acc.Id
        ];

        String status = accCheck.Z_Stato_Cliente__c;
        System.assert(status == Cost.cliNonAttivo, 'Atteso stato cliente uguale a[' + Cost.cliNonAttivo + '] invece di [' + status + ']');

        listCon = [
                SELECT Id, Z_Stato_Nominativo__c, SystemModstamp, Z_Newsletter__c
                        FROM Contact
        ];

        for (Contact con : listCon) {

            status = con.Z_Stato_Nominativo__c = Cost.cliNonAttivo;
            System.assert(status == Cost.cliNonAttivo, 'Atteso stato nominativo uguale a[' + Cost.cliNonAttivo + '] invece di [' + status + ']');
            System.assert(String.isNotBlank(con.Z_Newsletter__c), 'Atteso campo Contact.Z_NewsLetter__c non vuoto');
        }

        Database.BatchableContext bc;
        Test.startTest();
        Batch_DeleteContactLead.Params param = new Batch_DeleteContactLead.Params();
        param.updateContacts = true;

        Batch_DeleteContactLead bdcl = new Batch_DeleteContactLead(param);

        Database.QueryLocator queryLoc = bdcl.start(bc);

        Database.QueryLocatorIterator iter = queryLoc.iterator();

        List<Contact> listConBatch = new List<Contact>();

        while (iter.hasNext()) {
            listConBatch.add((Contact) iter.next());
        }

        bdcl.execute(bc, listConBatch);

        Map<Id, Contact> mapContCheck = new Map<Id, Contact>([
                SELECT Id, Z_Newsletter__c
                        FROM Contact
        ]);
        Contact tmpCon;

        for (Contact con : listCon) {

            tmpCon = mapContCheck.get(con.Id);
            System.assert(String.isBlank(tmpCon.Z_Newsletter__c), 'Atteso campo Contact.Z_NewsLetter__c vuoto dopo esecuzione batch');
        }

        bdcl.finish(bc);

        Test.stopTest();
    }

    static testMethod void updateLeads() {
        Test.setMock(HttpCalloutMock.class, new Mock_REST_IAM());


        List<Contact> listCon = [
                SELECT Id
                        FROM Contact
        ];

        for (Contact con : listCon) {
            con.Z_DaCancellare__c = false;
        }

        update listCon;

        Database.BatchableContext bc;
        Test.startTest();
        Batch_DeleteContactLead b = new Batch_DeleteContactLead();

        Database.executeBatch(b);

        Test.stopTest();
    }

    static testMethod void updateSpecificLeads() {
        Test.setMock(HttpCalloutMock.class, new Mock_REST_IAM());

        Batch_DeleteContactLead.Params param = new Batch_DeleteContactLead.Params();
        param.performAllSteps = false;
        param.updateLeads = true;

        for (Lead lea : [
                SELECT Id
                        FROM Lead
        ]) {
            param.listUpdLead.add(lea.Id);
        }

        Database.BatchableContext bc;
        Test.startTest();
        Batch_DeleteContactLead b = new Batch_DeleteContactLead(param);
        Database.executeBatch(b);

        Test.stopTest();
    }

    static testMethod void deleteSpecificPULead() {
        Test.setMock(HttpCalloutMock.class, new Mock_REST_IAM());


        List<Lead> listLea = [
                SELECT Id
                        FROM Lead
        ];

        List<Z_PortalUser__c> listPU = new List<Z_PortalUser__c>();

        Z_PortalUser__c tmpPu;
        Integer i = 0;
        for (Lead lea : listLea) {

            tmpPu = TestMethod_Data.createPortalUser(null, lea.Id);
            tmpPu.Z_Login__c += '' + i;
            tmpPu.Z_isEnabled__c = true;

            listPU.add(tmpPu);
            i++;
        }
        insert listPU;

        Batch_DeleteContactLead.Params param = new Batch_DeleteContactLead.Params();
        param.performAllSteps = false;
        param.deletePULead = true;

        for (Z_PortalUser__c pu : listPU) {
            param.listDelPULead.add(pu.Id);
        }

        Database.BatchableContext bc;
        Test.startTest();
        Batch_DeleteContactLead b = new Batch_DeleteContactLead(param);
        Database.executeBatch(b);
        Test.stopTest();
    }

    //Copre classe Sched_DeleteContactLead
    static testMethod void Test_SchedDeleteContactLead() {
        Test.setMock(HttpCalloutMock.class, new Mock_REST_IAM());
        Test.startTest();

        System.schedule('my name',
                Util_Scheduler.GetSchedExpression(Datetime.now().addDays(1)),
                new Sched_DeleteContactLead());

        Test.stopTest();

    }

    @TestSetup
    static void generateData() {

        System.runAs(new User(Id = UserInfo.getUserId())) {

            Utility__c utCS = TestMethod_Data.createUtilityCS();
            insert utCS;

            UserPermission__c upCS = TestMethod_Data.createUserPermissionCS();
            upCS.BypassInactiveContact__c = true;
            insert upCS;
        }

        //Creo il cap, la nazione e il codice oggetto per l'entità ACCOUNT
        Z_CAP__c zipcode = TestMethod_Data.createCAP();
        insert zipcode;

        Z_Nazione__c nation = TestMethod_Data.createNazione();
        insert nation;

        Z_Codice_Oggetto__c codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        TestMethod_Data.createCampaignCustomSetting();

        //creo Account per creare contact successivamente associato ad esso
        Account acc = TestMethod_Data.createAccountNew(zipcode.Z_Localit__c, zipcode.Name, zipcode.Z_Provincia__c);
        insert acc;

        //Creazione Contact
        List<Contact> contattiTest = new List<Contact>();
        for (Integer i = 0; i <= 4; i++) {

            Contact c = TestMethod_Data.creaContact();
            c.AccountId = acc.Id;
            c.Z_MacroCat__c = Cost.MACROCAT_GG;
            c.FirstName = 'FirstName' + i;
            c.Z_DaCancellare__c = true;
            c.Z_Newsletter__c = 'N';
            contattiTest.add(c);
        }

        insert contattiTest;

        //Creazione Lead
        List<Lead> leadsTest = new List<Lead>();
        for (Integer j = 0; j <= 4; j++) {

            //Creo Lead
            Lead l = TestMethod_Data.creaLead();
            l.Email = j + 'Login_Prova_@prova.com';
            l.Z_DaCancellare__c = true;
            leadsTest.add(l);
        }

        insert leadsTest;

    }
}